import AppKit
import SwiftUI
import FoundationModels

// MARK: - Homework: assignments you type in yourself, by class, with a due date (Home box + Tools › Homework)

struct HomeworkClass: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var period: Int?
    var teacher = ""        // TeachMore's name for the teacher, so a re-import doesn't add them twice
    var color = 0

    static let palette: [Color] = [.blue, .green, .orange, .purple, .pink, .teal, .red, .yellow, .indigo, .mint]
    var tint: Color { Self.palette[((color % Self.palette.count) + Self.palette.count) % Self.palette.count] }
}

struct HomeworkItem: Codable, Identifiable, Equatable {
    enum Repeat: String, Codable, CaseIterable { case none = "Never", daily = "Daily", weekdays = "Weekdays", weekly = "Weekly" }
    enum Priority: Int, Codable, CaseIterable { case low, normal, high
        var label: String { ["Low", "Normal", "High"][rawValue] }
    }
    var id = UUID()
    var title: String
    var classID: UUID?
    var due: Date
    var priority = Priority.normal
    var repeats = Repeat.none
    var done: Date?            // when it was checked off
    var alerts: [UUID] = []    // the reminders that ring for it

    var overdue: Bool { done == nil && due < Date() }
}

final class HomeworkStore: ObservableObject {
    static let shared = HomeworkStore()
    static let alertEveningKey = "homework.alertEvening", alertHourKey = "homework.alertHour"
    static var testFile: URL?          // self-test: a scratch file, and no reminders
    @Published private(set) var items: [HomeworkItem] = []
    @Published private(set) var classes: [HomeworkClass] = []

    private struct Store: Codable { var items: [HomeworkItem]; var classes: [HomeworkClass] }
    private var file: URL { Self.testFile ?? Prefs.supportDir.appendingPathComponent("homework.json") }

    func start() {
        UserDefaults.standard.register(defaults: [Self.alertEveningKey: true, Self.alertHourKey: true])
        load()
        // Finished work disappears after a week.
        let cutoff = Date().addingTimeInterval(-7 * 86400)
        items.removeAll { ($0.done ?? .distantFuture) < cutoff }
        save()
    }

    func load() {
        if let d = try? Data(contentsOf: file), let s = try? JSONDecoder().decode(Store.self, from: d) {
            items = s.items; classes = s.classes
        } else { items = []; classes = [] }
    }

    private func save() {
        if let d = try? JSONEncoder().encode(Store(items: items, classes: classes)) { try? d.write(to: file, options: .atomic) }
    }

    func cls(_ id: UUID?) -> HomeworkClass? { classes.first { $0.id == id } }

    /// Apple's on-device model guesses the class from the assignment's name, helped by earlier homework.
    /// Nil when the model isn't on this Mac or the name gives no clue.
    @MainActor func guessClass(_ title: String) async -> UUID? {
        let t = title.trimmingCharacters(in: .whitespaces)
        let names = classes.map(\.name)
        guard #available(macOS 26, *), OS.mayHaveAppleAI, t.count >= 3, !names.isEmpty, Set(names).count == names.count,
              SystemLanguageModel.default.availability == .available,
              let schema = try? GenerationSchema(root: DynamicGenerationSchema(name: "ClassGuess", properties: [
                .init(name: "subject", description: "The class this homework is for, or None if the name gives no clue",
                      schema: DynamicGenerationSchema(name: "ClassName", anyOf: names + ["None"]))]), dependencies: [])
        else { return nil }
        let past = items.suffix(40).compactMap { i in cls(i.classID).map { "\(i.title) -> \($0.name)" } }.joined(separator: "\n")
        let ask = "Classes: \(names.joined(separator: ", "))\n" + (past.isEmpty ? "" : "Earlier homework:\n\(past)\n") + "New homework: \(t)"
        let s = LanguageModelSession(instructions: "You sort a high school student's homework into one of their classes by its name.")
        guard let out = try? await s.respond(to: ask, schema: schema, options: GenerationOptions(sampling: .greedy)).content,
              let name = try? out.value(String.self, forProperty: "subject") else { return nil }
        return classes.first { $0.name == name }?.id
    }

