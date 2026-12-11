import SwiftUI

// MARK: - Smart search for Settings: every individual setting, with synonyms and typo tolerance

struct SettingEntry: Identifiable, Hashable {
    let title: String
    let section: SettingsSection
    let group: String          // the heading it sits under on its page
    let keywords: String       // synonyms people might type instead
    var id: String { "\(section.rawValue)/\(group)/\(title)" }
}

enum SettingsIndex {
    private static func e(_ s: SettingsSection, _ g: String, _ t: String, _ k: String = "") -> SettingEntry {
        SettingEntry(title: t, section: s, group: g, keywords: k)
    }

    static let all: [SettingEntry] = [
        // Appearance
        e(.appearance, "Style", "Notch material", "liquid glass frosted blur solid style look theme translucent transparent"),
        e(.appearance, "Style", "Glass variant", "liquid glass clear regular transparent see through invisible adaptive text color contrast"),
        e(.appearance, "Style", "Blur what's behind clear glass", "blur text distracting readable frosted soften clear glass"),
        e(.appearance, "Style", "Use this style even when collapsed", "collapsed pill glass idle"),
        e(.appearance, "Colors", "Accent color", "accent highlight pink color theme"),
        e(.appearance, "Colors", "Background color", "background black color fill dark"),
        e(.appearance, "Colors", "Tint", "tint color glass overlay"),
        e(.appearance, "Colors", "Tint strength", "tint opacity intensity"),
        e(.appearance, "Depth", "Shadow", "shadow depth drop"),
        e(.appearance, "Depth", "Show a subtle border", "border outline stroke edge"),
        e(.appearance, "Reset", "Reset appearance to defaults", "reset default restore"),
        // Size & Position
        e(.layout, "Expanded size", "Expanded width & height", "size big wide tall dimensions open expanded bigger smaller"),
        e(.layout, "Collapsed size", "Collapsed width & height", "size pill small collapsed idle dimensions"),
        e(.layout, "Position", "Placement", "floating attached island top gap position pill iphone dynamic island capsule rounded"),
        e(.layout, "Position", "Horizontal offset", "offset move left right center position side"),
        e(.layout, "Position", "Show on display", "monitor screen display external builtin"),
        e(.layout, "Reset", "Reset size & position", "reset default"),
        // Behavior
        e(.behavior, "Opening", "Open on hover or click", "hover click open trigger"),
        e(.behavior, "Opening", "Hover delay", "hover delay wait open speed"),
        e(.behavior, "Opening", "Close when the pointer leaves", "close auto mouse leave pointer away"),
        e(.behavior, "Opening", "Close delay", "close delay seconds timeout auto close"),
        e(.behavior, "Motion", "Animation", "animation bouncy smooth snappy spring motion"),
        e(.behavior, "Lid closed", "Keep running with the lid closed", "lid closed clamshell sleep awake keep running amphetamine caffeine lid sleep battery"),
        e(.behavior, "Quick Translate", "Translate into", "translate translation language selected text spanish french english quick translate"),
        e(.behavior, "Motion", "Reduce motion", "reduce motion animations accessibility calm turn off animations smooth vestibular dizzy"),
        e(.behavior, "Motion", "Haptic feedback on open", "haptic vibration trackpad feedback"),
        e(.live, "Live activities in the notch", "Meeting countdown", "meeting zoom meet teams webex call join countdown calendar video"),
        e(.behavior, "Shortcuts", "Clipboard history (paste)", "clipboard history paste picker snippets copy"),
        e(.behavior, "Shortcuts", "Ask AI about selected text", "selection summarize rewrite translate explain selected text ai"),
        e(.behavior, "Shortcuts", "Copy text from screen", "ocr text recognition copy text screenshot picture"),
        e(.optimize, "Battery", "Battery health", "battery health cycles capacity condition energy drain apps power"),
        e(.optimize, "Battery", "Remind me to unplug at 80%", "battery charge limit 80 percent unplug reminder"),
        e(.behavior, "Shortcuts & Siri", "Add to Shortcuts", "shortcuts siri spotlight automation url link onyx:// voice"),
        e(.behavior, "Help", "Report a Problem", "feedback bug crash report issue github help"),
        e(.behavior, "Help", "What's New", "whats new changelog release notes update"),
        e(.behavior, "Help", "Take the Tour", "tour tutorial how to use help guide learn features explain"),
        e(.behavior, "Help", "Getting Started Guide", "getting started first time setup install tutorial help guide readme how to"),
        e(.accounts, "Calendars", "Add Google Account", "google calendar gmail account accounts sync multiple several calendars internet accounts combine merge one calendar"),
        e(.accounts, "Calendars", "Close the calendar window after I click away", "calendar window pop out popup close hide click away timeout delay seconds"),
        e(.accounts, "Calendars", "How to get a calendar's private link", "secret address ical private link calendar id integrate calendar tutorial help how to"),
        e(.accounts, "Calendars", "Paste a Google Calendar link", "google calendar link url ical ics webcal subscribe import copy public secret address share school calendar"),
        e(.accounts, "Calendars", "Choose calendars", "calendar hide show pick which calendars accounts colors"),
        e(.accounts, "Email", "Add Email Account", "email mail imap gmail icloud yahoo sign in login app password inbox accounts"),
        e(.accounts, "Email", "Also read the accounts in Apple Mail", "apple mail outlook hotmail exchange school account"),
        e(.accounts, "Turn emails into events", "Find events in my email", "email events calendar automatic invitations invite meeting appointment practice add"),
        e(.accounts, "Turn emails into events", "Ask me first", "email events suggestions review confirm approve"),
        e(.accounts, "Never read email from", "Never read email from", "block ignore skip sender privacy don't read exclude"),
        e(.accounts, "Read carefully", "Read carefully", "important sender vip boss teacher coach careful priority"),
        e(.school, "Academy sign-up (TeachMore)", "Watch TeachMore and sign me up", "teachmore academy flex time flextime sign up signup register enroll offering seat automatic school class bot"),
        e(.school, "Academy sign-up (TeachMore)", "School Google account", "google account sign in signed out login email choose account teachmore"),
        e(.school, "Academy sign-up (TeachMore)", "Teacher", "teachmore academy teacher offering which class"),
        e(.school, "Academy sign-up (TeachMore)", "If I already have a sign-up that day", "teachmore academy replace switch conflict existing appointment"),
        e(.school, "Academy sign-up (TeachMore)", "If I'm taken off one Onyx signed me up for", "teachmore academy sign me back up again rejoin resign re-sign dropped removed left automatically"),
        e(.school, "Academy sign-up (TeachMore)", "Onyx's own browser", "teachmore browser background chrome not needed google password sign in automatic login keychain"),
        e(.school, "Plan days in the calendar", "Plan days in the calendar", "teachmore academy calendar day date friday different academy each day plan schedule choose pick week"),
        e(.lock, "Proton VPN", "Proton VPN", "vpn proton connect disconnect privacy secure core wifi trusted network kill switch shield"),
        e(.lock, "Proton VPN", "Connect on Wi-Fi I haven't trusted", "vpn auto connect public wifi hotel cafe untrusted network"),
        e(.lock, "Private windows", "Private windows", "incognito private browsing window pause recording screen clipboard privacy always on"),
        e(.lock, "AI model", "Model", "model claude chatgpt openai gemini grok mistral deepseek groq openrouter ollama api key cloud gpt anthropic llm switch"),
        e(.lock, "Memory", "Let Onyx AI remember things about you", "memory remember forget facts about me personal"),
        e(.lock, "AI", "Morning briefing", "briefing daily morning summary day weather calendar agenda brief me"),
        e(.behavior, "Battery", "Low Battery Mode", "low battery mode power saver saving pause wallpaper animations energy"),
        e(.behavior, "Battery", "Turn on at", "low battery level percent threshold 15"),
        e(.behavior, "System", "Hide while an app is fullscreen", "fullscreen full screen hide video"),
        e(.behavior, "System", "Close Onyx windows when you click away", "auto close automatically hide settings window optimization wallpapers timeout seconds click away background"),
        e(.behavior, "System", "Snap layouts", "snap window windows layout resize tile half halves thirds four 4 columns quarters top bottom split drag"),
        e(.behavior, "System", "Hide from screen recordings & shares", "privacy screen share zoom meet recording screenshot hide capture"),
        e(.behavior, "System", "Keep clear of app menus", "menu bar menus dodge chrome help overlap cover move accessibility"),
        e(.behavior, "System", "Replace the volume & brightness sliders", "volume brightness hud slider osd sound display keys accessibility"),
        e(.behavior, "System", "Pop-out style for the volume/brightness HUD", "popup pop out hud volume brightness"),
        e(.behavior, "System", "Show menu bar icon", "menu bar icon status item tray"),
        e(.behavior, "System", "Open at login", "startup login launch boot automatically"),
        e(.live, "Live activities in the notch", "AirPods & headphone battery when they connect", "airpods headphones beats battery earbuds bluetooth connect"),
        e(.live, "Live activities in the notch", "Rain alerts", "rain snow storm alert weather precipitation umbrella"),
        e(.live, "Weather", "Use my Mac's location", "location gps precise accurate weather city station"),
        e(.lock, "AI", "Speak answers", "voice speak read aloud text to speech tts microphone dictation talk"),
        e(.behavior, "Back up & sync", "Sync settings between your Macs", "sync settings icloud backup export import transfer another mac"),
        e(.behavior, "Live Wallpapers", "Live wallpapers", "wallpaper video live animated background desktop backdrop moving screensaver upscale enhance 4k 60fps"),
        e(.behavior, "Live Wallpapers", "Create a wallpaper with AI", "ai generate make create wallpaper loop game minecraft world picture screenshot bring to life image playground"),
        e(.behavior, "Live Wallpapers", "Game-style scenes", "synthwave neon retro 80s grid rain city cyberpunk pixel art sunset hyperspace warp stars matrix code rain"),
        e(.behavior, "Shortcuts", "Open App Launcher", "launcher launchpad apps grid all apps folders open app system settings pages wifi bluetooth places"),
        e(.behavior, "Shortcuts", "⌘Space opens the App Launcher", "spotlight command space cmd space rebind spotlight replace spotlight launcher"),
        e(.widgets, "Homework", "Homework classes & reminders", "homework assignment class classes due date school tracker teachmore import period reminder alert"),
        e(.widgets, "Notes", "Sync with Apple Notes", "apple notes icloud iphone ipad sync notes backup two way"),
        e(.behavior, "Updates", "Update automatically", "update updates upgrade new version check download install release github auto"),
        e(.behavior, "Hide notch", "Hide the notch completely", "hide disable test exam presentation invisible off"),
        e(.behavior, "Shortcuts", "Keyboard shortcuts", "shortcut hotkey keybind keyboard key binding rebind"),
        e(.behavior, "Shortcuts", "Screenshot & recording shortcuts", "screenshot record capture shortcut"),
        e(.behavior, "Shortcuts", "Restore default shortcuts", "reset shortcut hotkey default"),
        // Widgets & Tabs
        e(.widgets, "Collapsed notch", "Collapsed notch left / center / right widgets", "glance ears pill idle battery weather clock collapsed widget"),
        e(.widgets, "Header widgets", "Header widgets", "top bar header widgets clock weather battery mirror cpu"),
        e(.widgets, "Header widgets", "Focus status widget / box", "focus do not disturb dnd sleep work moon status"),
        e(.widgets, "Home boxes", "Home boxes", "home boxes panels cards music calendar layout dashboard"),
        e(.widgets, "File Shelf", "Bookshelf look", "shelf files books bookshelf drop"),
        e(.widgets, "File Shelf", "Keep the Shelf open until you close it", "shelf stay open sticky close click away disappear pin"),
        e(.widgets, "Tabs", "Tabs", "tabs home shelf ai live tools hide reorder order move edit"),
        e(.widgets, "Tabs", "Default tab when opened", "default tab start open"),
        e(.widgets, "Tabs", "Go back to Home after being closed", "home reset return idle timeout seconds default tab reopen"),
        // Live
        e(.live, "Live activities in the notch", "Live games for favorite teams", "sports scores games teams nfl nba live"),
        e(.live, "Live activities in the notch", "Stock ticker", "stocks market ticker watchlist"),
        e(.live, "Live activities in the notch", "Download progress", "download downloads progress safari chrome file browser"),
        e(.live, "Live activities in the notch", "Put finished downloads on the Shelf", "download downloads shelf finished file"),
        e(.widgets, "Home boxes", "Calculator box", "calculator calc math percent unit convert conversion"),
        e(.widgets, "Home boxes", "Color Picker box", "color colour picker eyedropper hex rgb sample"),
        e(.live, "Leagues", "Leagues", "nfl nba mlb nhl soccer epl football basketball baseball hockey"),
        e(.live, "Favorites", "Favorite teams", "favorite team teams follow"),
        e(.live, "Watchlist", "Stock watchlist", "stocks symbols tickers crypto bitcoin"),
        e(.live, "Canvas", "Connect Canvas LMS", "canvas lms school assignments homework todo to-do instructure classes"),
        e(.live, "Canvas", "How to get a Canvas token", "canvas token access api guide help instructure"),
        e(.widgets, "Home boxes", "Dancing cow under Now Playing", "cow dancing polish gif music fun"),
        e(.widgets, "Home boxes", "Cow dances to the beat", "cow beat bpm tempo rhythm sync dance music spotify"),
        e(.widgets, "Home boxes", "Aquarium live stream box", "aquarium fish monterey bay live stream video youtube"),
        e(.live, "Weather", "Weather city", "weather city location forecast"),
        // Optimization
        e(.lock, "AI", "AI effort", "ai effort smarter faster slower thinking reasoning quality speed think harder"),
        e(.optimize, "Overview", "Disk space and memory", "disk storage space free full memory ram usage pressure optimize"),
        e(.optimize, "Overview", "Quick Optimize", "quick optimize clean speed up fast one click"),
        e(.optimize, "Overview", "Low disk space warning", "low disk space warning alert full storage"),
        e(.optimize, "Overview", "Clean every week", "automatic auto clean weekly schedule caches"),
        e(.optimize, "Clean", "Clean caches and logs", "clean cache caches logs junk temporary files free space trash cleaner"),
        e(.optimize, "Clean", "Xcode build files", "xcode deriveddata developer simulator build"),
        e(.optimize, "Clean", "Empty Trash", "empty trash delete"),
        e(.optimize, "Maintain", "Flush DNS cache", "dns flush network internet websites not loading"),
        e(.optimize, "Maintain", "Free up memory", "purge ram memory free up"),
        e(.optimize, "Maintain", "Rebuild Open With menu", "launch services open with duplicate apps default app lsregister"),
        e(.optimize, "Maintain", "Rebuild Spotlight index", "spotlight index search reindex mdutil"),
        e(.optimize, "Maintain", "Reset Quick Look", "quick look preview thumbnails qlmanage"),
        e(.optimize, "Maintain", "Clear font caches", "fonts font cache garbled"),
        e(.optimize, "Maintain", "Restart Finder, Dock or menu bar", "restart relaunch finder dock menu bar control center stuck"),
        e(.optimize, "Maintain", "Check startup disk", "disk verify first aid errors diskutil"),
        e(.optimize, "Tweaks", "Show hidden files", "hidden files dotfiles finder show invisible"),
        e(.optimize, "Tweaks", "Show all file extensions", "extensions file extension finder"),
        e(.optimize, "Tweaks", "Finder path bar and status bar", "finder path bar status bar"),
        e(.optimize, "Tweaks", "No .DS_Store files", "ds_store dsstore network usb drives"),
        e(.optimize, "Tweaks", "Dock speed", "dock auto hide autohide speed delay animation instant"),
        e(.optimize, "Tweaks", "Hide recent apps in Dock", "dock recent apps recents"),
        e(.optimize, "Tweaks", "Screenshot format and location", "screenshot format png jpg heic location folder shadow date"),
        e(.optimize, "Tweaks", "Faster animations", "speed faster animations windows mission control resize"),
        e(.optimize, "Tweaks", "Key repeat speed", "key repeat keyboard speed delay press and hold accent"),
        e(.optimize, "Tweaks", "Full save and print dialogs", "save dialog print dialog expanded icloud"),
        e(.optimize, "Startup", "Background items and login items", "startup login items launch agents daemons background boot slow"),
        e(.optimize, "Startup", "Apps using the most CPU or memory", "cpu memory apps activity monitor heavy slow quit"),
        e(.optimize, "Startup", "Quit apps with no windows", "auto quit close apps no windows last window closed idle background windows like"),
        e(.optimize, "Storage", "Find large files", "large big files storage space find"),
        e(.optimize, "Storage", "Forgotten downloads", "old downloads unused forgotten files"),
        e(.live, "Weather", "Fahrenheit", "celsius fahrenheit temperature units"),
        // Fun
        e(.fun, "Fun mode", "Fun mode", "fun silly party toys"),
        e(.fun, "Mirror", "Mirror filters", "camera filters mirror effects comic thermal"),
        e(.fun, "Desktop goose", "Desktop goose", "goose duck bird honk wander"),
        e(.fun, "Now Playing & Timer", "Vinyl record for Now Playing", "vinyl record music spin album"),
        e(.fun, "Now Playing & Timer", "Bomb timer", "bomb timer fuse explode focus"),
        e(.fun, "Sounds", "Sound board", "sounds clown horn munch eat wasted soundboard noise"),
        e(.fun, "Sounds", "Surprise me (random noises)", "random surprise noise"),
        e(.fun, "Sounds", "Sounds when the notch opens and closes", "open close sound noise expand collapse volume"),
        e(.fun, "Sounds", "Custom sounds folder", "custom sounds mp3 replace folder"),
        e(.fun, "Big red button", "Big red button", "red button shutdown shut down nuke nuclear power off"),
        // Privacy
        e(.lock, "Permissions", "Permissions", "privacy permission screen recording camera calendar accessibility automation access"),
        e(.lock, "Permissions", "Re-run setup", "onboarding setup permissions wizard"),
        e(.lock, "AI", "AI model", "ai assistant model apple intelligence status"),
    ]