    /// Open work: soonest day first; on the same day, high priority first, then by time.
    var open: [HomeworkItem] { Self.sorted(items.filter { $0.done == nil }) }
    var finished: [HomeworkItem] { items.filter { $0.done != nil }.sorted { $0.done! > $1.done! } }

    static func sorted(_ list: [HomeworkItem], cal: Calendar = .current) -> [HomeworkItem] {
        list.sorted { a, b in
            if a.overdue != b.overdue { return a.overdue }   // late work always on top
            let da = cal.startOfDay(for: a.due), db = cal.startOfDay(for: b.due)
            if da != db { return da < db }
            if a.priority != b.priority { return a.priority.rawValue > b.priority.rawValue }
            return a.due < b.due
        }
    }

    // MARK: Work

    @discardableResult
    func add(title: String, classID: UUID?, due: Date, priority: HomeworkItem.Priority = .normal, repeats: HomeworkItem.Repeat = .none) -> HomeworkItem? {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return nil }
        var it = HomeworkItem(title: t, classID: classID, due: due, priority: priority, repeats: repeats)
        it.alerts = scheduleAlerts(for: it)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { items.append(it) }
        save()
        return it
    }

    /// Checks it off (or back on). A repeating one adds the next one when checked off.
    func toggle(_ it: HomeworkItem) {
        guard let i = items.firstIndex(where: { $0.id == it.id }) else { return }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            if items[i].done == nil {
                items[i].done = Date()
                cancelAlerts(items[i]); items[i].alerts = []
                if it.repeats != .none {
                    var next = HomeworkItem(title: it.title, classID: it.classID, due: Self.nextDue(it.due, it.repeats),
                                            priority: it.priority, repeats: it.repeats)
                    next.alerts = scheduleAlerts(for: next)
                    items.append(next)
                }
            } else {
                items[i].done = nil
                items[i].alerts = scheduleAlerts(for: items[i])
            }
        }
        save()
    }

    func delete(_ it: HomeworkItem) {
        cancelAlerts(it)
        withAnimation { items.removeAll { $0.id == it.id } }
        save()
    }

    /// The next one after `due`, landing after now (so an old daily item doesn't come back already overdue).
    static func nextDue(_ due: Date, _ r: HomeworkItem.Repeat, now: Date = Date(), cal: Calendar = .current) -> Date {
        func step(_ d: Date) -> Date {
            switch r {
            case .none: return d
            case .daily: return cal.date(byAdding: .day, value: 1, to: d) ?? d
            case .weekly: return cal.date(byAdding: .day, value: 7, to: d) ?? d
            case .weekdays:
                var n = cal.date(byAdding: .day, value: 1, to: d) ?? d
                while cal.isDateInWeekend(n) { n = cal.date(byAdding: .day, value: 1, to: n) ?? n }
                return n
            }
        }
        guard r != .none else { return due }
        var d = step(due)
        while d <= now { d = step(d) }
        return d
    }

    // MARK: Due-soon alerts (they ring in the notch through Onyx reminders)

    /// 7 PM the evening before, and an hour before it's due; only the ones still ahead.
    static func alertTimes(due: Date, evening: Bool, hourBefore: Bool, now: Date = Date(), cal: Calendar = .current) -> [Date] {
        var out: [Date] = []
        if evening, let dayBefore = cal.date(byAdding: .day, value: -1, to: due),
           let e = cal.date(bySettingHour: 19, minute: 0, second: 0, of: dayBefore), e > now { out.append(e) }
        if hourBefore { let h = due.addingTimeInterval(-3600); if h > now { out.append(h) } }
        return out
    }

    private func scheduleAlerts(for it: HomeworkItem) -> [UUID] {
        guard Self.testFile == nil else { return [] }
        let d = UserDefaults.standard
        let name = cls(it.classID).map { " (\($0.name))" } ?? ""
        return Self.alertTimes(due: it.due, evening: d.bool(forKey: Self.alertEveningKey), hourBefore: d.bool(forKey: Self.alertHourKey)).map {
            let when = it.due.formatted(date: Calendar.current.isDate($0, inSameDayAs: it.due) ? .omitted : .abbreviated, time: .shortened)
            return OnyxReminders.shared.add(title: "Homework: \(it.title)\(name), due \(when)", due: $0).id
        }
    }

    private func cancelAlerts(_ it: HomeworkItem) {
        for r in OnyxReminders.shared.upcoming where it.alerts.contains(r.id) { OnyxReminders.shared.remove(r) }
    }

    /// After the alert settings change: every open item's alerts again.
    func rescheduleAlerts() {
        for i in items.indices where items[i].done == nil {
            cancelAlerts(items[i]); items[i].alerts = scheduleAlerts(for: items[i])
        }
        save()
    }

    // MARK: Classes

    func addClass(_ name: String) -> UUID? {
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { return nil }
        let c = HomeworkClass(name: n, color: classes.count)
        classes.append(c); save()
        return c.id
    }
    func rename(_ id: UUID, to name: String) {
        guard let i = classes.firstIndex(where: { $0.id == id }) else { return }
        classes[i].name = name; save()
    }
    func cycleColor(_ id: UUID) {
        guard let i = classes.firstIndex(where: { $0.id == id }) else { return }
        classes[i].color += 1; save()
    }
    func removeClass(_ id: UUID) {
        classes.removeAll { $0.id == id }
        for i in items.indices where items[i].classID == id { items[i].classID = nil }
        save()
    }

    /// TeachMore's "Last, First (Period 3)" → (last name, 3).
    static func parseTeacher(_ s: String) -> (last: String, period: Int?) {
        let period = s.firstMatch(of: #/\(\s*Period\s+(\d+)\s*\)/#.ignoresCase()).flatMap { Int($0.1) }
        let name = s.replacing(#/\s*\(.*\)\s*/#, with: "")
        let last = name.split(separator: ",").first.map { $0.trimmingCharacters(in: .whitespaces) } ?? name
        return (last, period)
    }

    /// Adds your own teachers from Academy Sign-Up as classes ("P3 · Last"), skipping ones already added. Returns how many.
    @discardableResult
    func importTeachers(_ teachers: [SchoolTeacher]) -> Int {
        var added = 0
        for t in teachers where t.mine && !classes.contains(where: { $0.teacher == t.name }) {
            let p = Self.parseTeacher(t.name)
            classes.append(HomeworkClass(name: p.period.map { "P\($0) · \(p.last)" } ?? p.last, period: p.period, teacher: t.name, color: classes.count))
            added += 1
        }
        classes.sort { ($0.period ?? 99, $0.name) < ($1.period ?? 99, $1.name) }
        save()
        return added
    }

    /// For Onyx AI and the briefing.
    func summary(_ it: HomeworkItem) -> String {
        "\(it.title)" + (cls(it.classID).map { " (\($0.name))" } ?? "") + " — due \(it.due.formatted(date: .abbreviated, time: .shortened))"
            + (it.priority == .high ? ", high priority" : "") + (it.overdue ? " OVERDUE" : "")
    }
}

// MARK: - Views

struct HomeworkRow: View {
    @ObservedObject var store = HomeworkStore.shared
    let item: HomeworkItem
    var compact = false

    var body: some View {
        HStack(spacing: 7) {
            Button { store.toggle(item) } label: {
                Image(systemName: item.done == nil ? "circle" : "checkmark.circle.fill")
                    .font(.system(size: 14)).foregroundStyle(item.done == nil ? Color.secondary : Color.green)
            }.buttonStyle(.plain).help(item.done == nil ? "Check off" : "Not done yet")
            RoundedRectangle(cornerRadius: 1.5).fill(store.cls(item.classID)?.tint ?? .gray).frame(width: 3, height: 26)
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 3) {
                    if item.priority == .high { Text("!").font(.system(size: 12, weight: .heavy)).foregroundStyle(.red) }
                    Text(item.title).font(.system(size: 11.5, weight: .medium)).lineLimit(1)
                        .strikethrough(item.done != nil).foregroundStyle(item.done == nil ? Color.primary : Color.secondary)
                    if item.repeats != .none { Image(systemName: "repeat").font(.system(size: 8)).foregroundStyle(.secondary) }
                }
                Text([store.cls(item.classID)?.name, dueText(item.due)].compactMap { $0 }.joined(separator: " · "))
                    .font(.system(size: 9.5)).foregroundStyle(item.overdue ? Color.red : Color.secondary).lineLimit(1)
            }
            Spacer(minLength: 0)
            if !compact {
                Button { store.delete(item) } label: { Image(systemName: "trash").font(.system(size: 10)) }
                    .buttonStyle(.plain).foregroundStyle(.secondary).help("Delete")
            }
        }
        .contentShape(Rectangle())
        .contextMenu { Button("Delete", role: .destructive) { store.delete(item) } }
    }
}

/// Title, class, due date (11:59 PM by default), priority and repeat.
struct HomeworkAddRow: View {
    @ObservedObject var store = HomeworkStore.shared
    var onDone: () -> Void = {}
    @State private var title = ""
    @State private var classID: UUID?
    @State private var due = HomeworkAddRow.defaultDue()
    @State private var priority = HomeworkItem.Priority.normal
    @State private var repeats = HomeworkItem.Repeat.none
    @State private var newClass: String?
    @State private var picked = false      // the class was chosen by hand, so the model leaves it alone
    @State private var guessed = false
    @AppStorage("homework.lastClass") private var lastClass = ""
    @FocusState private var focused: Bool

    static func defaultDue() -> Date {
        let cal = Calendar.current
        let tomorrow = cal.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        return cal.date(bySettingHour: 23, minute: 59, second: 0, of: tomorrow) ?? tomorrow
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            TextField("Assignment", text: $title).textFieldStyle(.roundedBorder).font(.system(size: 11.5))
                .focused($focused).onSubmit(add)
            HStack(spacing: 5) {
                if let n = newClass {
                    TextField("New class", text: Binding(get: { n }, set: { newClass = $0 })).textFieldStyle(.roundedBorder)
                        .frame(width: 104).onSubmit { classID = store.addClass(n); newClass = nil; picked = true; guessed = false }
                } else {
                    Menu {
                        Button("No class") { classID = nil; picked = true; guessed = false }
                        ForEach(store.classes) { c in Button(c.name) { classID = c.id; lastClass = c.id.uuidString; picked = true; guessed = false } }
                        Divider()
                        Button("New class…") { newClass = "" }
                    } label: {
                        HStack(spacing: 2) {
                            if guessed { Image(systemName: "sparkles") }
                            Text(store.cls(classID)?.name ?? "Class").lineLimit(1)
                        }
                    }.menuStyle(.borderlessButton).fixedSize().frame(maxWidth: 104, alignment: .leading)
                }
                DatePicker("", selection: $due, displayedComponents: [.date, .hourAndMinute]).labelsHidden().datePickerStyle(.field)
                Menu {
                    Picker("Priority", selection: $priority) { ForEach(HomeworkItem.Priority.allCases, id: \.self) { Text($0.label) } }
                    Picker("Repeat", selection: $repeats) { ForEach(HomeworkItem.Repeat.allCases.filter { $0 != .daily }, id: \.self) { Text($0.rawValue) } }
                } label: {
                    Image(systemName: priority == .high ? "exclamationmark.circle.fill" : repeats != .none ? "repeat.circle" : "ellipsis.circle")
                }.menuStyle(.borderlessButton).fixedSize().help("Priority and repeat")
                Button("Add", action: add).disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .font(.system(size: 11)).controlSize(.small)
        }
        .onAppear {
            focused = true
            if classID == nil, let id = UUID(uuidString: lastClass), store.cls(id) != nil { classID = id }
        }
        .task(id: title) {
            // Once typing pauses, the on-device model picks the class, unless one was chosen by hand.
            guard !picked, (try? await Task.sleep(for: .milliseconds(600))) != nil, !picked,
                  let id = await store.guessClass(title), !Task.isCancelled, !picked else { return }
            classID = id; guessed = true
        }
    }