    // MARK: Matching

    private static func words(_ s: String) -> [String] {
        s.lowercased().components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }
    }

    /// Levenshtein distance, capped for speed (we only care about 0, 1 or 2).
    private static func distance(_ a: String, _ b: String) -> Int {
        let a = Array(a), b = Array(b)
        if abs(a.count - b.count) > 2 { return 3 }
        var prev = Array(0...b.count)
        for i in 1...max(a.count, 1) where !a.isEmpty {
            var cur = [i] + Array(repeating: 0, count: b.count)
            for j in 1...max(b.count, 1) where !b.isEmpty {
                cur[j] = min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1))
            }
            prev = cur
        }
        return prev[b.count]
    }

    /// How well one typed word matches a set of words (0 = no match).
    private static func tokenScore(_ t: String, in ws: [String], weight: Int) -> Int {
        if ws.contains(t) { return 10 * weight }
        if ws.contains(where: { $0.hasPrefix(t) }) { return 7 * weight }
        if t.count >= 4, ws.contains(where: { $0.count >= 4 && $0.first == t.first && $0.dropFirst().first != nil && distance(t, $0) <= (t.count >= 8 ? 2 : 1) }) { return 4 * weight }   // typos
        if t.count >= 3, ws.contains(where: { $0.contains(t) }) { return 3 * weight }
        return 0
    }

    static func search(_ query: String) -> [SettingEntry] {
        let q = words(query)
        guard !q.isEmpty else { return [] }
        let phrase = query.lowercased().trimmingCharacters(in: .whitespaces)
        var scored: [(SettingEntry, Int)] = []
        for e in all {
            let title = words(e.title), kw = words(e.keywords), sec = words(e.section.title + " " + e.group)
            var total = 0
            var matchedAll = true
            for t in q {
                let s = max(tokenScore(t, in: title, weight: 5), tokenScore(t, in: kw, weight: 3), tokenScore(t, in: sec, weight: 2))
                if s == 0 { matchedAll = false; break }
                total += s
            }
            guard matchedAll else { continue }
            if e.title.lowercased().hasPrefix(phrase) { total += 60 }
            else if e.title.lowercased().contains(phrase) { total += 30 }
            scored.append((e, total))
        }
        // Ties: the shorter, more specific title first.
        return scored.sorted { $0.1 != $1.1 ? $0.1 > $1.1 : $0.0.title.count < $1.0.title.count }.prefix(25).map(\.0)
    }
}