    private func add() {
        if let n = newClass { classID = store.addClass(n); newClass = nil }
        guard store.add(title: title, classID: classID, due: due, priority: priority, repeats: repeats) != nil else { return }
        title = ""; priority = .normal; repeats = .none; picked = false; guessed = false
        onDone()
    }
}

/// The Home box: what's next, with a quick add.
struct HomeworkPanel: View {
    @ObservedObject var store = HomeworkStore.shared
    @State private var adding = false

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Label("Homework", systemImage: "book.closed.fill").font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary)
                    if !store.open.isEmpty { Text("\(store.open.count)").font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary) }
                    Spacer()
                    Button { withAnimation { adding.toggle() } } label: { Image(systemName: adding ? "xmark" : "plus") }
                        .buttonStyle(.plain).font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary)
                        .help(adding ? "Cancel" : "Add homework")
                }
                if adding { HomeworkAddRow { withAnimation { adding = false } } }
                if store.open.isEmpty && !adding {
                    Text("Nothing due 🎉").font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 4) { ForEach(store.open) { HomeworkRow(item: $0, compact: true) } }
                    }
                }
            }
        }
    }
}

/// Tools › Homework: the whole list.
struct HomeworkView: View {
    @ObservedObject var store = HomeworkStore.shared
    @State private var showDone = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HomeworkAddRow()
            Divider()
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 5) {
                    if store.open.isEmpty { Text("Nothing due 🎉").font(.caption).foregroundStyle(.secondary).padding(.top, 6) }
                    ForEach(store.open) { HomeworkRow(item: $0) }
                    if showDone { ForEach(store.finished) { HomeworkRow(item: $0) } }
                }
            }
            if !store.finished.isEmpty {
                Toggle("Show done (\(store.finished.count))", isOn: $showDone).toggleStyle(.checkbox).font(.system(size: 10)).foregroundStyle(.secondary)
            }
        }
    }
}