// MARK: - Views

struct SettingsSearchField: View {
    @Binding var text: String
    var onSubmit: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass").font(.system(size: 12)).foregroundStyle(.secondary)
            TextField("Search settings", text: $text)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .focused($focused)
                .onSubmit(onSubmit)
                .onExitCommand { text = "" }
            if !text.isEmpty {
                Button { text = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) }
                    .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 9).padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.primary.opacity(focused ? 0.1 : 0.06)))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.accentColor.opacity(focused ? 0.6 : 0), lineWidth: 1.5))
        .animation(.smooth(duration: 0.15), value: focused)
    }
}

struct SettingsSearchResults: View {
    let results: [SettingEntry]
    var open: (SettingEntry) -> Void

    var body: some View {
        if results.isEmpty {
            VStack(spacing: 6) {
                Image(systemName: "magnifyingglass").font(.system(size: 20)).foregroundStyle(.tertiary)
                Text("No matching settings").font(.system(size: 12)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity).padding(.top, 24)
        } else {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 2) {
                    ForEach(results) { r in
                        Button { open(r) } label: {
                            HStack(spacing: 9) {
                                IconTile(symbol: r.section.icon, colors: r.section.tint).scaleEffect(0.8).frame(width: 22, height: 22)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(r.title).font(.system(size: 12.5, weight: .medium)).lineLimit(2).fixedSize(horizontal: false, vertical: true)
                                    Text("\(r.section.title) › \(r.group)").font(.system(size: 10)).foregroundStyle(.secondary).lineLimit(1)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 8).padding(.vertical, 5)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(SearchRowStyle())
                    }
                }
            }
        }
    }
}

private struct SearchRowStyle: ButtonStyle {
    @State private var hover = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Color.primary.opacity(configuration.isPressed ? 0.12 : hover ? 0.07 : 0)))
            .onHover { hover = $0 }
    }
}