/// Settings › Widgets › Homework
struct HomeworkSettingsSection: View {
    @ObservedObject var store = HomeworkStore.shared
    @ObservedObject var school = SchoolSignup.shared
    @AppStorage(HomeworkStore.alertEveningKey) var evening = true
    @AppStorage(HomeworkStore.alertHourKey) var hour = true
    @State private var newName = ""
    @State private var note: String?

    var body: some View {
        Section {
            ForEach(store.classes) { c in
                HStack {
                    Button { store.cycleColor(c.id) } label: { Circle().fill(c.tint).frame(width: 12, height: 12) }
                        .buttonStyle(.plain).help("Change color")
                    TextField("Class name", text: Binding(get: { c.name }, set: { store.rename(c.id, to: $0) })).labelsHidden()
                    Button { store.removeClass(c.id) } label: { Image(systemName: "minus.circle") }.buttonStyle(.plain).help("Remove class")
                }
            }
            HStack {
                TextField("New class", text: $newName).onSubmit(addClass)
                Button("Add", action: addClass).disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            HStack {
                Button("Import from TeachMore") {
                    let n = store.importTeachers(school.teachers)
                    note = n == 0 ? "No new teachers to add." : "Added \(n) class\(n == 1 ? "" : "es"). Rename them to your subjects."
                }.disabled(!school.teachers.contains(where: \.mine))
                if let note { Text(note).font(.caption).foregroundStyle(.secondary) }
            }
            Toggle("Remind me at 7 PM the evening before", isOn: $evening).onChange(of: evening) { store.rescheduleAlerts() }
            Toggle("Remind me an hour before it's due", isOn: $hour).onChange(of: hour) { store.rescheduleAlerts() }
            Text("Add the Homework box on Home, or open Tools › Homework. Import uses your teachers from Academy Sign-Up (Settings › Academy Sign-Up).")
                .font(.caption).foregroundStyle(.secondary)
        } header: { Text("Homework") }
    }

    private func addClass() { _ = store.addClass(newName); newName = "" }
}
