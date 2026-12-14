import SwiftUI

// Every line of Settings, written down once.
//
// Settings › each section draws its groups from this list, and the ⌘F
// "Find a setting" field filters the same list, so a setting can't be on a
// page and missing from the search, or the other way round. Each line says
// which keys it reads and writes (the bench's `settings` verb answers with
// them, see Tests/settings_layout.py). The controls themselves are drawn in
// Settings.swift; what a merged control does to the old keys is here, on
// Preferences, so the switch and the bench write the same thing.

/// A titled group inside a section: a small heading with its icon, then
/// its rows in one card.
struct SettingsGroup: Identifiable {
    let id: String
    let page: SettingsPanel.Page
    let title: String
    let icon: String
}

/// One row of Settings.
struct SettingsItem: Identifiable {
    enum Kind {
        /// A control on the right of the row.
        case control
        /// A control wide enough to go under the words (pictures, long
        /// segmented choices).
        case wide
        /// No control: a feature that is always there, said so plainly.
        /// Only shown by the find field.
        case note
    }

    let id: String
    let group: String
    let icon: String
    let title: String
    /// One short line, under ~90 characters.
    let detail: String
    /// The rest of the story, behind the (i).
    var more: String? = nil
    /// The defaults keys the row reads and writes.
    var keys: [String] = []
    /// Other words someone might type for it.
    var words: [String] = []
    var kind: Kind = .control
    /// The row that makes this one count. It stands at the same level as
    /// every other row, and is only there while that one makes it count
    /// (see SettingsIndex.applies).
    var parent: String? = nil
    /// Only the find field shows it (moved to a menu, or always on).
    var findOnly = false
    /// Under its page's Advanced, folded away until opened (idea 1259):
    /// a rare power-user switch, kept but out of the way.
    var advanced = false
    /// One of the lines of a row that holds several (Settings draws it
    /// there, with its own control, not as a row of its own). The find
    /// field still shows it alone.
    var within: String? = nil

    var page: SettingsPanel.Page { SettingsIndex.group(group)?.page ?? .general }
}

enum SettingsIndex {
    // MARK: - groups

    static let groups: [SettingsGroup] = [
        .init(id: "browser", page: .general, title: "浏览器", icon: "globe.desk"),
        .init(id: "devices", page: .general, title: "同步与其他设备", icon: "icloud"),
        .init(id: "downloads", page: .general, title: "下载", icon: "arrow.down.circle"),

        .init(id: "theme", page: .appearance, title: "浅色与深色", icon: "circle.lefthalf.filled"),
        .init(id: "window", page: .appearance, title: "窗口", icon: "macwindow"),
        .init(id: "tablook", page: .appearance, title: "标签页", icon: "textformat.size"),
        .init(id: "motion", page: .appearance, title: "动态效果", icon: "wind"),

        .init(id: "themes", page: .themes, title: "起始页背景", icon: "photo.artframe"),

        .init(id: "newtabs", page: .tabs, title: "新标签页", icon: "plus.square"),
        .init(id: "closing", page: .tabs, title: "关闭与切换", icon: "xmark.square"),
        .init(id: "memory", page: .tabs, title: "内存", icon: "moon.zzz"),
        .init(id: "tabbar", page: .tabs, title: "标签栏中", icon: "number"),
        .init(id: "tabwindows", page: .tabs, title: "窗口", icon: "macwindow.on.rectangle"),

        .init(id: "search", page: .browsing, title: "搜索", icon: "magnifyingglass"),
        .init(id: "links", page: .browsing, title: "链接", icon: "link"),
        .init(id: "reading", page: .browsing, title: "阅读模式", icon: "doc.plaintext"),
        .init(id: "video", page: .browsing, title: "视频", icon: "play.rectangle"),
        .init(id: "pages", page: .browsing, title: "网页", icon: "doc.richtext"),

        .init(id: "arc", page: .spaces, title: "从 Arc 迁移？", icon: "arrow.down.forward.square"),
        .init(id: "spaces", page: .spaces, title: "空间与个人资料", icon: "rectangle.3.group"),
        .init(id: "pins", page: .spaces, title: "固定标签页", icon: "pin"),
        .init(id: "opening", page: .spaces, title: "打开与启动", icon: "command"),

        .init(id: "passwords", page: .passwords, title: "你的密码", icon: "key"),
        .init(id: "apple", page: .passwords, title: "Apple 密码", icon: "lock.rectangle.stack"),
        .init(id: "forms", page: .passwords, title: "自动填充表单", icon: "character.cursor.ibeam"),

        .init(id: "blocking", page: .privacy, title: "内容拦截", icon: "shield"),
        .init(id: "permissions", page: .privacy, title: "网站权限", icon: "checkmark.shield"),
        .init(id: "clear", page: .privacy, title: "清除", icon: "trash"),

        .init(id: "shortcuts", page: .keyboard, title: "快捷键", icon: "command"),
        .init(id: "mouse", page: .keyboard, title: "鼠标与触控板", icon: "computermouse"),
        .init(id: "anywhere", page: .keyboard, title: "来自任意 App", icon: "macwindow.on.rectangle"),

        .init(id: "updates", page: .about, title: "更新", icon: "arrow.triangle.2.circlepath"),
        .init(id: "news", page: .about, title: "邮件资讯", icon: "envelope.open"),
        .init(id: "developer", page: .about, title: "开发者", icon: "hammer"),

        // Drawn by ExtensionsPage itself; here so the find field reaches it.
        .init(id: "extensions", page: .extensions, title: "已安装", icon: "puzzlepiece.extension"),
    ]

    static func group(_ id: String) -> SettingsGroup? { groups.first { $0.id == id } }
    static func groups(of page: SettingsPanel.Page) -> [SettingsGroup] { groups.filter { $0.page == page } }
    static func items(in group: String) -> [SettingsItem] {
        items.filter { $0.group == group && !$0.findOnly && !$0.advanced && $0.within == nil }
    }
    /// The rows under a page's Advanced, in the order of its groups.
    static func advanced(of page: SettingsPanel.Page) -> [SettingsItem] {
        groups(of: page).flatMap { group in
            items.filter { $0.group == group.id && $0.advanced && !$0.findOnly && $0.within == nil }
        }
    }
    /// The lines of a row that holds several.
    static func lines(of row: String) -> [SettingsItem] { items.filter { $0.within == row } }
    /// The find field's results with no line drawn twice. A line whose row
    /// was found too is left out, since the row shows it underneath. The
    /// exception is a line that doesn't apply right now: its row hides it,
    /// so it stays in the results on its own, dimmed.
    @MainActor static func drawnOnce(_ found: [SettingsItem], _ prefs: Preferences) -> [SettingsItem] {
        let ids = Set(found.map(\.id))
        return found.filter { line in
            guard let row = line.within, ids.contains(row) else { return true }
            return !applies(line, prefs)
        }
    }
    /// Every row a page draws, Advanced included: what the cut in half
    /// of 27 Nov 2026 counted.
    static var drawn: [SettingsItem] { items.filter { !$0.findOnly && $0.within == nil } }

    // MARK: - rows

    static let items: [SettingsItem] = ([
        // General
        .init(id: "general.default", group: "browser", icon: "link.badge.plus",
              title: "打开其他 App 中的链接", detail: "将 Search 设为邮件、Slack 等其他 App 打开链接的默认浏览器",
              words: ["default browser"]),
        .init(id: "mail.webmail", group: "browser", icon: "envelope",
              title: "电子邮件链接打开方式", detail: "在标签页中用 Gmail 或其他网页邮箱撰写邮件，而非邮件 App",
              more: "点按网页中的电子邮件（mailto:）链接时，将在旁边的标签页中打开网页邮箱的新邮件窗口，并自动填好收件人、主题和正文。在无痕标签页中点按也会在已登录的普通标签页中打开。设为默认后，其他 App 中的链接以及“发送反馈”也会在此打开。",
              keys: ["mail.webmail"], words: ["email", "mailto", "gmail", "mail", "outlook", "fastmail", "proton", "webmail", "compose"]),
        .init(id: "mail.default", group: "browser", icon: "envelope.badge",
              title: "让 Search 打开电子邮件链接", detail: "使其他 App 中的链接也能通过你的网页邮箱打开",
              more: "macOS 会要求你确认。如需撤销，请在“邮件 › 设置 › 通用 › 默认电子邮件阅读器”中选择其他 App。",
              words: ["email", "mailto", "gmail", "mail", "default email", "handler"], parent: "mail.webmail"),
        .init(id: "general.import", group: "browser", icon: "square.and.arrow.down.on.square",
              title: "导入数据", detail: "从其他浏览器导入书签、历史记录、密码和扩展",
              more: "从这台 Mac 上的其他浏览器或其导出的文件导入。所有数据均不会离开你的 Mac。",
              words: ["import", "chrome", "safari", "arc", "migrate"]),
        .init(id: "general.exportSpaces", group: "browser", icon: "square.and.arrow.up.on.square",
              title: "导出空间", detail: "将所有空间及其中的固定标签页、文件夹和打开的标签页导出到文件",
              more: "可导出为通用书签文件，每个空间对应一个文件夹，包含固定标签页和文件夹，打开的标签页另存于子文件夹中。也可以选择 Search 空间文件，以保留颜色和图标，并通过“导入数据 › 文件…”恢复。亦可选取“文件 › 导出空间…”。",
              words: ["export", "backup", "spaces", "pins", "bookmarks", "html", "save", "leave", "moving"], findOnly: true),
        .init(id: "general.exportBookmarks", group: "browser", icon: "square.and.arrow.up",
              title: "导出书签", detail: "将个人资料中的书签导出为任意浏览器均可导入的文件",
              more: "将当前窗口所属个人资料的书签存储为通用书签文件（.html），每份个人资料对应一个文件。使用其他工具整理后，可在“导入数据”中选取“文件…”旁的“替换书签…”来替换原有书签。也可选取“文件 › 导出书签…”。",
              words: ["export", "backup", "bookmarks", "html", "netscape", "save", "leave", "moving"], findOnly: true),
        .init(id: "icloud", group: "devices", icon: "icloud",
              title: "通过 iCloud 同步", detail: "在 iPhone 和其他 Mac 上同步标签页、固定标签页、空间与书签",
              more: "通过你的 iCloud 进行端到端加密同步。你可以在 iPhone 和其他 Mac 的“历史记录”及地址栏的“其他设备上的标签页”中查看此 Mac 打开的标签页，并共享固定标签页、空间、书签、搜索引擎和外观。无痕标签页、历史记录、密码、Cookie 和登录状态不会同步。新安装的 Search 在离开欢迎页后默认启用，可提前在欢迎页关闭。已有用户需手动开启。关闭后，数据留在此 Mac 上。若同时启用文件夹同步，此 Mac 会在两种方式之间同步固定标签页、空间、书签和设置，让 iPhone 与使用其他 iCloud 账户的 Mac 共享这些内容。",
              keys: ["icloud.sync"], words: ["sync", "icloud", "iphone", "ios", "cloudkit", "other devices", "devices", "icloud tabs", "tabs on other devices", "handoff", "cloudkit sync", "iphone sync"]),
        .init(id: "icloud.erase", group: "devices", icon: "trash",
              title: "从 iCloud 删除 Search 数据", detail: "适用于所有设备。各设备本地数据保持不变，此处将关闭同步",
              words: ["icloud", "delete", "erase", "remove", "sync"], parent: "icloud"),
        .init(id: "handoff", group: "devices", icon: "iphone.and.arrow.forward",
              title: "接力至你的 iPhone 和 iPad", detail: "当前网页会像 Safari 浏览器一样出现在它们的应用切换器中",
              more: "也会出现在其他 Mac 程序坞的末端。macOS 会将网址传输至登录同一 Apple 账户且开启“接力”的设备（Mac 上位于“系统设置 › 通用 › 隔空投送与接力”）。不会同步无痕标签页或独立登录的空间。当 Search 为默认浏览器时，从 iPhone 接力过来的网页将在此打开。",
              keys: ["handoff"], words: ["handoff", "continuity", "iphone", "ipad", "devices", "app switcher", "multitasking"]),
        .init(id: "sync", group: "devices", icon: "folder.badge.gearshape",
              title: "通过文件夹在 Mac 间同步", detail: "使用所选文件夹在多台 Mac 间同步，仅限 Mac",
              more: "这是早于 iCloud 同步的方式，支持所有个人资料，无需 iCloud，无法同步 iPhone 或打开的标签页。请在每台 Mac 的 Search 中启用此选项并选择同一个共享文件夹，例如 Dropbox 或 iCloud 云盘中的文件夹。同步仅使用该文件夹中的小文件，无需另设账户或服务器。历史记录、密码、Cookie 和登录状态不会同步。若同时开启 iCloud 同步，此 Mac 可在两种方式之间传递固定标签页、空间、书签和设置，让使用其他 iCloud 账户的 Mac 与 iPhone 共享这些内容。打开的标签页仅通过 iCloud 同步。",
              keys: ["sync.folder"], words: ["sync", "folder", "dropbox", "icloud drive", "other mac", "devices", "mac", "profiles", "legacy", "older"], advanced: true),
        .init(id: "quit.confirm", group: "browser", icon: "power",
              title: "退出前确认", detail: "按 ⌘Q 或选择“退出 Search”关闭浏览器前进行询问",
              keys: ["quit.confirm"], words: ["quitting", "quit", "cmd q"], advanced: true),
        .init(id: "downloads.folder", group: "downloads", icon: "folder",
              title: "保存到", detail: "", keys: ["downloads"], words: ["save to", "download folder", "profile"]),
        .init(id: "downloads.ask", group: "downloads", icon: "questionmark.folder",
              title: "每次下载前询问保存位置", detail: "每次下载都弹出存储面板",
              keys: ["downloads.ask"], words: ["ask where"]),
        .init(id: "downloads.extras", group: "downloads", icon: "arrow.down.to.line",
              title: "下载与本地文件", detail: "下载按钮、截屏与 Markdown 预览",
              kind: .wide, advanced: true),
        .init(id: "markdown.local", group: "downloads", icon: "doc.plaintext",
              title: "预览和编辑 Markdown 文件", detail: "在文稿标签页中打开本地 .md 和 .markdown 文件",
              more: "存储前，更改会保留在标签页中。关闭此选项后，下次打开或重新载入文件时生效。",
              keys: ["markdown.local"], words: ["markdown", "editor", "local files", "preview"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.button", group: "downloads", icon: "arrow.down.to.line",
              title: "始终显示下载按钮", detail: "关闭时，仅在下载文件期间显示",
              keys: ["downloads.button"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.screenshots", group: "downloads", icon: "camera.viewfinder",
              title: "在下载列表中显示截屏", detail: "使用 ⇧⌘3、⇧⌘4 或 ⇧⌘5 拍摄的截屏会显示在列表中，可直接拖到网页上",
              more: "Search 会留意 Mac 存储截屏的文件夹（默认为桌面，可在“⇧⌘5 › 选项”中更改），并在新截屏保存后将其列出。已有文件不会列出，文件仍留在原处，内容仅保留在本机。macOS 可能会询问一次是否允许 Search 访问该文件夹。",
              keys: [Screenshots.key],
              words: ["screenshot", "screen shot", "capture", "library", "arc", "desktop", "drag", "upload", "image"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.icons", group: "downloads", icon: "folder",
              title: "下载操作使用图标", detail: "用文件夹、▶ 和红色 ✕ 分别表示在访达中显示、继续和移除",
              keys: ["downloads.icons"], words: ["show in finder", "resume", "play", "remove", "icon", "icons", "x", "cross", "delete", "buttons", "symbols"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.open", group: "downloads", icon: "tray.and.arrow.down",
              title: "打开下载", detail: "通过下载按钮、⇧⌘J 或“历史记录 › 下载”打开",
              more: "在标签页中、在下载按钮旁以悬浮卡片形式，或在网页旁的侧边面板中打开。",
              keys: ["downloads.open"], words: ["downloads window", "popover", "side panel"], advanced: true),

        // Themes
        .init(id: "home.theme", group: "themes", icon: "photo.artframe",
              title: "起始页背景", detail: "为空白标签页选择纯色、渐变或自己的图片",
              more: "默认关闭。仅绘制一次并缓存，浏览时无额外开销，且仅在空白标签页显示。所选图片会复制到 Search 内部，不会离开你的 Mac。",
              keys: ["home.theme", "home.theme.image", "home.tuning", "home.theme.behindSidebar"],
              words: ["themes", "wallpaper", "background", "gradient", "colour", "color", "solid", "new tab", "image", "picture", "photo", "sidebar", "behind", "tab bar", "translucent"],
              kind: .wide),

        // Appearance
        .init(id: "look", group: "theme", icon: "circle.lefthalf.filled",
              title: "外观", detail: "浅色、深色或跟随系统外观。网页也会随之切换",
              keys: ["look"], words: ["dark mode", "light mode", "theme", "system"], kind: .wide),
        .init(id: "pages.dusk", group: "theme", icon: "moon",
              title: "将浅色网页转为深色", detail: "没有原生深色外观的网页也会自动变暗",
              more: "自带深色外观的网站会自动适配。按 ⇧⌘D 切换当前网站，按 ⌥⇧⌘D 在所有网站暂停。",
              keys: ["pages.dusk"], words: ["darken", "dark", "dusk", "night"], parent: "look"),
        .init(id: "inspector.colors", group: "theme", icon: "hammer",
              title: "网页检查器", detail: "使用类似 Chrome 的配色，或在 Search 为浅色时使用深色背景",
              kind: .wide, advanced: true),
        .init(id: "inspector.chrome", group: "theme", icon: "paintpalette",
              title: "在网页检查器中使用 Chrome 配色",
              detail: "采用扁平标签栏以及 DevTools 的行与代码配色",
              more: "关闭时保持检查器默认外观，面板和工具仍为网页检查器原生样式。",
              keys: ["inspector.chrome"], words: ["devtools", "inspect", "console", "chrome"], advanced: true, within: "inspector.colors"),
        .init(id: "inspector.dark", group: "theme", icon: "moon.stars",
              title: "保持网页检查器为深色", detail: "即使 Search 为浅色外观，检查器仍保持深色",
              more: "关闭时跟随外观设置。开启 Chrome 配色时同样受此项控制。",
              keys: ["inspector.dark"], words: ["devtools", "inspect", "console", "dark"], advanced: true, within: "inspector.colors"),
        .init(id: "tabs.layout", group: "window", icon: "sidebar.left",
              title: "标签页", detail: "置于窗口顶部、作为纵列置于一侧，或仅显示图标",
              more: "“仅图标”为窄列显示各标签页图标，悬停时以提示框显示标题，指针移过时不会展开。",
              keys: ["sidebar", "sidebar.position", "sidebar.icons"],
              words: ["sidebar", "vertical tabs", "column", "left", "right", "top", "tab bar", "position",
                      "icons only", "compact", "collapsed", "narrow", "favicons"], kind: .wide),
        .init(id: "sidebar.icons.crossMiddle", group: "window", icon: "xmark.circle",
              title: "在图标中央显示关闭按钮", detail: "仅图标模式下，指针移到当前标签页时立即显示大号 ×",
              more: "点按即可关闭标签页，比角落里的小 × 更容易点中。关闭此选项后，× 会稍后出现在图标角落，点按中央可打开网址编辑框。",
              keys: ["sidebar.icons.crossMiddle"], words: ["close button", "close tab", "x", "cross", "centre", "center", "middle", "icons only", "accessibility", "bigger", "hover"], within: "tabs.layout"),
        .init(id: "sidebar.hides", group: "window", icon: "sidebar.squares.left",
              title: "隐藏边栏直至指针移至边缘", detail: "网页铺满整个窗口；按 ⌘S 可保持标签栏展开",
              keys: ["sidebar.hides"], words: ["hide the column", "auto hide", "sidebar"], parent: "tabs.layout"),
        .init(id: "window.column", group: "window", icon: "sidebar.left",
              title: "边栏", detail: "收起和滑动方式、边栏按钮及全屏卡片",
              kind: .wide, advanced: true),
        .init(id: "sidebar.slides", group: "window", icon: "rectangle.lefthalf.inset.filled.arrow.left",
              title: "边栏滑入与滑出动画", detail: "按 ⌘S 或移至窗口边缘展开与收起边栏时使用更柔和的滑动效果",
              more: "若在“系统设置 › 辅助功能 › 显示”中开启了“减弱动态效果”，边栏将改为淡入淡出。若开启“减少动画”，则会立即显示或隐藏。",
              keys: [Motion.slidesKey], words: ["animation", "animate", "smooth", "slide", "sidebar", "arc"], advanced: true, within: "window.column"),
        .init(id: "sidebar.foldIcons", group: "window", icon: "arrow.down.right.and.arrow.up.left",
              title: "按 ⌘S 将边栏切换为仅图标", detail: "标签页保持为窄列图标显示；再按一次 ⌘S 恢复显示标题",
              more: "关闭时，按 ⌘S 隐藏边栏，页面占满窗口。开启时，将指针推至窗口边缘即可在页面上方显示图标和标题。若启用了“仅用 ⌘S 恢复已收起的边栏”，则需使用快捷键。",
              keys: ["sidebar.foldIcons"], words: ["collapse", "collapsed", "compact", "narrow", "hide sidebar", "icons only", "favicons"], advanced: true, within: "window.column"),
        .init(id: "sidebar.foldStays", group: "window", icon: "hand.raised",
              title: "仅用 ⌘S 恢复已收起的边栏", detail: "用 ⌘S 收起边栏后，将指针移至窗口边缘仍保持收起",
              more: "关闭时，将指针推至或快速划过窗口边缘即可像 Arc 一样在页面上方展开边栏。自动隐藏的边栏仍会在指针到达边缘时展开。",
              keys: ["sidebar.foldStays"], words: ["hover", "edge", "peek", "hide sidebar", "auto show", "sidebar", "arc", "shortcut"], advanced: true, within: "window.column"),
        .init(id: "fold.saysOpenedBehind", group: "window", icon: "text.bubble",
              title: "边栏收起时提示在后台打开的链接", detail: "窗口底部显示“已在新标签页中打开”，点按即可前往",
              keys: ["fold.saysOpenedBehind"], words: ["opened in a new tab", "notice", "toast", "background tab", "cmd click", "folded", "hidden sidebar", "arc"], advanced: true, within: "window.column"),
        .init(id: "fold.loadingLine", group: "window", icon: "slider.horizontal.below.rectangle",
              title: "页面顶部的加载进度线", detail: "用细线显示网页加载进度",
              more: "无论标签栏位于侧边、顶部还是已收起，页面顶部的细线都会随加载进度延伸，加载完成后消失。关闭后，仅标签页上的圆环显示加载状态。",
              keys: ["fold.loadingLine"], words: ["loading", "progress", "line", "bar", "spinner", "indicator", "load", "hidden sidebar", "folded", "arc"]),
        .init(id: "layout.cards", group: "window", icon: "rectangle.inset.filled",
              title: "以卡片形式显示网页", detail: "网页四周留出少量边距并采用圆角",
              more: "关闭时，网页延伸至窗口边缘，边栏呈白色并带有细分割线。",
              keys: ["layout.cards"], words: ["edge to edge", "rounded", "margin"], kind: .wide, parent: "tabs.layout"),
        .init(id: "layout.cardsFullScreen", group: "window", icon: "arrow.up.left.and.arrow.down.right",
              title: "全屏时保持卡片样式", detail: "关闭时，全屏模式下网页将铺满屏幕",
              keys: ["layout.cardsFullScreen"], words: ["full screen", "fullscreen", "card", "margin", "rounded", "zen", "arc"], advanced: true, within: "window.column"),
        .init(id: "sidebar.floating", group: "window", icon: "sidebar.left",
              title: "将隐藏的边栏显示为悬浮卡片", detail: "无边距模式下，以圆角悬浮卡片展开已收起或隐藏的边栏",
              keys: ["sidebar.floating"], words: ["floating", "island", "card", "edge to edge", "rounded", "sidebar", "folded", "hidden"], advanced: true, within: "window.column"),
        .init(id: "window.squareFolded", group: "window", icon: "square",
              title: "收起边栏时使用直角窗口", detail: "按 ⌘S 收起边栏时移除窗口圆角，展开时恢复",
              keys: ["window.squareFolded"], words: ["corners", "corner radius", "rounded", "square", "edge to edge", "edgeless", "hide sidebar", "fold"], advanced: true, within: "window.column"),
        .init(id: "window.lightsFullScreen", group: "window", icon: "circle.grid.3x3.circle",
              title: "全屏时在标签页旁显示窗口按钮", detail: "无需将指针移至屏幕顶部即可关闭窗口或退出全屏",
              more: "全屏时，三个窗口按钮仍位于边栏一角或顶部标签栏前方。将指针移至屏幕顶部仍可显示菜单栏。",
              keys: ["window.lightsFullScreen"], words: ["traffic lights", "window buttons", "close", "full screen", "fullscreen", "exit full screen", "red yellow green"], advanced: true, within: "window.column"),
        .init(id: "window.menuBarOver", group: "window", icon: "menubar.rectangle",
              title: "全屏时让菜单栏悬浮在页面上方", detail: "菜单栏展开时页面保持原位",
              more: "关闭时，标签页、工具栏和页面会像 Safari 与 Chrome 一样随菜单栏向下移动。开启后，菜单栏覆盖在上方，与 1.0.17 之前的版本一致。",
              keys: ["window.menuBarOver"], words: ["menu bar", "full screen", "fullscreen", "overlay", "over", "shift", "move", "push", "jump", "top bar", "hover", "reveal"], advanced: true, within: "window.column"),
        .init(id: "window.top", group: "window", icon: "rectangle.topthird.inset.filled",
              title: "顶部标签栏", detail: "将后退、前进和重新载入置于左侧，并降低标签栏高度",
              kind: .wide, advanced: true),
        .init(id: "toolbar.left", group: "window", icon: "arrow.left.arrow.right",
              title: "将前进、后退与刷新按钮置于左侧", detail: "位于窗口控制按钮旁、标签页之前",
              keys: ["toolbar.left"], words: ["back forward", "toolbar", "buttons", "navigation"], advanced: true, within: "window.top"),
        .init(id: "tabs.compact", group: "window", icon: "rectangle.compress.vertical",
              title: "紧凑标签栏", detail: "减少标签页上下留白，留出更多网页空间",
              keys: ["tabs.compact"], words: ["compact", "slim", "thin", "height", "padding", "tab bar", "toolbar"], advanced: true, within: "window.top"),
        .init(id: "address.shown", group: "window", icon: "link",
              title: "始终显示地址栏", detail: "始终显示可编辑的完整网址",
              keys: ["address.shown"], words: ["address bar", "url", "location", "url bar", "omnibox", "full address", "full url", "https", "protocol", "url field", "address field", "sidebar"]),
        .init(id: "address.floatingOnCommand", group: "window", icon: "macwindow",
              title: "按 ⌘L 打开悬浮地址栏", detail: "点按地址栏即可直接输入",
              keys: ["address.floatingOnCommand"], words: ["command l", "address bar", "floating address", "center", "centre", "address field"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.floatingOnClick", group: "window", icon: "macwindow",
              title: "点按地址栏打开悬浮输入框", detail: "像 Arc 一样，在页面上方编辑完整网址",
              keys: ["address.floatingOnClick"], words: ["click", "address bar", "floating address", "center", "centre", "address field", "arc", "command bar"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.siteOnly", group: "window", icon: "link",
              title: "地址栏仅显示网站域名", detail: "显示 searchbrowser.app 等域名，点按前方的链接图标即可拷贝完整网址",
              more: "与 Arc 关闭“显示完整网址”时一样。点按地址栏后仍可编辑完整网址。",
              keys: ["address.siteOnly"], words: ["address bar", "url", "domain", "host", "site", "full url", "short", "minimal", "copy link", "arc"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.paneToolbars", group: "window", icon: "rectangle.split.2x1",
              title: "分屏视图中每个页面各有一个工具栏", detail: "地址栏位于页面上方时，每个页面均显示后退、前进、重新载入和网址",
              more: "像 Arc 一样，每个分屏页面都有独立的工具栏、网址和关闭按钮，无需在页面间共用一行。",
              keys: ["address.paneToolbars"], words: ["split", "split view", "toolbar", "address bar", "pane", "arc", "each page"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.width", group: "window", icon: "arrow.left.and.right",
              title: "地址栏宽度", detail: "位于顶部标签栏左侧",
              keys: ["address.width"], words: ["address bar", "url", "width", "wide"], parent: "address.shown", advanced: true),
        .init(id: "address.place", group: "window", icon: "rectangle.topthird.inset.filled",
              title: "地址栏位置", detail: "标签栏位于侧边时使用",
              more: "选取“页面上方”后，地址栏会像 Chrome 一样在页面顶部独占一行。前方是后退、前进和重新载入，后方是扩展。这些按钮将从边栏移至该行。",
              keys: ["address.place"],
              words: ["address bar", "url", "toolbar", "top", "above", "chrome", "position", "extensions", "back", "reload"],
              parent: "address.shown", advanced: true),
        .init(id: "scrollbars.fade", group: "window", icon: "scroll",
              title: "停止滚动后淡出滚动条", detail: "仅在滚动时显示覆盖在页面上的细滚动条，使用鼠标时也一样",
              more: "始终使用 macOS 触控板的滚动条样式。关闭后，Search 遵循“系统设置 › 外观 › 显示滚动条”的设置。",
              keys: ["scrollbars.fade"], words: ["scroll bar", "scrollbar", "scrollbars", "overlay", "fade", "hide", "auto hide", "when scrolling"], advanced: true),
        .init(id: "window.glass", group: "window", icon: "square.on.square.intersection.dashed",
              title: "玻璃效果", detail: "透过标签页和边框可以看到窗口后方模糊的内容",
              more: "类似 Arc 和 Zen 的效果。玻璃会采用空间配色；透明度和颗粒感可在空间菜单 › 颜色…中调整。全屏模式下不生效。",
              keys: ["window.glass"], words: ["glass", "translucent", "transparent", "blur", "frosted", "vibrancy", "see through", "arc", "zen"]),
        .init(id: "window.glass.style", group: "window", icon: "drop",
              title: "玻璃样式", detail: "磨砂玻璃或 Mac 的液态玻璃",
              keys: ["window.glass.style"], words: ["liquid glass", "liquid", "frosted", "glass", "tahoe"], parent: "window.glass"),
        .init(id: "window.glass.clear", group: "window", icon: "circle.lefthalf.filled",
              title: "透明度", detail: "从空间着色玻璃到透明玻璃",
              keys: ["window.glass.clear"], words: ["transparency", "tint", "opacity", "glass"], parent: "window.glass"),
        .init(id: "window.glass.grain", group: "window", icon: "circle.dotted",
              title: "颗粒感", detail: "在玻璃上叠加细微颗粒",
              keys: ["window.glass.grain"], words: ["grain", "noise", "texture", "glass"], parent: "window.glass", advanced: true),
        .init(id: "tabs.liquid", group: "tablook", icon: "drop.halffull",
              title: "液态玻璃标签页", detail: "以玻璃效果高亮当前标签页，切换时滑向下一个标签页",
              more: "玻璃经过标签页时会产生折射效果。分屏页面保持灰色，彩色方形固定标签页保留原有外观。方形固定标签页的玻璃效果由单独的设置控制。启用“减弱动态效果”后直接切换。",
              keys: ["tabs.liquid"], words: ["liquid glass", "liquid", "glass", "active tab", "selected tab", "animation", "wobble"], advanced: true),
        .init(id: "tabs.liquid.pins", group: "tablook", icon: "pin",
              title: "方形固定标签页使用玻璃效果", detail: "选中的方形固定标签页也会显示玻璃效果",
              keys: ["tabs.liquid.pins"], words: ["liquid glass", "glass", "pinned", "pin", "square"], advanced: true, within: "tabs.liquid"),
        .init(id: "sidebar.roomy", group: "tablook", icon: "textformat.size.larger",
              title: "宽松标签页", detail: "加高边栏行，放大标题和方形固定标签页",
              keys: ["sidebar.roomy"], words: ["roomier", "bigger", "larger", "text size", "accessibility"], parent: "tabs.layout"),
        .init(id: "sidebar.roomy.squares", group: "tablook", icon: "square.grid.2x2",
              title: "放大方形固定标签页", detail: "方形固定标签页随行高增大，关闭时保持常规大小",
              keys: ["sidebar.roomy.squares"], words: ["pins", "pinned", "squares", "small", "smaller", "favorites", "arc", "laptop"],
              within: "sidebar.roomy"),
        .init(id: "sidebar.doorsUp", group: "tablook", icon: "rectangle.topthird.inset.filled",
              title: "顶部按钮", detail: "空间允许时，将书签、扩展和下载按钮置于前进、后退与刷新旁",
              keys: ["sidebar.doorsUp"], words: ["minimal", "toolbar", "footer", "bottom", "icons", "clean"], advanced: true, within: "window.column"),
        .init(id: "extensions.atAddress", group: "tablook", icon: "puzzlepiece.extension",
              title: "地址栏旁的扩展", detail: "固定的扩展优先排列在地址栏旁，放不下时在下方分行显示",
              keys: ["extensions.atAddress"], words: ["extensions", "pinned", "arc", "address", "grid", "rows", "toolbar"], advanced: true, within: "window.column"),
        .init(id: "buttons.shown", group: "tablook", icon: "square.grid.3x1.below.line.grid.1x2",
              title: "按钮", detail: "取消勾选平时用快捷键操作的按钮，为标签页留出更多空间",
              kind: .wide, advanced: true),
        .init(id: "helm.shown", group: "tablook", icon: "arrow.left.arrow.right",
              title: "后退、前进和重新载入", detail: "取消勾选平时用快捷键操作的按钮，为标签页留出更多空间",
              more: "无论显示哪些按钮，⌘[、⌘] 和 ⌘R 均可使用。标签栏在边栏时，按钮位于窗口控制按钮旁；标签栏在顶部时，按钮位于该行末端。",
              keys: ["helm.back.hidden", "helm.forward.hidden", "helm.reload.hidden"],
              words: ["toolbar", "buttons", "navigation", "hide", "back", "forward", "reload", "minimal", "clean"], kind: .wide, advanced: true, within: "buttons.shown"),
        .init(id: "foot.shown", group: "tablook", icon: "square.grid.3x1.below.line.grid.1x2",
              title: "边栏底部的按钮", detail: "取消勾选即可隐藏新建标签页、扩展、书签或个人资料按钮",
              more: "“新建标签页”位于标签页下方，也可按 ⌘T 或通过边栏菜单新建。使用顶部标签栏时，其他按钮位于行末。固定的扩展保留各自的按钮，菜单中仍可找到“书签”和“设置 › 扩展”。",
              keys: ["column.newTab.hidden", "foot.extensions.hidden", "foot.bookmarks.hidden", "foot.profile.hidden"],
              words: ["toolbar", "buttons", "footer", "bottom", "hide", "new tab", "plus", "extensions", "puzzle", "bookmarks", "profile", "customise", "customize", "minimal", "clean"], kind: .wide, advanced: true, within: "buttons.shown"),
        .init(id: "sidebar.foldButton", group: "tablook", icon: "sidebar.left",
              title: "边栏按钮", detail: "位于窗口控制按钮旁，可像 ⌘S 一样隐藏边栏",
              more: "隐藏边栏后，可按 ⌘S 或将指针移至窗口边缘恢复边栏，再点按按钮保持展开。地址栏位于页面上方时，按钮会像 Arc 一样保留在地址栏起始位置，点按即可恢复边栏。",
              keys: ["sidebar.foldButton"], words: ["hide sidebar", "collapse", "toggle", "fold", "traffic lights", "safari", "arc"], advanced: true, within: "window.column"),
        .init(id: "sidebar.narrowIcons", group: "tablook", icon: "rectangle.leftthird.inset.filled",
              title: "缩窄为图标", detail: "将边栏拖过最窄位置即可缩成一列网站图标",
              more: "图标条会保留空间配色，并按标签页设置显示首字母或图标。前进、后退与刷新仍可通过快捷键使用。拉宽边缘或按 ⌘S 即可恢复标题。",
              keys: ["sidebar.narrowIcons"], words: ["collapse", "collapsed", "compact", "narrow", "thin", "strip", "icons only", "auto"], advanced: true, within: "window.column"),
        .init(id: "sidebar.player", group: "tablook", icon: "play.circle",
              title: "其他标签页中的播放内容", detail: "显示在边栏底部，可随时暂停、恢复播放或跳转至该标签页",
              more: "当你浏览其他标签页时，正在播放音频的标签页会显示在边栏底部上方。",
              keys: ["sidebar.player"], words: ["media", "music", "now playing", "pause", "player", "sound", "audio"], kind: .note, findOnly: true),
        .init(id: "glyph", group: "tablook", icon: "app",
              title: "标签页图标", detail: "显示首字母或网站图标",
              more: "显示在标题旁以及固定标签页方块上。",
              keys: ["glyph"], words: ["favicon", "icons", "letters"], advanced: true),
        .init(id: "tabs.highContrast", group: "tablook", icon: "bold",
              title: "高对比度文本", detail: "标签页标题使用纯黑或纯白色，而非柔和灰色",
              keys: ["tabs.highContrast"], words: ["contrast", "accessibility", "bold", "readable", "black", "white"]),
        .init(id: "tabs.pinCounts", group: "tablook", icon: "app.badge",
              title: "显示固定标签页的未读数", detail: "在固定标签页的图标上以角标显示未读数",
              keys: ["tabs.pinCounts"], words: ["badge", "unread", "count", "messages", "notifications", "pinned", "whatsapp"], kind: .note, findOnly: true),
        .init(id: "bookmarks.bar", group: "tablook", icon: "bookmark",
              title: "显示书签栏", detail: "在网页上方以横排显示你的书签",
              keys: ["bookmarks.bar"], words: ["favorites bar"]),
        .init(id: "bookmarks.side", group: "tablook", icon: "list.bullet.rectangle",
              title: "在边栏中显示书签栏", detail: "在每个空间的边栏顶部显示，文件夹可就地展开",
              more: "书签栏会移到边栏中，书签和文件夹各占一行，排在固定行之前。点按文件夹即可缩进显示其内容，再次点按将其收起。展开状态会保留。边栏仅显示图标时，文件夹仍以菜单形式打开。",
              keys: ["bookmarks.side"], words: ["favorites bar", "bookmarks toolbar", "sidebar", "column", "folders",
                                                 "inline", "tree", "expand", "nested", "fold", "outline"],
              parent: "bookmarks.bar"),
        .init(id: "bookmarks.extras", group: "tablook", icon: "bookmark",
              title: "书签栏", detail: "仅显示图标，或仅在新标签页中显示",
              kind: .wide, advanced: true),
        .init(id: "bookmarks.iconsOnly", group: "tablook", icon: "square.grid.2x2",
              title: "书签栏仅显示图标", detail: "每个书签仅显示网站图标，悬停时显示名称",
              more: "文件夹保留名称。书签栏位于边栏时，各书签以磁贴并排显示。名称为空的书签始终只显示图标。",
              keys: ["bookmarks.iconsOnly"], words: ["favorites bar", "bookmarks toolbar", "favicons", "compact", "icon only", "names", "titles"], advanced: true, within: "bookmarks.extras"),
        .init(id: "bookmarks.newTabOnly", group: "tablook", icon: "plus.square",
              title: "仅在新标签页显示书签栏", detail: "打开网页后隐藏书签栏，与 Chrome 和 Edge 的可选行为一致",
              more: "切换到新标签页后立即恢复书签栏，边栏收起时也一样。",
              keys: ["bookmarks.newTabOnly"], words: ["favorites bar", "bookmarks toolbar", "new tab", "only", "hide", "chrome", "edge"], advanced: true, within: "bookmarks.extras"),
        .init(id: "motion.light", group: "motion", icon: "leaf",
              title: "在低电量模式下节能", detail: "Mac 节能或过热时减少动画，并让闲置标签页更早休眠",
              more: "在低电量模式或 Mac 发热时生效，网页内容本身不受影响。",
              keys: [Motion.lightKey], words: ["low power", "battery", "animations", "motion"], kind: .note, findOnly: true),
        .init(id: "motion.extras", group: "motion", icon: "wind",
              title: "动态效果", detail: "减少动画、显示下载轨迹或加快空间切换",
              kind: .wide, advanced: true),
        .init(id: "motion.downloads", group: "motion", icon: "arrow.down.circle",
              title: "显示下载动画", detail: "新下载沿弧线飞向下载按钮，下载完成时显示对勾",
              more: "动画从点按位置开始。启用“减弱动态效果”时跳过动画，仍会显示文件已存储的提示。",
              keys: ["motion.downloads"], words: ["downloads", "animation", "arc", "fly", "checkmark", "motion"], advanced: true, within: "motion.extras"),
        .init(id: "motion.snappySpaces", group: "motion", icon: "hare",
              title: "加快空间切换", detail: "点按或按键切换空间时使用更快的弹簧动画，轻扫手势保持原样",
              more: "点按或使用快捷键时，空间按钮会短暂下压，切换动画更紧凑，接近 Arc 的效果。触控板轻扫保持原样。启用“减少动画”后仍会跳过滑动效果。",
              keys: [SwipeGlide.snappyKey], words: ["spaces", "spring", "snappy", "faster", "animation", "motion", "arc", "switch", "click", "shortcut"], advanced: true, within: "motion.extras"),
        .init(id: "motion.instant", group: "motion", icon: "bolt",
              title: "减少动画", detail: "切换标签页、空间和面板时立即完成，无滑动或淡入淡出效果",
              more: "仅对 Search 生效，不受“系统设置”中“减弱动态效果”的影响。按 ⌘1–⌘9 选中的标签页和网页会立即呈现。",
              keys: [Motion.instantKey], words: ["animations", "motion", "instant", "faster", "reduce motion", "transitions"], advanced: true, within: "motion.extras"),

        // Tabs
        .init(id: "tabs.newPlace", group: "newtabs", icon: "arrow.right.to.line",
              title: "新标签页位置", detail: "链接或按 ⌘T 新建的标签页在标签栏中的打开位置",
              more: "选取“当前标签页之后”时，按住 ⌘ 点按的链接紧跟来源页。⌘T 默认在末尾新建，除非开启“⌘T 也在当前标签页之后打开”。固定标签页始终排在最前，组内链接留在组内。使用边栏时，选取“顶部”还会将新建标签页行放在标签页上方、分组下方。",
              keys: ["tabs.newPlace"], words: ["new tab position", "标签页位置", "new tab", "order"]),
        .init(id: "tabs.privateWindow", group: "newtabs", icon: "macwindow",
              title: "在独立窗口中打开无痕标签页", detail: "⇧⌘N 和“在无痕标签页中打开”为每个个人资料使用一个无痕窗口",
              keys: ["tabs.privateWindow"], words: ["隐私模式", "隐身模式", "private browsing", "incognito"], within: "tabs.newPlace"),
        .init(id: "tabs.newPrivate", group: "newtabs", icon: "eye.slash.circle",
              title: "默认新建无痕标签页", detail: "⌘T、+ 按钮和 ⌘N 均打开无痕标签页",
              more: "若设置了独立无痕窗口，则在其中打开。固定标签页、启动时恢复的标签页、普通标签页中的链接和“在分组中新建标签页”仍按原方式打开。",
              keys: ["tabs.newPrivate"], words: ["private browsing", "incognito", "always private", "private mode"], within: "tabs.newPlace"),
        .init(id: "tabs.newEveryTime", group: "newtabs", icon: "plus.square.on.square",
              title: "⌘T 始终新建标签页", detail: "已有空白标签页时也新建，与 Safari 一致",
              more: "关闭时，⌘T 会切换到已有的空白标签页，避免积累空白页。若已在新标签页中输入内容，该内容会保留，⌘T 会另开标签页。",
              keys: ["tabs.newEveryTime"], words: ["cmd t", "new tab", "empty tab", "blank tab", "another tab", "safari", "reuse"], within: "tabs.newPlace"),
        .init(id: "tabs.newAfterCurrent", group: "newtabs", icon: "arrow.right.to.line.compact",
              title: "⌘T 也在当前标签页之后打开", detail: "按 ⌘T 新建的标签页紧跟当前标签页，与按住 ⌘ 点按链接时一致",
              more: "从固定标签页新建时放在所有固定标签页之后，从分屏视图新建时放在分屏之后。从分组内新建时仍放在末尾，因为 ⌘T 新建的标签页不属于任何分组。",
              keys: ["tabs.newAfterCurrent"], words: ["cmd t", "new tab", "next to", "beside", "after current", "position", "order"], within: "tabs.newPlace"),
        .init(id: "tabs.frontBeside", group: "newtabs", icon: "arrow.turn.down.right",
              title: "前台打开的链接紧邻来源网页", detail: "在新标签页中打开的链接会放在来源标签页之后",
              more: "在来源页与新打开的标签页之间切换时，按点按顺序依次排列（与 ⌘-点按相同）。切换到其他任意标签页后，下次将重新从来源页后方排起。",
              keys: ["tabs.frontBeside"], words: ["target blank", "new tab", "order", "next to", "opener", "link"], kind: .note, findOnly: true),
        .init(id: "tabs.newAfterLast", group: "closing", icon: "plus.rectangle.on.rectangle",
              title: "关闭最后一个标签页时保留新标签页", detail: "否则将切换至固定标签页",
              keys: ["tabs.newAfterLast"], words: ["last tab"], kind: .note, findOnly: true),
        .init(id: "tabs.closeShortcut", group: "closing", icon: "xmark.rectangle",
              title: "⌘W 的关闭方式", detail: "默认收起分组中的标签页，卸载页面并保留所在行",
              kind: .wide, advanced: true),
        .init(id: "tabs.closeGroupedTabs", group: "closing", icon: "xmark.rectangle",
              title: "按一次 ⌘W 即关闭分组中的标签页", detail: "关闭此选项时，⌘W 收起页面并在分组中保留标签页",
              more: "右键点按分组中的标签页并选取“收起”可保留所在行。按 ⇧⌘T 重新打开已关闭的标签页。",
              keys: ["tabs.closeGroupedTabs"], words: ["cmd w", "tab groups", "close tab", "put away", "gray", "grey"],
              advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.keepWindow", group: "closing", icon: "macwindow",
              title: "关闭最后一个标签页时保留窗口", detail: "在最后一个空白标签页上按 ⌘W 会保留它，按 ⇧⌘W 关闭窗口",
              more: "与 Arc 一样，关闭最后一个页面会留下空白标签页。再次关闭时保留该页，避免多按一次 ⌘W 就关闭窗口。",
              keys: ["tabs.keepWindow"], words: ["last tab", "close window", "keep window", "cmd w"], advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.closeWindowWithPage", group: "closing", icon: "xmark.rectangle",
              title: "关闭最后一个页面时关闭窗口", detail: "在唯一的页面上按 ⌘W 直接关闭窗口，不再保留空白标签页",
              more: "与 Safari 和 Chrome 一样，仅在窗口只剩一个标签页时生效。若还有固定标签页或分组，行为保持原样。按 ⇧⌘T 可恢复窗口和页面。此选项与“关闭最后一个标签页时保留窗口”互斥。",
              keys: ["tabs.closeWindowWithPage"], words: ["last tab", "close window", "cmd w", "safari", "chrome"], advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.closeUnderField", group: "closing", icon: "xmark.square",
              title: "按 ⌘W 关闭地址栏下方的标签页", detail: "关闭此选项时，先收起地址栏",
              more: "适用于按 ⌘L 或 ⌘K 打开的悬浮地址栏，与 Safari 和 Chrome 一致。⌘T 打开的新标签页输入框仍会先收起。按 Esc 始终收起输入框。",
              keys: ["tabs.closeUnderField"], words: ["cmd w", "cmd l", "address field", "close tab", "safari", "chrome"], advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.closeGoesBack", group: "closing", icon: "arrow.uturn.backward",
              title: "关闭标签页后返回上一个查看的标签页", detail: "否则将切换至相邻标签页",
              more: "返回当前空间中上次查看的标签页（与 ⌃Tab 相同）。分屏视图的另一侧优先保留。",
              keys: ["tabs.closeGoesBack"], words: ["close", "previous tab", "recent"]),
        .init(id: "tabs.swipeBackCloses", group: "closing", icon: "xmark.circle",
              title: "轻扫返回以关闭由链接打开的标签页", detail: "返回先前的标签页，与 Safari 和 Arc 一致",
              more: "在由链接新开且无后退记录的标签页中，轻扫返回会显示关闭图标并关闭该标签页，随后返回上次查看的标签页。标签页内已浏览的页面仍按常规后退。仅支持轻扫手势，鼠标后退键在此不生效。",
              keys: ["tabs.swipeBackCloses"], words: ["swipe", "back", "close", "target blank", "new tab", "opener", "gesture", "link"], kind: .note, findOnly: true),
        .init(id: "home.grid", group: "newtabs", icon: "square.grid.4x3.fill",
              title: "在新标签页显示“主页”书签", detail: "在地址栏下方显示名为 Home 的书签文件夹中的网站",
              more: "在“书签”中创建名为 Home 的文件夹并添加网站：空白标签页会按顺序以带名称的磁贴展示其中最多 16 个网站。",
              keys: ["home.grid"], words: ["home", "home page", "start page", "new tab", "speed dial", "favorites"], kind: .note, findOnly: true),
        .init(id: "home.tiles", group: "newtabs", icon: "square.grid.3x2",
              title: "在新标签页显示常用网站", detail: "在地址栏下方显示网站磁贴，可直接添加、编辑和移动",
              more: "点按 + 添加网站，或右键点按标签页并选取“添加到新标签页”。右键点按磁贴可编辑或移除，也可点按悬停时出现的 × 移除。拖动磁贴，或用 Tab 选中后按 ⌘ 和方向键调整顺序。最多 12 个磁贴，存放在名为 Home 的书签文件夹中，各个人资料单独保存并随书签同步。无痕标签页仅可查看。新标签页不会为磁贴发起网络请求。",
              keys: ["home.tiles"], words: ["shortcuts", "tiles", "speed dial", "top sites", "most visited", "favorites", "new tab", "start page", "home"]),
        .init(id: "tabs.undoReopens", group: "closing", icon: "arrow.uturn.backward.circle",
              title: "按 ⌘Z 重新打开已关闭的标签页", detail: "刚关闭时按此快捷键即可重新打开，与 ⇧⌘T 一样。刚移入文件夹或分组的标签页也可撤回",
              more: "仅在上一步是关闭或移动标签页时生效。输入或点按其他内容后，⌘Z 恢复通常的撤销行为。文稿、绘图等自行处理 ⌘Z 的页面仍优先使用该快捷键。一起移动的标签页会一起还原。",
              keys: ["tabs.undoReopens"], words: ["undo", "reopen", "closed tab", "cmd z", "restore", "move", "folder", "group"], kind: .note, findOnly: true),
        .init(id: "tabs.switcher", group: "closing", icon: "arrow.left.arrow.right.square",
              title: "⌃Tab 切换器", detail: "快速按下 ⌃Tab 时切换到哪个标签页，以及是否包含固定标签页",
              kind: .wide, advanced: true),
        .init(id: "tabs.switcherBehindFirst", group: "closing", icon: "rectangle.stack",
              title: "按 ⌃Tab 切换至后台打开的链接", detail: "否则快速按 ⌃Tab 会返回之前所在的标签页",
              more: "通过 ⌘-点按、中键点按或“在新标签页中打开链接”打开的页面会在 ⌃Tab 切换器中紧随当前页排列（最新优先）。关闭时则排在上一个浏览的标签页之后。",
              keys: ["tabs.switcherBehindFirst"], words: ["ctrl tab", "switcher", "background", "recent", "new tab"], advanced: true, within: "tabs.switcher"),
        .init(id: "tabs.switcherLeavesOutPins", group: "closing", icon: "pin.slash",
              title: "⌃Tab 切换器不显示固定标签页", detail: "否则固定标签页会与普通标签页一同显示",
              more: "开启时，固定标签页留在原位，不出现在 ⌃Tab 切换器网格中。关闭时，切换器会包含处于活动或前台状态的固定标签页。",
              keys: ["tabs.switcherLeavesOutPins"], words: ["ctrl tab", "switcher", "pins", "pinned", "exclude"], advanced: true, within: "tabs.switcher"),
        .init(id: "tabs.keysLeaveOutPins", group: "closing", icon: "pin.slash",
              title: "“下一个标签页”、“上一个标签页”和 ⌘1–9 计入的固定标签页", detail: "计入全部固定标签页、仅计入方形固定标签页或全部跳过",
              more: "快捷键始终计入普通标签页。选取“仅方形固定标签页”时，先为方形固定标签页编号，并跳过文件夹内外的固定行。",
              keys: [TabKeyPins.key, TabKeyPins.legacyKey], words: ["next tab", "previous tab", "cmd 1", "numbers", "pins", "pinned", "rows", "squares", "exclude", "skip"], advanced: true, within: "tabs.switcher"),
        .init(id: "tabs.lazy", group: "newtabs", icon: "hourglass",
              title: "切换至后台标签页时再加载", detail: "后台打开的链接将等到你切换过去时才开始加载",
              more: "适用于 ⌘-点按、中键点按或从其他 App 批量打开的链接。⇧⌘-点按仍会立即跳转并加载。",
              keys: ["tabs.lazy"], words: ["lazy", "background"], advanced: true),
        .init(id: "tabs.popupWindows", group: "newtabs", icon: "macwindow.on.rectangle",
              title: "在独立小窗口中打开指定尺寸的弹窗", detail: "网站请求小窗口时，按指定尺寸打开独立窗口",
              more: "通话、登录或聊天等请求特定尺寸的窗口会像 Safari 一样以小窗口打开，弹窗拦截仍然有效。",
              keys: ["tabs.popupWindows"], words: ["pop-ups", "弹出式窗口", "弹窗", "popup", "pop-up", "window"], kind: .note, findOnly: true),
        .init(id: "tabs.sleep", group: "memory", icon: "moon.zzz",
              title: "休眠未使用的标签页", detail: "休眠的标签页会释放网页内存，返回时恢复到离开前的位置",
              more: "当前空间的固定标签页、正在播放声音或通话的页面以及输入过内容的页面会保持唤醒。可右键点按网站卡片让网站保持唤醒。",
              keys: ["tabs.sleep", SleepPace.key], words: ["memory", "discard", "suspend", "ram"], kind: .wide),
        .init(id: "tabs.sleep.selfSaving", group: "memory", icon: "doc.text",
              title: "允许自动存储内容的页面休眠，例如 Google 文档",
              detail: "即使输入过内容，Google 文档、表格和幻灯片也能休眠",
              more: "关闭时，输入过内容的标签页将保持唤醒。手动选取“使标签页休眠”始终会先询问。",
              keys: ["tabs.sleep.selfSaving"], words: ["google docs", "sheets", "slides", "autosave", "typed", "sleep", "awake"],
              within: "tabs.sleep"),
        .init(id: "tabs.marks", group: "tabbar", icon: "number",
              title: "标签页标题与指示标记", detail: "休眠标签页、快捷键编号、悬停显示内存、精简标题和 GitHub 拉取请求",
              kind: .wide, advanced: true),
        .init(id: "tabs.sleep.dim", group: "memory", icon: "moon",
              title: "调暗休眠标签页", detail: "休眠标签页的标题和图标会变暗，直至重新切换过去",
              keys: ["tabs.sleep.dim"], words: ["sleep", "dim", "fade", "inactive", "suspend"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.sleep.dimWaitingPins", group: "memory", icon: "pin.slash",
              title: "调暗启动后尚未打开的固定标签页", detail: "尚未载入页面的固定标签页会淡化显示，直至打开",
              more: "方形固定标签页会自动淡化，固定行仅在开启“调暗休眠标签页”后淡化。固定标签页打开后保持唤醒。关闭时，启动后尚未打开的固定标签页按正常亮度显示。",
              keys: ["tabs.sleep.dimWaitingPins"], words: ["pins", "pinned", "dim", "fade", "launch", "loaded", "unloaded", "sleep"],
              advanced: true, within: "tabs.marks"),
        .init(id: "pins.colours", group: "memory", icon: "paintpalette",
              title: "彩色方形固定标签页", detail: "休眠时保持亮度，选中时边框采用网站图标配色",
              more: "与 Arc 一样，选中的方块为纯色底，浅色窗口中为白色，深色窗口中为深灰色。边框按图标各处的颜色着色。黑色标志使用黑色边框，白底图标使用浅灰色，字母和 Search 内置页面使用灰色。仅适用于边栏顶部的方块。",
              keys: ["pins.colours"],
              words: ["arc", "pins", "pinned", "squares", "favorites", "favourites", "ring", "border", "outline", "colour", "color", "dim", "fade", "faded", "grey", "gray", "sleeping", "favicon"],
              advanced: true, within: "tabs.marks"),
        .init(id: "tabs.memory", group: "memory", icon: "memorychip",
              title: "悬停时显示标签页内存用量", detail: "在标题处显示该页面的 WebKit 进程所用内存",
              more: "将指针停在标签页上一秒即可查看，适用于边栏、顶部标签栏和分屏视图。多个页面可能共用进程，因此数值可能相同。休眠或空白标签页仍显示标题。",
              keys: ["tabs.memory"], words: ["ram", "process", "memory usage", "hover"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.close.after", group: "memory", icon: "timer",
              title: "自动关闭闲置标签页", detail: "固定、重命名和已分组的标签页将保留。按 ⇧⌘T 可恢复",
              more: "从上次离开该标签页起计时，Search 退出期间也会计入。无痕标签页、音频、通话及含输入内容的标签页将保留。",
              keys: ["tabs.close.after"], words: ["auto close", "archive", "clean up"]),
        .init(id: "tabs.shortcuts", group: "tabbar", icon: "command",
              title: "按住 ⌘ 时显示标签页编号", detail: "显示 ⌘1–9 对应的标签页。每个空间有独立按钮时，按住 ⌃ 显示空间编号",
              keys: ["tabs.shortcuts"], words: ["numbers", "shortcut", "space numbers", "control"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.pullRequestStatus", group: "tabbar", icon: "arrow.triangle.branch",
              title: "在标签页上显示 GitHub 拉取请求状态", detail: "在标题旁用图标标示打开、草稿、已合并或已关闭的拉取请求",
              more: "从 github.com 的拉取请求页头读取。页面未标明拉取请求及其状态时不显示图标。",
              keys: ["tabs.pullRequestStatus"], words: ["github", "PR", "merged", "draft", "closed"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.address", group: "tabbar", icon: "lock",
              title: "在当前标签页上显示网址", detail: "以网站域名替代标题，指针悬停时恢复显示标题",
              more: "非拉丁字符的仿冒域名将显示其真实编码，普通 http 网页会标示“不安全”。关闭时，当前标签页对这两种情况仍会予以提示。",
              keys: ["tabs.address"], words: ["url", "domain", "security", "address bar"]),
        .init(id: "tabs.click", group: "tabbar", icon: "cursorarrow.click",
              title: "点按标签页及其旁边的空白区域", detail: "保留标签页名称、双击重命名或双击空白处缩放窗口",
              kind: .wide, advanced: true),
        .init(id: "tabs.clickKeepsName", group: "tabbar", icon: "character.textbox",
              title: "点按当前标签页时保留名称", detail: "使用上方的地址栏或按 ⌘L 编辑网址",
              more: "开启“设置 › 外观 › 窗口 › 始终显示地址栏”后，点按当前标签页仍会显示标题，标签栏始终列出名称。右键菜单仍可重命名，选取“网站信息…”仍会显示网站卡片。",
              keys: ["tabs.clickKeepsName"],
              words: ["click", "tab name", "title", "keep name", "address bar", "edit address", "url", "sidebar", "rename", "arc"], advanced: true, within: "tabs.click"),
        .init(id: "tabs.clickRenames", group: "tabbar", icon: "pencil",
              title: "双击以重命名", detail: "点按当前标签页即可编辑名称",
              more: "点按当前标签页即可编辑名称，效果与右键菜单的“重命名”相同。按 ⌘L 编辑网址。",
              keys: ["tabs.clickRenames"],
              words: ["rename", "name", "title", "double click", "click", "tab name"], advanced: true, within: "tabs.click"),
        .init(id: "tabs.doubleClickTitleBar", group: "tabbar", icon: "macwindow",
              title: "双击标签页旁的空白处缩放窗口", detail: "双击空白处可最大化窗口或恢复原大小",
              more: "双击顶部标签栏、边栏或窗口边框的空白处可最大化窗口，再次双击即可恢复。",
              keys: ["tabs.doubleClickTitleBar"],
              words: ["双击最大化", "双击放大", "最大化窗口", "double click", "double-click", "title bar", "titlebar", "zoom", "maximise", "maximize", "minimise", "minimize", "empty space", "new tab", "tab bar"], kind: .note, findOnly: true),
        .init(id: "tabs.clearKeepsFront", group: "tabbar", icon: "trash.slash",
              title: "清除时保留当前标签页", detail: "首次点按会保留当前标签页和已选中的标签页",
              more: "点按标签页上方的“清除”可保留当前标签页、分屏两侧的页面，以及按住 ⌘ 或 ⇧ 点按选中的标签页。再次点按可关闭剩余普通标签页。按 ⇧⌘T 可恢复上次清除的标签页。",
              keys: ["tabs.clearKeepsFront"], words: ["clear", "close tabs", "keep active tab", "arc", "zen", "loose tabs"], advanced: true, within: "tabs.click"),
        .init(id: "tabs.tidy", group: "tabbar", icon: "sparkles",
              title: "精简标签页标题", detail: "使用 Apple 智能将较长的网页标题缩短为页面主题",
              more: "由 macOS 内置模型在此 Mac 上处理，页面信息保留在本机。手动命名的标签页会保留名称。网页标题发生变化时，会先显示新标题，再进行精简。",
              keys: ["tabs.tidy"], words: ["apple intelligence", "ai", "title", "short", "clean", "tidy", "arc"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.mirror", group: "tabwindows", icon: "rectangle.on.rectangle",
              title: "在所有窗口中同步标签页", detail: "每个窗口都显示同一空间中打开的标签页",
              more: "在任一窗口打开、关闭、移动、分组或重命名标签页，其他窗口都会同步更新。各窗口独立渲染网页，同一标签页可在两个窗口中同时查看。无痕标签页仅限于所在窗口，关闭某个窗口不会影响其他窗口中的标签页。",
              keys: ["tabs.mirror"], words: ["mirror", "arc", "sync tabs", "shared tabs", "every window", "all windows", "same tabs", "windows"], advanced: true),
        .init(id: "tabs.livePages", group: "tabwindows", icon: "macwindow.and.cursorarrow",
              title: "将页面移至正在使用的窗口", detail: "与 Arc 一样，每个标签页在所有窗口间共用一个实时页面",
              more: "在其他窗口选中标签页时，会直接移入原页面，保留输入内容、滚动位置、视频、通话或速览，无需重新载入。原窗口会显示“正在其他窗口中显示”和“移至此处”。关闭当前窗口后，页面会保留在同一空间的其他窗口中。固定标签页也适用，无痕固定标签页仅留在原窗口。",
              keys: ["tabs.livePages"], words: ["arc", "live", "move page", "reload", "load again", "same page", "one page", "every window", "windows", "bring here", "call", "pin", "pinned"],
              parent: "tabs.mirror", advanced: true, within: "tabs.mirror"),

        // Browsing
        .init(id: "search.engine", group: "search", icon: "magnifyingglass",
              title: "默认搜索引擎", detail: "非网址内容将发送到此处进行搜索",
              keys: ["search.engine", "search.custom", "search.customSuggest"],
              words: ["search with", "google", "duckduckgo", "engine", "kagi", "bing", "suggestions"]),
        .init(id: "search.shift", group: "search", icon: "shift",
              title: "按 Shift-Return 使用的搜索引擎", detail: "关闭时，Shift-Return 与 Return 效果相同",
              more: "一键调用第二个搜索引擎：按 Return 使用默认引擎，按 Shift-Return 则将输入内容原样发给此引擎。",
              keys: ["search.shift", "search.shiftCustom"], words: ["shift enter", "second engine", "alternate", "google", "perplexity"], advanced: true),
        .init(id: "search.suggest", group: "search", icon: "text.magnifyingglass",
              title: "搜索引擎建议", detail: "将输入内容发送至搜索引擎以获取搜索建议",
              more: "建议显示在地址栏下方。自定义引擎可在“搜索引擎”中设置建议网址。无痕标签页中的输入和网址均不会发送。",
              keys: ["search.suggest"], words: ["suggestions", "autocomplete", "suggest"]),
        .init(id: "field.top", group: "search", icon: "return",
              title: "按回车键采用首条建议", detail: "按回车键前往列表首项，而非搜索输入的内容",
              more: "像 Arc 命令栏一样，输入时自动选中首个结果。按 ↑ 取消选中，再按回车键搜索输入的内容。输入完整网址仍会直接前往。",
              keys: ["field.top"], words: ["arc", "enter", "return", "first suggestion", "top hit", "autocomplete", "arrow keys", "command bar"], advanced: true),
        .init(id: "search.keywords", group: "search", icon: "character.cursor.ibeam",
              title: "网站搜索快捷词", detail: "在搜索词前加一个关键词即可定向到该网站：\"yt cats\"",
              keys: ["search.keywords"], words: ["site shortcuts", "keyword", "bang"]),
        .init(id: "links.little", group: "links", icon: "rectangle.on.rectangle",
              title: "打开其他 App 中链接的位置", detail: "在小窗口中快速查看，或在 Search 标签页中打开",
              more: "按 Esc 可关闭小窗口，选取“在 Search 中打开”（⌘O）可将其转为标签页。标签页默认在浏览器窗口当前的空间中打开，仍遵循空间分配、空间选择器和重用已有标签页的设置。",
              keys: [Preferences.littleKey], words: ["small window", "little arc", "mini window", "external links", "browser tab", "last-used space"]),
        .init(id: "links.little.tabs", group: "links", icon: "arrow.right.square",
              title: "跳转至已打开该网页的标签页", detail: "从其他 App 打开链接时切换到已有标签页，避免重复打开",
              keys: ["links.little.tabs"], words: ["switch to tab", "already open", "duplicate", "existing tab"], within: "links.little"),
        .init(id: "reader.follows", group: "reading", icon: "circle.righthalf.filled",
              title: "阅读模式跟随浅色与深色外观", detail: "深色窗口下以深底浅字显示文章",
              more: "角落的小开关可将文章设为浅色、深色或跟随窗口，并记住用于下一篇。",
              keys: ["reader.follows"], words: ["reading mode", "reader", "dark"], kind: .note, findOnly: true),
        .init(id: "float.style", group: "video", icon: "pip",
              title: "悬浮视频", detail: "Search 自带悬浮窗，或 macOS 原生画中画",
              more: "Search 悬浮窗无需点按即可浮出视频并保持网页活跃。画中画则采用与 Safari 相同的系统原生控件。",
              keys: ["float.style"], words: ["pip", "picture in picture", "mini player"]),
        .init(id: "float.own", group: "video", icon: "pip.exit",
              title: "自动浮出视频", detail: "离开视频所在标签页或切换出 Search 时自动浮出正在播放的视频",
              more: "返回时视频会回到原标签页。若窗口仍在另一块屏幕上可见，视频会留在原处。仍可按 ⇧⌘P 手动悬浮。Google Meet 通话使用单独的“Google Meet 自带的小窗口”设置。",
              keys: ["float.leave", "float.away"], words: ["pip", "picture in picture", "switch apps"], kind: .wide),
        .init(id: "float.minimize", group: "video", icon: "minus.circle",
              title: "最小化悬浮视频", detail: "点按按钮可将悬浮视频收起缩小，再次点按即可恢复",
              keys: ["float.minimize"], words: ["minimize", "pip", "collapse", "small"], kind: .note, findOnly: true),
        .init(id: "meet.pip", group: "video", icon: "person.2.crop.square.stack",
              title: "Google Meet 自带的小窗口", detail: "离开 Meet 通话标签页时，用带有 Meet 控件的小窗口继续通话",
              more: "与 Chrome 一样，通话画面和 Meet 自带的静音、摄像头及离开按钮会悬浮在所有 App 上方的角落。返回通话页面或点按 Meet 的返回标签页按钮即可关闭。按 Meet 的要求，Search 会向其标识为 Chrome。",
              keys: ["meet.pip"], words: ["google meet", "meet", "picture in picture", "pip", "mini window", "call", "video call", "document picture-in-picture"], kind: .note, findOnly: true),
        .init(id: "media.click", group: "video", icon: "play.slash",
              title: "自动播放", detail: "视频是否自动播放及是否启用声音",
              more: "与 Safari 一样，“停止播放有声媒体”允许静音视频自动播放，点按后才播放声音。可通过网站卡片单独允许声音。“全部允许”允许所有网站有声播放，“从不”要求点按后才播放。",
              keys: [Preferences.waitsKey, Preferences.soundKey],
              words: ["autoplay", "auto-play", "videos wait for a click", "sound", "allow all", "never auto-play", "stop media with sound"]),
        .init(id: "video.keys", group: "video", icon: "space",
              title: "使用空格键和方向键控制视频", detail: "与 Chrome 一样，按空格键播放或暂停已点按的视频，按 ← → 快退或快进五秒",
              more: "适用于使用浏览器原生控件的视频。YouTube 等网站自带的播放器仍使用自己的快捷键。",
              keys: ["video.keys"], words: ["space bar", "spacebar", "arrow keys", "seek", "pause", "play", "keyboard", "video"], kind: .note, findOnly: true),
        .init(id: "fullscreen.extras", group: "video", icon: "arrow.up.left.and.arrow.down.right",
              title: "全屏", detail: "按两次 Esc 退出，并在独立桌面中保持窗口活跃",
              kind: .wide, advanced: true),
        .init(id: "fullscreen.escapeTwice", group: "video", icon: "escape",
              title: "连按两次 Esc 退出全屏", detail: "首次按下时显示提示，与 Arc 一致",
              keys: ["fullscreen.escapeTwice"], words: ["escape", "full screen"], advanced: true, within: "fullscreen.extras"),
        .init(id: "fullscreen.keepsWindow", group: "video", icon: "macwindow",
              title: "全屏播放视频时保持窗口可用", detail: "视频在另一桌面全屏播放时，原窗口及其标签页仍可正常操作",
              keys: ["fullscreen.keepsWindow"], words: ["full screen", "desktop", "space", "video"], advanced: true, within: "fullscreen.extras"),
        .init(id: "translate.target", group: "pages", icon: "translate",
              title: "翻译语言", detail: "网页在这台 Mac 本地完成翻译",
              keys: ["translate.target"], words: ["translate", "language"]),
        .init(id: "pageZoom", group: "pages", icon: "plus.magnifyingglass",
              title: "页面缩放", detail: "所有网站的默认缩放比例。使用 ⌘+ 和 ⌘− 调整的比例会按网站分别记住",
              keys: ["pageZoom"], words: ["zoom", "size", "scale"]),
        .init(id: "pages.capture", group: "pages", icon: "camera.viewfinder",
              title: "网页截图", detail: "使用“显示”菜单中的“截屏…”拷贝选区、元素或完整网页",
              more: "拖动选择区域、点按元素或选取“整个页面”，按 Esc 取消。图片会拷贝到剪贴板并以 PNG 格式存储在下载文件夹中。开启“仅拷贝截屏”后只会拷贝。",
              keys: ["pages.capture"], words: ["screenshot", "capture", "snapshot", "picture", "png", "arc"], kind: .note, findOnly: true),
        .init(id: "pages.extras", group: "pages", icon: "camera.viewfinder",
              title: "截屏、隐藏元素和网页脚本", detail: "仅拷贝截屏、移动或缩放元素，以及运行自己的脚本",
              kind: .wide, advanced: true),
        .init(id: "pages.capture.copyOnly", group: "pages", icon: "doc.on.clipboard",
              title: "仅拷贝截屏", detail: "将图片拷贝到剪贴板，跳过下载文件夹",
              keys: ["pages.capture.copyOnly"], words: ["screenshot", "capture", "clipboard", "copy", "png", "downloads", "save"], advanced: true, within: "pages.extras"),
        .init(id: "hiding.shapes", group: "pages", icon: "arrow.up.and.down.and.arrow.left.and.right",
              title: "使用“隐藏元素”移动和调整大小", detail: "拖动描边区域移动元素，拖动右侧或底部边缘调整大小",
              more: "更改会像隐藏的元素一样按网站保存，可在“此网站上隐藏的元素”中查看并恢复。按 ⌘Z 撤销上次更改，单击仍会隐藏元素。",
              keys: ["hiding.shapes"], words: ["hide elements", "move", "resize", "drag", "size", "position", "zap", "arc", "boost"], advanced: true, within: "pages.extras"),
        .init(id: "sites.scripts", group: "pages", icon: "chevron.left.forwardslash.chevron.right",
              title: "运行自己的网页脚本", detail: "运行 Scripts 文件夹中声明了适用网址的 JavaScript 文件",
              more: "默认关闭。将包含 @match 标头的 .js 文件放入 Application Support/Search/Scripts。无痕标签页和 Search 内置页面始终停用这些脚本。",
              keys: ["sites.scripts"], words: ["userscript", "user script", "user scripts", "greasemonkey", "tampermonkey", "violentmonkey", "javascript", "js", "script", "scripts", "match", "inject", "custom script"], kind: .wide, advanced: true, within: "pages.extras"),
        .init(id: "sites.styles", group: "pages", icon: "paintbrush",
              title: "自定义网站样式", detail: "用自己的规则改变网站外观，前往“显示 › 编辑网站样式…”",
              more: "类似 Arc 的 Boosts，输入时即实时生效于该网站所有页面。仅支持 CSS，Search 不会在网页中运行自定义脚本。关闭后所有样式均会保留但暂不生效。",
              keys: ["sites.styles"], words: ["boost", "boosts", "css", "style", "stylesheet", "customize", "custom css", "arc", "theme"], findOnly: true),
        .init(id: "pages.120", group: "pages", icon: "speedometer",
              title: "120 Hz 网页刷新率", detail: "在支持的屏幕上获得更流畅的滚动体验，接通电源时启用更省电",
              more: "网页动画与滚动最高可达每秒 120 帧，而非 Safari 的 60 帧。",
              keys: ["pages.120.mode", "pages.120"], words: ["promotion", "frame rate", "fps", "smooth", "120"], advanced: true),

        // Spaces & Pins
        .init(id: "arc.setup", group: "arc", icon: "wand.and.stars",
              title: "设为 Arc 风格", detail: "使用左侧标签栏、空间、固定行和 Arc 的操作习惯，例如在 12 小时后关闭标签页",
              more: "同时启用悬浮栏新建标签页、自动悬浮视频、轻扫返回以关闭由链接打开的标签页，以及按住 Shift 点按链接以速览。仅调整尚未启用的选项，撤销可恢复之前的设置。",
              words: ["arc", "the browser company", "auto archive", "archive", "peek", "picture in picture", "swipe back"]),
        .init(id: "arc.import", group: "arc", icon: "square.and.arrow.down",
              title: "导入 Arc 的空间与固定标签页", detail: "从这台 Mac 上的 Arc 读取你的空间、固定标签页与文件夹",
              words: ["arc", "import"]),
        .init(id: "spaces", group: "spaces", icon: "square.stack.3d.up",
              title: "空间", detail: "相互独立的标签页集合，可用 ⌃1–⌃9 或轻扫切换",
              more: "每个空间都可与其他空间共享登录状态或独立登录，之后可在菜单中更改。若已启用“调度中心”的 Control-1 至 Control-9 快捷键，系统会优先使用。",
              keys: ["spaces"], words: ["workspaces", "profiles", "reorder", "order", "arrange"]),
        .init(id: "spaces.extras", group: "spaces", icon: "rectangle.3.group",
              title: "更多空间设置", detail: "⌘1–⌘9、独立空间按钮、询问链接打开位置及跨空间共用标签页",
              kind: .wide, advanced: true),
        .init(id: "spaces.commandNumbers", group: "spaces", icon: "command",
              title: "使用 ⌘1–⌘9 切换空间", detail: "标签页切换改为 ⌃1–⌃9，与 Arc 一致",
              more: "两组快捷键互换位置。你在“键盘与鼠标 › 快捷键”中自定义的空间快捷键保持不变。若在“调度中心”中启用了 Control-1 至 Control-9，系统快捷键将优先生效。",
              keys: [Preferences.spacesOnCommandKey],
              words: ["arc", "cmd", "command", "control", "ctrl", "spaces", "numbers", "digits", "shortcut", "keys", "⌘1", "⌃1", "switch spaces", "swap"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.buttons", group: "spaces", icon: "square.grid.3x1.below.line.grid.1x2",
              title: "每个空间单独显示按钮", detail: "所有空间并列于书签旁，一键即可切换",
              more: "用一排按钮取代单个空间图标及其菜单。点按当前空间可打开菜单，点按末尾的 + 可新建空间（可在下方关闭）。按钮位于边栏底部时居中排列。",
              keys: [Preferences.spaceButtonsKey],
              words: ["arc", "spaces", "buttons", "icons", "switcher", "dot", "footer", "bottom"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.dots", group: "spaces", icon: "circle.grid.2x1",
              title: "将其他空间显示为圆点", detail: "当前空间保留自己的图标",
              more: "其他空间按原顺序显示为各自颜色的小圆点，未设颜色时使用灰色。悬停查看名称，点按即可切换。",
              keys: [Preferences.spaceDotsKey],
              words: ["zen", "dots", "spaces", "buttons", "small", "compact", "footer"], parent: "spaces.buttons", advanced: true, within: "spaces.extras"),
        .init(id: "spaces.plus", group: "spaces", icon: "plus",
              title: "在最后一个空间后显示 +", detail: "用于新建空间，与空间菜单中的“新建空间…”相同",
              more: "关闭后，该行仅显示空间按钮，仍可从空间菜单中选取“新建空间…”。",
              keys: [Preferences.spacePlusKey],
              words: ["plus", "+", "new space", "add", "button", "hide", "spaces", "footer"], parent: "spaces.buttons", advanced: true, within: "spaces.extras"),
        .init(id: "spaces.heading", group: "spaces", icon: "text.alignleft",
              title: "在标签页上方显示空间名称", detail: "像 Arc 一样显示空间图标和名称",
              more: "在方形固定标签页下方显示一行文字，图标使用空间颜色，无需查看边栏底部即可识别当前空间。仅图标模式下隐藏。",
              keys: [Preferences.spaceHeadingKey],
              words: ["arc", "spaces", "name", "title", "heading", "header", "label"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.wrap", group: "spaces", icon: "arrow.triangle.2.circlepath",
              title: "循环切换空间", detail: "最后一个空间之后回到第一个，第一个之前回到最后一个",
              more: "轻扫、在标签栏上滚动鼠标滚轮、选择“下一个空间”或“上一个空间”以及按鼠标前进或后退键时，均会循环切换。仍可通过菜单新建空间。只有一个空间时，继续切换仍会打开新建空间卡片。默认关闭。",
              keys: [Preferences.wrapSpacesKey],
              words: ["spaces", "wrap", "loop", "cycle", "round", "ends", "circular", "ring"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.spread", group: "spaces", icon: "rectangle.split.3x1",
              title: "并排显示所有空间", detail: "在底部显示按钮，一次展开所有空间中的标签页",
              more: "再次点按按钮或点按任意空间中的标签页即可收起。点按空间名称可切换到该空间。",
              keys: [Preferences.spreadDoorKey],
              words: ["spaces", "all", "overview", "expand", "side by side", "columns", "panels", "spread", "footer", "bottom"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.spreadPages", group: "spaces", icon: "sidebar.left",
              title: "在空间旁显示 Search 内置页面", detail: "在面板位置显示书签、下载、设置、历史记录和归档",
              more: "展开空间后，⌘,、⇧⌘J、历史记录、已归档的标签页和书签列表也会在此打开。点按“空间”可恢复空间面板。",
              keys: [Preferences.spreadPagesKey],
              words: ["spaces", "side by side", "tray", "bookmarks", "downloads", "settings", "history", "archive", "panel", "spread"], advanced: true, within: "spaces.extras"),
        .init(id: "profiles", group: "spaces", icon: "person.2",
              title: "个人资料", detail: "拥有各自登录状态、历史记录与书签的空间",
              more: "默认使用各自的窗口，开启“单窗口切换个人资料”后可共用窗口。扩展、密码和设置共享。使用个人资料旁的箭头调整顺序，数字快捷键也会随之改变。",
              words: ["profile", "accounts", "work", "personal", "reorder", "order", "shortcuts"]),
        .init(id: "profiles.oneWindow", group: "spaces", icon: "macwindow",
              title: "单窗口切换个人资料", detail: "所有个人资料的空间均在同一窗口中原地切换",
              more: "选择其他个人资料的空间时，会将其窗口原地切换至当前位置，各自保持独立登录状态。关闭该窗口将同时关闭所有关联窗口。",
              keys: ["profiles.oneWindow"], words: ["arc", "profiles", "single window", "merge"], parent: "profiles", advanced: true),
        .init(id: "spaces.links", group: "spaces", icon: "arrow.triangle.branch",
              title: "将链接发送到空间", detail: "所选网站的链接将在对应空间中打开，并使用该空间的登录状态",
              more: "适用于来自其他 App 的链接，以及其他空间中的页面在新标签页里打开的链接。网站范围包含子域名。手动输入的网址、在原标签页中打开的链接及无痕标签页仍留在原处。右键点按标签页可将其网站分配给当前空间。“其他所有链接”可将来自其他 App 且未匹配网站规则的链接送至指定空间。",
              keys: [SpaceRoutes.key, SpaceRoutes.rulesKey, SpaceRoutes.otherKey],
              words: ["arc", "air traffic control", "route", "routing", "rules", "domain", "site", "open in space", "default space", "default profile", "everything else", "links from other apps"],
              parent: "spaces"),
        .init(id: "links.ask", group: "spaces", icon: "questionmark.square.dashed",
              title: "打开其他 App 的链接时询问空间",
              detail: "在加载前选择要用于打开其他 App 链接的空间",
              more: "弹出小面板列出所有空间：按数字键可在对应空间打开链接，按 Return 键可在已标记的空间中打开。开启“将链接发送到空间”后，选择“始终”可为该网站保存规则。",
              keys: ["links.ask", "links.ask.last"],
              words: ["choose space", "which space", "links from other apps", "panel", "ask"], advanced: true, within: "spaces.extras"),
        .init(id: "pins.sameTab", group: "spaces", icon: "pin",
              title: "跨空间共用同一标签页",
              detail: "在所有空间中保留的固定标签页，可在共享登录状态的空间之间共用页面",
              more: "在同一窗口的其他空间打开共享的固定标签页，即可从原处继续，无需重新载入。",
              keys: ["pins.sameTab"], words: ["shared pins", "video", "playback", "scroll"], advanced: true, within: "spaces.extras"),
        .init(id: "pins.keep", group: "pins", icon: "pin.circle",
              title: "固定标签页保留原网站", detail: "外部链接将在固定标签页上方打开，按 ⌘W 可返回主页",
              more: "与 Arc 和 Safari 一样，固定标签页中的跨站链接会在上方打开速览。按 ⌘W 关闭或退出 Search 时仍打开的固定标签页，再次打开时回到原固定页面。开启“在新标签页中打开固定标签页中的链接”后改为新建标签页。",
              keys: ["pins.home", "pins.peek"], words: ["pinned tabs", "go home", "reset pin"], kind: .note, findOnly: true),
        .init(id: "pins.list", group: "pins", icon: "list.bullet.rectangle",
              title: "固定行", detail: "在方块固定标签页下方以行显示，其余标签页上方显示“清除”",
              more: "与 Arc 一样，常用网站可固定为方块，常看页面可固定为行，其他标签页上方有“清除”分隔线。右键点按标签页即可固定为行。偏离固定页面后，点按图标可返回。",
              keys: ["pins.list"], words: ["pinned rows", "arc", "pinned", "back to pinned page", "reset pin", "favicon", "go home"], parent: "tabs.layout"),
        .init(id: "pins.preview", group: "pins", icon: "rectangle.on.rectangle",
              title: "悬停时预览固定标签页", detail: "将指针停在固定标签页上即可查看页面预览和未读数",
              more: "稍作停留后，旁边的小卡片会显示当前页面或休眠前的画面、标题及 Gmail 等网页邮箱的未读邮件数。预览不会载入或唤醒页面，也不会截取无痕标签页的画面。",
              keys: ["pins.preview"],
              words: ["preview", "hover", "hover card", "glance", "peek", "thumbnail", "pinned", "gmail", "unread", "calendar", "arc"], kind: .note, findOnly: true),
        .init(id: "pins.folders", group: "pins", icon: "folder",
              title: "固定行中的文件夹", detail: "在文件夹中整理固定行并支持嵌套，与 Arc 一样",
              more: "右键点按固定行并选择“新建文件夹”，或将固定行拖到文件夹上。点按即可折叠文件夹，最多支持三级嵌套。从 Arc 导入数据时会保留原有文件夹结构。“新建实时文件夹…”可通过网站的 RSS 或 Atom 订阅源自动填充内容，并每半小时刷新一次。",
              keys: ["pins.folders"],
              words: ["arc", "folder", "folders", "nested", "subfolder", "pinned folder", "pinned tabs", "organise", "organize",
                      "live folder", "feed", "rss", "atom"], kind: .note, findOnly: true),
        .init(id: "pins.clicks", group: "pins", icon: "pin",
              title: "点按固定标签页", detail: "按住 ⌘ 点按可打开标签页，固定标签页中的链接在旁边打开",
              kind: .wide, advanced: true),
        .init(id: "pins.folderPeek", group: "pins", icon: "folder.badge.questionmark",
              title: "速览已收起的文件夹和分组", detail: "将指针停在已收起的文件夹或标签页组上，即可查看页面列表",
              more: "悬停半秒后，边栏旁会列出文件夹直属的页面。最近打开的页面排在前面，尚未打开的页面按文件夹顺序排列。点按可打开页面，文件夹保持收起。动态文件夹除外。已收起的标签页组标题也支持此功能，使用顶部标签栏时列表显示在标题下方。",
              keys: ["pins.folderPeek"],
              words: ["arc", "folder", "folded", "collapsed", "peek", "preview", "hover", "list", "pinned folder", "recent", "tab group", "group"],
              parent: "pins.list", advanced: true),
        .init(id: "tabs.preview", group: "pins", icon: "rectangle.on.rectangle",
              title: "悬停时预览所有标签页", detail: "边栏中的普通标签页也可显示固定标签页的预览卡片",
              more: "将指针停在标签页行、图标磁贴或速览列表中的页面上，稍后会显示页面画面、标题及未读数。休眠页面显示休眠前的画面。当前标签页不显示预览。固定标签页始终可预览。",
              keys: ["tabs.preview"],
              words: ["preview", "hover", "hover card", "glance", "thumbnail", "tab preview", "tab hover", "chrome"],
              advanced: true, within: "pins.folderPeek"),
        .init(id: "pins.slash", group: "pins", icon: "slash.circle",
              title: "偏离固定页面时在固定行显示斜杠",
              detail: "在图标与标题之间显示斜杠，直至返回原页面",
              more: "与 Arc 一样，在固定行中打开链接或输入其他网址后，会依次显示图标、斜杠和当前页面标题。返回原页面或将当前页面设为固定页面后，斜杠消失。仅适用于固定行。",
              keys: ["pins.slash"],
              words: ["arc", "slash", "pinned row", "pinned url", "away", "wandered", "navigated", "indicator", "separator"],
              advanced: true, within: "pins.clicks"),
        .init(id: "pins.commandNewTab", group: "pins", icon: "command",
              title: "按住 ⌘ 点按固定标签页以在新标签页中打开",
              detail: "在新标签页中打开固定标签页的网站，或将已跳转的页面移至普通标签页",
              more: "与 Arc 一样：按住 ⌘ 点按固定标签页会在其原地址打开新标签页；若固定标签页已离开原页面，当前页面会保留在普通标签页中，固定标签页则恢复为主页。关闭后，按住 ⌘ 点按会将固定标签页加入多选。",
              keys: ["pins.commandNewTab"],
              words: ["command click", "cmd click", "pinned", "arc", "selection", "multi select"], advanced: true, within: "pins.clicks"),
        .init(id: "pins.linksNewTab", group: "pins", icon: "arrow.up.forward.square",
              title: "在新标签页中打开固定标签页中的链接",
              detail: "点按链接时在普通标签页旁打开，固定标签页保留原页面",
              more: "适用于文件夹内外的固定标签页及站内外链接。重定向、表单、页内跳转和网站自身的登录页仍在原标签页中打开。关闭时，站内链接在原标签页打开，与 Arc 一致。开启后优先于固定标签页的跨站速览。",
              keys: ["pins.linksNewTab"],
              words: ["pinned", "pinned folder", "links", "new tab", "arc", "pin stays", "open links"], advanced: true, within: "pins.clicks"),
        .init(id: "pins.crossDeletes", group: "pins", icon: "xmark.circle",
              title: "点按固定行的 × 删除固定标签页",
              detail: "悬停时，用删除按钮替换收起页面的减号",
              more: "点按一次即可删除固定标签页并关闭页面，与菜单中的“删除”相同。按 ⇧⌘T 可将页面恢复为普通标签页。已收起的固定行也显示 ×。关闭时，减号会像 Arc 一样卸载页面并保留固定行。仅适用于固定行。",
              keys: ["pins.crossDeletes"],
              words: ["remove pin", "delete pin", "unpin", "minus", "cross", "close pin", "pinned row", "arc"], advanced: true, within: "pins.clicks"),
        .init(id: "newtab.floating", group: "opening", icon: "rectangle.and.text.magnifyingglass",
              title: "在悬浮栏中新建标签页", detail: "按 ⌘T 在页面上方呼出地址栏，与 Arc 一样",
              more: "按 Return 键在新标签页中打开输入的内容；按 Esc、⌘W 或点按外部即可关闭。",
              keys: ["newtab.floating"], words: ["command bar", "cmd t", "spotlight"]),
        .init(id: "field.extras", group: "opening", icon: "character.cursor.ibeam",
              title: "⌘T 输入框", detail: "在窗口中居中显示，并查找已打开的标签页",
              kind: .wide, advanced: true),
        .init(id: "field.window", group: "opening", icon: "rectangle.center.inset.filled",
              title: "在窗口中央显示悬浮地址栏", detail: "将悬浮地址栏和空白标签页的输入框相对窗口居中",
              more: "在网页上按 ⌘T 或 ⌘L 时，输入框会像 Arc 和 Zen 一样显示在偏上的位置，边栏与页面一起变暗。空白标签页的输入框保持原高度，分屏视图的每个空白窗格保留自己的输入框。关闭时，输入框在边栏旁的页面区域内居中。",
              keys: ["field.window"], words: ["command bar", "cmd t", "cmd l", "spotlight", "centre", "center", "position", "arc", "zen"], advanced: true, within: "field.extras"),
        .init(id: "newtab.high", group: "opening", icon: "arrow.up.to.line",
              title: "将新标签页输入框上移", detail: "空白标签页的输入框靠近窗口顶部",
              more: "与开启窗口居中后按 ⌘L 的位置一致，让新标签页的背景图片中央保持可见。关闭时，输入框位于中央略偏上方。",
              keys: ["newtab.high"], words: ["new tab", "empty tab", "field", "position", "higher", "top", "y axis", "theme", "background", "picture"], advanced: true, within: "field.extras"),
        .init(id: "newtab.recent", group: "opening", icon: "clock.arrow.circlepath",
              title: "新建标签页时显示最近访问", detail: "在输入前，⌘T 呼出的地址栏会列出最近访问的三个页面",
              more: "默认选中“打开空白标签页”。按 ↓ 可选择此 Mac 历史记录中的最近访问。已打开的页面会略过，无痕标签页中不显示最近访问。",
              keys: ["newtab.recent"], words: ["recent", "history", "suggestions", "cmd t", "last visited"], kind: .note, findOnly: true),
        .init(id: "newtab.arc", group: "opening", icon: "rectangle.stack",
              title: "⌘T 查找已打开的标签页", detail: "输入时自动匹配已打开的标签页或固定标签页，按 Return 键直接切换",
              more: "输入时优先匹配已打开的标签页，其次是固定标签页，最后是历史记录补全，按 Return 键即可切换到已有页面而无需重复打开。按 ↑ 可取消选中标签页，再按 Return 键打开输入的内容。",
              keys: ["newtab.arc"], words: ["arc", "open tabs", "switch tab", "pins", "cmd t", "tab search"], advanced: true, within: "field.extras"),
        .init(id: "commandbar", group: "opening", icon: "chevron.right.square",
              title: "地址栏命令", detail: "在地址栏中直接输入 \"settings\" 或 \"new tab\" 即可前往",
              more: "输入部分名称（如 \"down\" 或 \"dwn\"）会在列表下方显示对应命令，涵盖名称包含所输字词的所有菜单命令和设置页面，类似 Arc 的命令栏。",
              keys: ["commandbar"], words: ["commands", "command palette"], kind: .note, findOnly: true),
        .init(id: "news.note", group: "opening", icon: "sparkles",
              title: "更新后显示提示", detail: "首次打开新版本时显示简短的更新卡片",
              keys: [Preferences.updateNoteKey], words: ["update", "updates", "what's new", "whats new", "popup", "pop-up", "card", "release notes", "after update"]),
        .init(id: "start.fresh", group: "opening", icon: "sunrise",
              title: "启动 Search 时", detail: "选择新标签页时，仅恢复固定标签页、分组和已命名的标签页",
              keys: [Preferences.freshKey], words: ["restore", "session", "startup", "fresh window", "continue where you left off", "new tab page"]),

        // Passwords
        .init(id: "passwords.open", group: "passwords", icon: "key.viewfinder",
              title: "你的密码", detail: "安全存储在 Mac 上，使用触控 ID 查看", words: ["keychain"]),
        .init(id: "passwords.save", group: "passwords", icon: "square.and.arrow.down",
              title: "提示存储密码", detail: "每个网站仅询问一次，拒绝后不再提示",
              keys: ["passwords.save"], words: ["save password"]),
        .init(id: "passwords.fill", group: "passwords", icon: "rectangle.and.pencil.and.ellipsis",
              title: "自动填充登录信息", detail: "点按登录框即可在下方显示该网站的账户",
              keys: ["passwords.fill"], words: ["autofill", "login"]),
        .init(id: "passwords.fill.prove", group: "passwords", icon: "touchid",
              title: "填充前要求使用触控 ID", detail: "在网页上填充已存储的密码前，使用触控 ID 或 Mac 密码验证身份",
              more: "验证通过后，一分钟内无需再次验证；Mac 睡眠或锁定后需要重新验证。Apple 密码和扩展使用各自的验证方式。",
              keys: ["passwords.fill.prove"], words: ["touch id", "authenticate", "autofill", "lock", "biometric", "fingerprint", "password", "secure"],
              parent: "passwords.fill"),
        .init(id: "passkeys", group: "passwords", icon: "person.badge.key",
              title: "提供通行密钥", detail: "在支持通行密钥的网站上使用触控 ID 登录",
              keys: ["passkeys"], words: ["webauthn", "touch id"]),
        .init(id: "passwords.apple", group: "apple", icon: "applelogo",
              title: "来自 Apple“密码”App 的密码", detail: "开启“填充登录信息”后显示账号和验证码",
              more: "此集成为非官方实现。Search 以 Apple 的 Chrome 扩展身份连接其辅助程序。无痕标签页中停用此功能。",
              keys: ["passwords.apple"], words: ["icloud keychain", "apple"]),
        .init(id: "passwords.apple.keep", group: "apple", icon: "timer",
              title: "退出 Search 后保持连接", detail: "重新打开或更新 Search 后无需新验证码，直至断开连接",
              more: "关闭 Search 后，专用的小型后台进程会维持 Apple 辅助程序运行，仅允许 Search 访问。断开连接或关闭 Apple 密码会结束此进程。重新启动 Mac 后需再次输入验证码。",
              keys: ["passwords.apple.keep"], words: ["apple passwords", "code", "pairing", "relaunch", "restart", "keep"],
              within: "passwords.apple"),
        .init(id: "contacts.fill", group: "forms", icon: "person.crop.rectangle",
              title: "自动填充联系信息", detail: "在姓名、邮箱、电话和地址输入框下方显示“通讯录”中的个人信息",
              more: "点按即可一并填充表单中其余空白栏位。仅读取你本人的名片，且 macOS 会先请求授权。",
              keys: ["contacts.fill"], words: ["autofill", "address", "email", "phone", "name", "contacts", "me card"]),
        .init(id: "cards.fill", group: "forms", icon: "creditcard",
              title: "存储在 Search 中的银行卡和地址", detail: "通过触控 ID 验证后，在结账页面的银行卡和地址输入框下方显示",
              more: "银行卡仅存储在此 Mac 的钥匙串中，不同步，也不保存安全码。每次填充需使用触控 ID 或 Mac 密码验证，同一网站的一次验证在一分钟内有效。仅填写页面或 Stripe 等已知支付服务内嵌页面的银行卡字段。无痕标签页中停用此功能。付款后，Search 会询问是否存储你输入的银行卡。",
              keys: ["cards.fill"], words: ["credit card", "debit card", "payment", "checkout", "autofill", "wallet", "visa", "mastercard", "address", "shipping", "billing"],
              within: "contacts.fill"),

        // Privacy
        .init(id: "shield", group: "blocking", icon: "shield.lefthalf.filled",
              title: "拦截广告和跟踪器", detail: "拦截专门跟踪用户的服务和 YouTube 广告",
              more: "在 YouTube 上，播放前会移除播放器数据中标记的广告。可在“已停用防护的网站”中为网站及其子域名关闭防护，也可使用网站卡片。还可在此添加自定义过滤规则。",
              keys: ["shield", "shield.custom"], words: ["adblock", "ad blocker", "ads", "youtube", "allowlist", "whitelist", "filters", "easylist", "ublock"]),
        .init(id: "sites.keep", group: "blocking", icon: "eye.slash",
              title: "阻止跟踪器跨网站跟踪你", detail: "与 Chrome 一样默认关闭。无痕标签页始终开启",
              more: "开启后（与 Safari 相同），主要通过跟踪器链接访问的网站（如从 Google 访问 YouTube、通过登录按钮访问 GitHub）在一周内若无点击或输入交互，可能会清除已保存的偏好设置，随后可能退出登录。关闭后，很少打开的网站会保持登录状态，且其他网站中的跟踪器可以跨站跟踪你（与 Chrome 相同）。",
              keys: ["sites.keep"], words: ["itp", "cookies", "tracking", "cross-site", "intelligent tracking prevention"]),
        .init(id: "privacy.clickIDs", group: "blocking", icon: "scissors",
              title: "移除链接中的点击跟踪参数", detail: "移除链接中的跟踪参数（gclid、fbclid）。无痕标签页始终开启",
              more: "这些是广告网络添加到链接中的 ID，用于识别点击来源。推广活动标签（utm_）将保留，与 Safari 一样。",
              keys: ["privacy.clickIDs"], words: ["gclid", "fbclid", "click id", "link tracking", "tracking parameters"]),
        .init(id: "privacy.gpc", group: "blocking", icon: "hand.raised",
              title: "告知网站不要出售或共享你的数据", detail: "发送信号，要求网站不要出售你的数据。无痕标签页始终开启",
              more: "发送 Sec-GPC: 1 标头，部分地区法律要求网站遵守此声明。",
              keys: ["privacy.gpc"], words: ["gpc", "do not sell", "do not track", "dnt", "global privacy control"]),
        .init(id: "privacy.httpsFirst", group: "blocking", icon: "lock",
              title: "优先尝试 HTTPS 并检测 Wi-Fi 登录", detail: "网站支持时载入安全版本的网页",
              more: "优先尝试 HTTPS 时，不支持 HTTPS 的网站仍按原网址载入。本地地址（localhost、.test、.local 和 IP 地址）按原样处理。启用 Wi-Fi 登录检测后，仅在网络变更或页面载入失败时检查，分别通过 HTTP 请求 captive.apple.com、通过 HTTPS 请求 8.8.8.8 各一次，随后显示登录提示栏。关闭后停止检测。",
              keys: ["privacy.httpsFirst", "network.captivePortal"], words: ["https", "https only", "https first", "secure", "upgrade", "http", "wifi", "wi-fi", "captive", "portal", "login", "sign in", "hotspot", "gateway"]),
        .init(id: "notifications.ask", group: "permissions", icon: "bell.badge",
              title: "允许网站请求发送通知", detail: "仅允许你授权的网站向 Mac 发送通知",
              keys: ["notifications.ask"], words: ["notifications", "alerts", "push"]),
        .init(id: "privacy.forget", group: "permissions", icon: "arrow.uturn.backward.circle",
              title: "摄像头、麦克风、位置和通知", detail: "查看各网站已允许或拒绝的权限",
              words: ["permissions", "camera", "microphone", "location", "reset"]),
        .init(id: "clear.history", group: "clear", icon: "clock.arrow.circlepath",
              title: "历史记录", detail: "你访问过的所有网址",
              more: "“导出…”会将每个页面的网址、标题及上次访问时间存储为与 Safari 导出格式兼容的历史记录文件（.json），每个个人资料对应一个文件。可通过“导入数据 › 文件…”恢复。“清除…”可选择时间范围。也可选取“文件 › 导出历史记录…”。",
              words: ["clear history", "export", "save", "backup", "json", "download", "archive"]),
        .init(id: "clear.cookies", group: "clear", icon: "person.crop.circle.badge.xmark",
              title: "Cookie 与登录状态", detail: "退出所有网站的登录状态", words: ["cookies", "sign out"]),
        .init(id: "clear.cache", group: "clear", icon: "internaldrive",
              title: "缓存", detail: "仅清除网页图片和文件的缓存副本", words: ["清理缓存", "清除缓存", "clear cache", "empty caches", "cache storage"]),

        // Keyboard & Mouse
        // Drawn with the shortcut list; also reachable from Find a setting.
        .init(id: "keys.singleNavigation", group: "shortcuts", icon: "keyboard",
              title: "单键导航", detail: "网页未占用相应按键时，可使用 J、K、D、V、空格键或 /",
              more: "文本框、表单和网页自带的快捷键优先使用相应按键。",
              keys: ["keys.singleNavigation"], words: ["single key", "keyboard shortcuts"], findOnly: true),
        .init(id: "links.peek", group: "mouse", icon: "eye",
              title: "预览链接", detail: "在当前阅读页面上方的面板中打开链接页面",
              more: "按 Esc 键关闭；点按另一按钮可将其保留为标签页。",
              keys: ["links.peek", "links.peekClick"], words: ["preview", "shift click", "peek"]),
        .init(id: "peek.split", group: "mouse", icon: "rectangle.split.2x1",
              title: "速览与分屏视图", detail: "速览跟随标签页、按住 ⌥ 点按分屏、分屏控件及拖动标签页分屏",
              kind: .wide, advanced: true),
        .init(id: "links.peek.stays", group: "mouse", icon: "eye.slash",
              title: "速览随所属标签页保留", detail: "切换标签页时隐藏速览并暂停其音视频，切回时重新显示",
              keys: ["links.peek.stays"], words: ["peek", "keep peek", "switch tabs"], advanced: true, within: "peek.split"),
        .init(id: "links.optionSplit", group: "mouse", icon: "rectangle.split.2x1",
              title: "按住 ⌥ 点按链接以在分屏视图中打开", detail: "在当前页面旁并排显示链接页面，等同于“在分屏视图中打开链接”",
              more: "关闭后，按住 ⌥ 点按与普通点按一样打开链接。在 Safari 中此操作会下载链接。",
              keys: ["links.optionSplit"], words: ["option click", "alt click", "split", "side by side", "link", "open beside"], advanced: true, within: "peek.split"),
        .init(id: "split.controls", group: "mouse", icon: "rectangle.split.2x1",
              title: "分屏视图中的页面悬浮控件", detail: "悬停时可将页面左移或右移、移出分屏或关闭",
              more: "操作与分隔线的右键菜单及“标签页”菜单相同，使用更方便。",
              keys: ["split.controls"], words: ["split", "side by side", "move page", "swap", "close page", "separate", "buttons", "controls"], advanced: true, within: "peek.split"),
        .init(id: "tabs.dropOnto", group: "mouse", icon: "rectangle.split.2x1",
              title: "将标签页拖到另一个标签页上以分屏", detail: "在边栏中将标签页拖到另一标签页中央并松开，即可分屏显示",
              more: "拖入的标签页会放在指针所在的一侧。关闭时，在边栏中拖动标签页只会调整顺序。",
              keys: ["tabs.dropOnto"], words: ["drag", "drop", "split", "side by side", "merge", "combine", "column", "sidebar"], advanced: true, within: "peek.split"),
        .init(id: "tabs.splitRow", group: "mouse", icon: "rectangle.split.2x1.fill",
              title: "在边栏中并排显示分屏页面", detail: "同一分屏视图共用一行，每个页面各占一半",
              keys: ["tabs.splitRow"], words: ["split", "side by side", "half", "50/50", "one line", "column", "sidebar"],
              parent: "tabs.dropOnto", advanced: true, within: "peek.split"),
        .init(id: "mouse.habits", group: "mouse", icon: "computermouse",
              title: "鼠标与键盘操作习惯", detail: "退格键返回、轻扫触感反馈、中键滚动、平滑滚轮和附加菜单项",
              kind: .wide, advanced: true),
        .init(id: "keys.backspaceBack", group: "mouse", icon: "delete.left",
              title: "按退格键返回", detail: "按 ⌫ 返回上一页，按 ⇧⌫ 前进，与早期浏览器一致",
              more: "仅在未编辑文本且未按住其他按键时生效。关闭后，与 Safari 一样使用 ⌘[ 返回。",
              keys: ["keys.backspaceBack"], words: ["backspace", "delete key", "back", "previous page", "go back", "history", "keyboard"], advanced: true, within: "mouse.habits"),
        .init(id: "keys.tabLinks", group: "mouse", icon: "arrow.right.to.line",
              title: "按 Tab 键高亮网页上的每个项目", detail: "与 Safari 一样，按 Tab 键可依次访问输入框、按钮和所有链接",
              more: "关闭时，可按 ⌥Tab 访问每个项目。开启时，⌥Tab 会跳过链接。按钮和其他控件还会遵循“系统设置 › 键盘 › 键盘导航”。",
              keys: ["keys.tabLinks"], words: ["tab", "tab key", "keyboard navigation", "focus", "links", "highlight", "accessibility", "full keyboard access", "safari", "keyboard"], advanced: true, within: "mouse.habits"),
        .init(id: "keys.escapeStops", group: "mouse", icon: "escape",
              title: "按 Esc 停止载入页面", detail: "与点按替代重新载入按钮的 ✕ 或按 ⌘. 效果相同",
              more: "Esc 会优先收起地址栏、查找栏、速览或面板。没有这些界面时才会停止载入。载入完成后由页面处理 Esc。",
              keys: ["keys.escapeStops"], words: ["escape", "esc", "stop", "stop loading", "cancel", "loading", "safari", "keyboard"], advanced: true, within: "mouse.habits"),
        .init(id: "media.keepKeys", group: "mouse", icon: "playpause",
              title: "暂停后继续由该标签页响应媒体键", detail: "播放键和 AirPods 继续控制暂停的标签页，超过 10 秒也有效",
              more: "关闭时，Search 在后台暂停播放十秒后会释放媒体键，供其他音乐 App 使用。如果在 Search 中听音乐时按播放键会打开 Apple Music，可开启此选项。",
              keys: ["media.keepKeys"], words: ["media keys", "play", "pause", "airpods", "now playing", "apple music", "youtube music", "spotify", "audio"], advanced: true, within: "mouse.habits"),
        .init(id: "swipe.taps", group: "mouse", icon: "hand.tap",
              title: "轻扫前进或返回时提供触控板触感反馈", detail: "轻扫达到切换阈值时振动一次，退回时轻微振动",
              more: "关闭后，仍可轻扫前进和返回，触控板不再振动。",
              keys: ["swipe.taps"], words: ["haptic", "haptics", "force touch", "tap", "click", "vibration", "feedback", "trackpad", "swipe", "gesture", "back", "forward"],
              advanced: true, within: "mouse.habits"),
        .init(id: "autoscroll", group: "mouse", icon: "arrow.up.and.down.circle",
              title: "使用鼠标中键滚动", detail: "按下滚轮后移动鼠标进行滚动，与 Windows 一样",
              keys: ["autoscroll"], words: ["middle button", "鼠标中键", "middle click", "autoscroll", "wheel"], advanced: true, within: "mouse.habits"),
        .init(id: "wheel.smooth", group: "mouse", icon: "computermouse",
              title: "使用鼠标滚轮时平滑滚动", detail: "滚轮每滚动一格，页面都会像 Chrome 一样平滑移动",
              more: "触控板和本身支持平滑滚动的鼠标会保持原有行为。按住 ⌘、⌃ 或 ⌥ 时，页面会直接接收滚轮输入，以便缩放。",
              keys: ["wheel.smooth"], words: ["smooth scrolling", "mouse wheel", "notch", "logitech", "jumpy", "choppy", "chrome"], advanced: true, within: "mouse.habits"),
        .init(id: "bookmarks.fromMenu", group: "mouse", icon: "contextualmenu.and.cursorarrow",
              title: "右键菜单", detail: "将标签页或网页加入书签，以及前往选中的网址（例如 example.com）",
              more: "右键点按标签页时，加入书签与“书签 › 添加此页面”（⇧⌘B）作用相同。已收藏的页面显示“编辑书签…”。选中文字包含网址时，“前往”会显示在搜索选项上方，可在新标签页打开网址。",
              keys: ["bookmarks.fromMenu", "menu.goToSelection"],
              words: ["add bookmark", "favorite", "context menu", "contextual menu", "right click", "save page", "tab menu",
                      "go to", "open address", "selected text", "selection", "url", "domain"],
              kind: .wide, advanced: true, within: "mouse.habits"),
        .init(id: "swipe.history", group: "mouse", icon: "hand.draw",
              title: "轻扫并按住以从历史记录中选择", detail: "向后轻扫后保持手指按住以选择页面",
              more: "向后或向前轻扫并保持手指不放，即可显示该方向的历史页面列表，上下移动即可选择。",
              keys: ["swipe.history"], words: ["gesture", "trackpad", "back"], kind: .note, findOnly: true),
        .init(id: "launcher.on", group: "anywhere", icon: "rectangle.and.text.magnifyingglass",
              title: "在任意 App 中打开地址栏", detail: "使用自定义快捷键在当前 App 上方呼出地址栏，类似聚焦搜索",
              more: "按 Return 键在 Search 最前窗口的新标签页中打开输入内容，或切换至已有标签页并将 Search 置前。按 Esc、点按外部或再按一次快捷键即可关闭并留在原处。当 Search 窗口位于最前时，该快捷键交由页面处理；此时请使用 ⌘L 聚焦地址栏。",
              keys: ["launcher.on", "launcher.key"],
              words: ["spotlight", "launcher", "global", "hotkey", "shortcut", "quick search", "raycast", "alfred", "anywhere"]),
        .init(id: "launcher.key", group: "anywhere", icon: "keyboard",
              title: "快捷键", detail: "在任意 App 中按下即可呼出地址栏",
              keys: ["launcher.key"], words: ["hotkey", "global shortcut", "shift command space"], parent: "launcher.on"),
        .init(id: "launcher.inSearch", group: "anywhere", icon: "macwindow.on.rectangle",
              title: "Search 位于前台时也可使用", detail: "在 Search 窗口上方也可用同一快捷键调出输入框",
              more: "在所有 App 中用同一快捷键调出地址栏。关闭后，Search 位于前台时由页面处理该快捷键，按 ⌘L 调出地址栏。",
              keys: ["launcher.inSearch"], words: ["hotkey", "global shortcut", "search focused", "in front", "everywhere", "launcher", "spotlight"], within: "launcher.on"),
        .init(id: "launcher.little", group: "anywhere", icon: "macwindow",
              title: "在小窗口中打开", detail: "按 Return 键在当前 App 上方的小窗口中打开页面，而非 Search 主窗口",
              more: "与来自其他 App 的链接相同（设置 › 浏览 › 链接），在屏幕右侧的小窗口中阅读网页，随后可关闭或选取“在 Search 中打开”。选中已经打开的页面仍会前往对应标签页。开启后，在 Search 中也可用该快捷键调出输入框。",
              keys: ["launcher.little"], words: ["little arc", "little window", "small window", "quick look", "option command n"], parent: "launcher.on", within: "launcher.on"),

        // About
        .init(id: "updates.version", group: "updates", icon: "arrow.down.app",
              title: "更新", detail: "每小时自动检查一次", words: ["version", "update"]),
        .init(id: "updates.auto", group: "updates", icon: "arrow.triangle.2.circlepath",
              title: Updater.manualBuild ? "汉化版更新" : "自动安装更新",
              detail: Updater.manualBuild ? "为保留汉化和界面定制，请从 GitHub Actions 下载并手动替换 Search.app。" : "关闭后，Search 会通知你并等待你选择“安装”",
              keys: [Updater.installKey], words: ["automatic updates", "自动更新", "自动安装更新", "手动更新", "检查更新", "下载新版"]),
        .init(id: "updates.notice", group: "updates", icon: "arrow.down.circle",
              title: "更新就绪时显示提示", detail: "在边栏底部或标签页旁显示更新提示",
              more: "有官方新版本时显示。点按 × 或右键选取“隐藏”可隐藏至下个版本。",
              keys: [UpdateNotice.key], words: ["update ready", "restart to update", "update notice", "new version"], kind: .note, findOnly: true),
        .init(id: "about.feedback", group: "updates", icon: "envelope",
              title: "发现问题？", detail: "打开已预填当前版本号的邮件草稿", words: ["bug", "feedback", "report"]),
        .init(id: "about.notes", group: "updates", icon: "sparkles",
              title: "新功能", detail: "各版本更新说明，按最新排序", words: ["release notes", "changelog"]),
        // An email field each, never sent without a press (OptIn.swift).
        // Only booleans are kept, never the address.
        .init(id: "news.updates", group: "news", icon: "envelope",
              title: "邮件资讯", detail: "极少发送邮件：仅推送实用新功能和重大更新，绝无其他内容",
              more: "你的电子邮件地址会连同 app-settings 标识及当前 Mac 下载版本信息发送至 searchbrowser.app，并通过我们的邮件服务 Resend 发送。每封邮件均附有退订链接。此 Mac 仅记录你已订阅，不会保存你的邮箱地址。",
              keys: [OptIn.joinedKey],
              words: ["newsletter", "email", "mailing list", "subscribe", "news", "updates by email"], kind: .wide),
        .init(id: "news.iphone", group: "news", icon: "iphone",
              title: "Search iPhone 测试版", detail: "申请 iPhone 测试版，邀请将发送至你的邮箱",
              more: "你的电子邮件地址会连同 app-settings 标识发送至 searchbrowser.app，用于发放测试资格及偶尔发送测试版动态。每封邮件均附有退订链接。此 Mac 仅记录你已申请，不会保存你的邮箱地址。",
              keys: [OptIn.betaKey],
              words: ["iphone", "ios", "beta", "testflight", "mobile", "phone", "email"], kind: .wide),
        .init(id: "devtools", group: "developer", icon: "hammer",
              title: "开发者工具", detail: "面向网页开发者的可选工具，有精简版和类似 Chrome 的完整版",
              more: "“显示 › 网页检查器”仍可使用。将“显示 › 开发者”设为完整版开发者工具时，由它接管 ⌥⌘I、⌥⌘J 和 ⌥⌘C。软件包仅按需下载，每次使用前验证 Office Commun 签名，首次打开工具时才载入。脚本在独立环境中运行，仅作用于你打开工具的标签页。移除时会删除该软件包的所有文件。",
              keys: ["devtools.primary"],
              words: ["devtools", "developer tools", "lighthouse", "audit", "accessibility", "seo", "performance", "recorder",
                      "device toolbar", "responsive", "emulation", "sensors", "geolocation", "mobile",
                      "chrome devtools", "elements", "styles", "console", "network", "sources", "debugger", "breakpoints",
                      "application", "storage", "cookies", "memory", "heap snapshot", "coverage", "css overview", "issues"], advanced: true),
        .init(id: "developer.local", group: "developer", icon: "chevron.left.forwardslash.chevron.right",
              title: "为本地网站启用开发者模式", detail: "本机页面（localhost、.test）会显示完整网址和工具栏",
              more: "工具栏悬浮在页面一角，提供完整网址、网页检查器、忽略缓存并重新载入，以及重新载入时停用网站缓存等功能。可通过网站卡片或 ⇧⌥⌘I 为任意网站切换开发者模式，选择会自动保存。关闭时，仅为手动启用的网站显示工具栏。",
              keys: [DevMode.localKey, DevMode.sitesKey],
              words: ["developer mode", "dev mode", "localhost", "local", "127.0.0.1", "dev server", "full url", "full address",
                      "cache", "disable cache", "hard reload", "inspector", "devtools", "web developer"], advanced: true),
        .init(id: "bench", group: "developer", icon: "terminal",
              title: "允许脚本控制 Search", detail: "允许此 Mac 上的程序控制其专用标签页，用于测试",
              more: "脚本打开的标签页会带有烧瓶图标并排显示在你的标签页旁。详见 ./bench。",
              keys: ["bench"], words: ["automation", "script", "developer", "socket"], advanced: true),
        .init(id: "agents", group: "developer", icon: "cursorarrow.rays",
              title: "允许编程智能体使用 Search", detail: "Claude Code 或 Codex 可请求在独立标签页中浏览，全程可见可控",
              more: "每次连接时窗口都会先询问你的许可，除非你勾选了“始终允许”——该选项仅适用于由 Anthropic 签名的 Claude Code 自带 `claude`；最多保留 30 天或上次使用后 7 天，绝不访问你的标签页，且在你按下“停止”后会重新询问；你可在此处忘记授权。页面上不会绘制任何遮罩：智能体操作的标签页会显示小圆点，栏底（或标签栏）以及“文件 › 停止智能体 (⌃⌥⌘.)”会提供“停止”按钮直至其结束。它仅在自己的标签页中工作；只有勾选“允许其查看我已打开的标签页”时才能读取你的标签页，且绝不对其操作。它永远无法查看密码、卡号、一次性验证码、无痕标签页、Cookie 或设置，也无法下载或选择文件。它仅通过此 Mac 上的本地文件连接，不走网络：claude mcp add search -- /path/to/Search/search-mcp。",
              keys: ["agents"],
              words: ["agent", "ai", "claude", "claude code", "codex", "mcp", "automation", "computer use", "developer"]),

        // Moved to a menu, or always on: only the find field says so.
        .init(id: "autocorrect", group: "pages", icon: "textformat.abc.dottedunderline",
              title: "键入时自动纠正拼写", detail: "现已移至“编辑 › 拼写和语法”，与 Safari 一样",
              keys: ["autocorrect"], words: ["autocorrect", "spelling", "spell"], findOnly: true),
        .init(id: "inlinePredictions", group: "pages", icon: "text.cursor",
              title: "显示行内预测", detail: "输入时以灰色显示剩余文字，位于“编辑 › 拼写和语法”",
              keys: ["inlinePredictions"], words: ["inline", "predictions", "predictive text", "suggestions", "completion", "autocomplete", "autocorrect", "spelling"], findOnly: true),
        .init(id: "note.split", group: "window", icon: "rectangle.split.2x1",
              title: "分屏视图", detail: "始终可用：按住 ⌥ 点按标签页、将标签页拖到页面上，或按 ⌥⌘N",
              keys: ["splitView"], words: ["split", "side by side"], kind: .note, findOnly: true),
        .init(id: "note.groups", group: "newtabs", icon: "folder",
              title: "标签页组", detail: "始终可用：右键点按标签页 › 移至分组 › 新建分组",
              keys: ["tabs.groups"], words: ["groups", "folders"], kind: .note, findOnly: true),
        .init(id: "note.panel", group: "links", icon: "sidebar.right",
              title: "在侧边面板中打开网站", detail: "始终可用：显示 › 侧边面板，或右键点按标签页",
              keys: ["panel.sites"], words: ["side panel", "claude", "chatgpt"], kind: .note, findOnly: true),
        .init(id: "note.translate", group: "pages", icon: "translate",
              title: "在此 Mac 上翻译网页", detail: "始终可用：右键点按页面 › 翻译页面",
              keys: ["translate.pages"], words: ["translate", "language"], kind: .note, findOnly: true),
        .init(id: "extensions.sites", group: "extensions", icon: "globe",
              title: "扩展的运行范围", detail: "可为每个扩展设置“运行范围”：所有网站、指定网站或点按时运行",
              more: "限制运行网站可减少其余页面的内存占用。右键点按扩展按钮即可在当前网站运行。",
              keys: ["extensions.sites"],
              words: ["插件", "扩展程序", "site access", "sites", "permissions", "host", "on click", "activetab", "memory", "extension"],
              kind: .note, findOnly: true),
        .init(id: "extensions.safariApps", group: "extensions", icon: "safari",
              title: "来自 Safari 扩展 App", detail: "默认关闭，可在“设置 › 扩展”底部开启",
              more: "列出“应用程序”中各 App 随附的 Safari 扩展，供你作为未打包的扩展添加。仅运行 JavaScript，原生消息传递和内容拦截器无法使用。",
              keys: [SafariApps.key],
              words: ["safari", "safari extension", "app extension", "appex", "mac app"],
              kind: .note, findOnly: true),
        .init(id: "note.awake", group: "memory", icon: "sun.max",
              title: "保持选定网站活跃", detail: "始终可用：在网站卡片中开启“保持此网站活跃”",
              keys: ["tabs.keepAwake"], words: ["awake", "sleep"], kind: .note, findOnly: true),
        .init(id: "note.sitesearch", group: "search", icon: "arrow.right.to.line.compact",
              title: "从地址栏搜索特定网站", detail: "始终可用：输入 red 后按 Tab 键即可搜索 Reddit",
              keys: ["search.sites"], words: ["site from the address", "tab to search", "site search"], kind: .note, findOnly: true),
        .init(id: "note.spaceGradient", group: "spaces", icon: "paintpalette",
              title: "空间的颜色或渐变", detail: "启用空间后始终可用：空间菜单 › 颜色…，可选纯色或渐变",
              keys: ["spaces.gradient"], words: ["gradient", "theme", "colour", "color", "tint", "grain", "arc"], kind: .note, findOnly: true),
        .init(id: "note.sharedpins", group: "pins", icon: "pin",
              title: "在所有空间中显示固定标签页", detail: "启用空间后始终可用：右键点按固定标签页 › 在所有空间中保留",
              keys: ["pins.shared"], words: ["every space", "favorites", "shared pins"], kind: .note, findOnly: true),
        .init(id: "note.pinback", group: "pins", icon: "arrow.uturn.backward",
              title: "再按一次固定标签页数字键以返回", detail: "始终可用：再次按下固定标签页对应的 ⌘ 数字键即可返回上一页面",
              keys: ["pins.numberBack"], words: ["number again", "cmd 1", "toggle"], kind: .note, findOnly: true),
        .init(id: "note.switcher", group: "mouse", icon: "rectangle.stack",
              title: "标签页切换器快捷键", detail: "始终可用：呼出 ⌃Tab 时可按 ⌃W、⌃R、⌃M 和 ⌃O",
              keys: ["switcher.keys"], words: ["ctrl tab", "switcher"], kind: .note, findOnly: true),
        .init(id: "note.links", group: "links", icon: "link",
              title: "显示链接目标地址", detail: "始终可用：在页面底部显示链接地址",
              keys: ["links.show"], words: ["where links go", "status bar", "hover"], kind: .note, findOnly: true),
        .init(id: "note.flick", group: "video", icon: "hand.raised.fingers.spread",
              title: "轻扫将悬浮视频移至角落", detail: "始终可用：双指向目标角落轻扫即可将其移至该角",
              keys: ["float.flicks"], words: ["flick", "corner"], kind: .note, findOnly: true),
    ] as [SettingsItem]).filter(offered)

    /// Rows for a feature this Mac's WebKit doesn't have aren't listed at
    /// all, on the page or in the find field (see Privacy.swift).
    private static func offered(_ item: SettingsItem) -> Bool {
        switch item.id {
        case "privacy.clickIDs": return ClickIDs.possible
        case "privacy.gpc": return PrivacySignal.possible
        case "tabs.tidy": return TidyTitles.available
        default: return true
        }
    }

    static func item(_ id: String) -> SettingsItem? { items.first { $0.id == id } }

    // MARK: - finding

    /// The rows whose words match what was typed, in the order of the
    /// sections. Every word typed has to be found somewhere in the row; a
    /// single ASCII letter only matches word starts to limit first-key results.
    /// Chinese characters and shortcut symbols can occur anywhere in a title.
    static func find(_ typed: String) -> [SettingsItem] {
        let words = typed.lowercased().split(whereSeparator: \.isWhitespace).map(String.init)
        guard !words.isEmpty else { return [] }
        let bytes = words.map { Array($0.utf8) }
        return sought
            .filter { row in
                zip(words, bytes).allSatisfy { word, bytes in
                    if bytes.count == 1, let first = word.first, first.isLetter {
                        return row.starts.contains(first)
                    }
                    return Self.holds(row.hay, bytes)
                }
            }
            .map(\.item)
    }

    /// Whether the row's words hold the typed ones, byte for byte: both are
    /// lowercased the same way, and String's own search, Unicode-aware,
    /// cost a millisecond a key over the index.
    private static func holds(_ hay: [UInt8], _ word: [UInt8]) -> Bool {
        hay.withUnsafeBytes { hay in
            word.withUnsafeBytes { word in
                memmem(hay.baseAddress, hay.count, word.baseAddress, word.count) != nil
            }
        }
    }

    /// Each row's words, lowercased, and the letters its words start with,
    /// worked out once and in the order of the sections, rather than again
    /// for every row at every key typed (idea 1333).
    private static let sought: [(item: SettingsItem, hay: [UInt8], starts: Set<Character>)] = {
        let order = SettingsPanel.Page.allCases
        let groupIndex = Dictionary(groups.enumerated().map { ($1.id, $0) }, uniquingKeysWith: { first, _ in first })
        let pageOf = Dictionary(groups.map { ($0.id, $0.page) }, uniquingKeysWith: { first, _ in first })
        return items
            .map { item -> (item: SettingsItem, hay: String, starts: Set<Character>, rank: (Int, Int)) in
                let page = pageOf[item.group] ?? .general
                // A row under Advanced is found by that word too.
                let hay = ([item.title, item.detail, item.more ?? "", group(item.group)?.title ?? "", page.title,
                            item.advanced ? "高级 advanced" : ""]
                    + item.words + item.keys).joined(separator: " ").lowercased()
                let starts = Set(hay.split { !$0.isLetter && !$0.isNumber }.compactMap(\.first))
                return (item, hay, starts, (order.firstIndex(of: page) ?? 0, groupIndex[item.group] ?? 0))
            }
            // Stable: rows of one group keep the order they are written in.
            .enumerated()
            .sorted { ($0.element.rank.0, $0.element.rank.1, $0.offset) < ($1.element.rank.0, $1.element.rank.1, $1.offset) }
            .map { ($0.element.item, Array($0.element.hay.utf8), $0.element.starts) }
    }()

    /// Whether a dependent row means anything as things are set now. Its
    /// section hides it otherwise; the find field shows it dimmed.
    @MainActor static func applies(_ item: SettingsItem, _ prefs: Preferences) -> Bool {
        // A row of several lines counts while one of them does; a row with
        // a switch of its own and a line under it counts by its own switch.
        if item.within == nil, item.keys.isEmpty, case let lines = lines(of: item.id), !lines.isEmpty {
            return lines.contains { applies($0, prefs) }
        }
        switch item.id {
        // Shown while on whatever the look, so it can always be turned off.
        case "pages.dusk": return prefs.look != .light || prefs.darkensPages
        case "inspector.dark": return prefs.look != .dark
        case "sidebar.roomy", "sidebar.player", "sidebar.doorsUp", "sidebar.foldButton", "sidebar.narrowIcons": return prefs.sidebar && !prefs.sideIcons
        case "sidebar.roomy.squares": return prefs.sidebar && !prefs.sideIcons && prefs.roomyTabs
        case "tabs.sleep.selfSaving": return prefs.sleepsTabs
        case "sidebar.hides", "sidebar.slides", "layout.cards", "pins.list": return prefs.sidebar
        case "extensions.atAddress": return prefs.sidebar && !prefs.iconColumn && prefs.addressLine && !prefs.toolbar
        case "layout.cardsFullScreen": return prefs.sidebar && prefs.cards
        case "sidebar.floating": return prefs.sidebar && !prefs.cards
        case "window.squareFolded": return prefs.sidebar
        case "sidebar.icons.crossMiddle": return prefs.sidebar && (prefs.sideIcons || prefs.narrowsToIcons)
        case "address.width": return prefs.addressLine && !prefs.sidebar
        case "address.place": return prefs.addressLine && prefs.sidebar
        case "address.floatingOnCommand", "address.floatingOnClick": return prefs.addressLine
        case "tabs.livePages": return prefs.mirrorsTabs
        case "tabs.clickKeepsName": return prefs.addressLine && !prefs.iconColumn && !prefs.tabClickRenames
        // A click that edits nothing, or edits the name, has no card to leave out.
        case "tabs.clickRenames": return !prefs.iconColumn
        case "tabs.liquid": return LiquidTab.available && !(prefs.sidebar && prefs.sideIcons)
        case "tabs.liquid.pins": return LiquidTab.available && prefs.liquidTabs && !(prefs.sidebar && prefs.sideIcons)
        case "window.glass.style": return prefs.glass && GlassStyle.liquidAvailable
        // With spaces on they are in the space's Colour…, beside its colour.
        case "window.glass.clear", "window.glass.grain": return prefs.glass && !prefs.usesSpaces
        case "pins.folders", "pins.slash": return prefs.sidebar && prefs.listsPins
        case "pins.folderPeek": return prefs.sidebar || prefs.usesTabGroups
        case "tabs.preview": return prefs.sidebar
        case "sidebar.foldIcons", "sidebar.foldStays": return prefs.sidebar && !prefs.sideHides
        case "bookmarks.side": return prefs.sidebar && prefs.bookmarksBar
        // Icons only: on the bar above the page or in the column alike.
        case "bookmarks.iconsOnly": return prefs.bookmarksBar
        case "bookmarks.newTabOnly": return prefs.bookmarksBar && !prefs.sideBookmarks
        case "passwords.fill.prove": return prefs.fillsPasswords
        case "passwords.apple.keep": return prefs.applePasswords
        case "toolbar.left", "tabs.compact": return !prefs.sidebar
        case "address.paneToolbars": return prefs.toolbar && prefs.splitView
        case "profiles.oneWindow": return Profiles.shared.several
        case "spaces.links", "links.ask", "spaces.buttons", "spaces.spread", "spaces.wrap", "spaces.heading", "pins.sameTab": return prefs.usesSpaces
        case "spaces.dots", "spaces.plus": return prefs.showsSpaceButtons
        case "spaces.spreadPages": return prefs.usesSpaces && prefs.spreadDoor
        case "tabs.frontBeside", "tabs.newAfterCurrent": return prefs.newTabPlace == .next
        case "newtab.recent", "newtab.arc": return prefs.floatingNewTab
        case "mail.default": return prefs.webmail != .none
        case "links.peek.stays": return prefs.peeksLinks || prefs.pinsPeek
        case "tabs.dropOnto": return prefs.sidebar
        case "tabs.splitRow": return prefs.sidebar && prefs.splitsOnDrop
        case "launcher.key", "launcher.inSearch": return prefs.launcher
        case "pages.capture.copyOnly": return prefs.capturesPages
        case "icloud.erase": return ICloudSync.shared.on
        default: return true
        }
    }

    /// What a dimmed dependent row says instead of its own line, as things
    /// are set now: Transparency and Grain are dimmed for two reasons, and
    /// with Glass off the space's Colour… has no Glass section to send you to.
    @MainActor static func needs(_ item: SettingsItem, _ prefs: Preferences) -> String {
        // Not a `case … where`: its condition would hold for the last name only.
        if ["window.glass.clear", "window.glass.grain"].contains(item.id), !prefs.glass {
            return "仅在“外观 › 窗口”中开启玻璃效果后可用"
        }
        return needs(item)
    }

    /// What a dimmed dependent row says instead of its own line.
    static func needs(_ item: SettingsItem) -> String {
        switch item.id {
        case "pages.dusk": return "仅在 Search 未设为浅色外观时可用"
        case "inspector.dark": return "仅在 Search 未设为深色外观时可用"
        case "toolbar.left", "tabs.compact", "address.width", "window.top": return "仅在标签页位于顶部时可用"
        case "bookmarks.extras": return "仅在显示书签栏时可用"
        case "tabs.click": return "仅在边栏显示标题或标签栏位于顶部时可用"
        case "sidebar.roomy", "sidebar.doorsUp", "sidebar.foldButton", "sidebar.narrowIcons": return "仅在边栏显示标题时可用"
        case "sidebar.roomy.squares": return "仅在开启“宽松标签页”且边栏显示标题时可用"
        case "extensions.atAddress": return "仅在地址栏位于边栏中时可用"
        case "address.floatingOnCommand", "address.floatingOnClick": return "仅在开启“始终显示地址栏”时可用"
        case "tabs.livePages": return "仅在开启“在所有窗口中同步标签页”时可用"
        case "address.paneToolbars": return "仅在启用分屏视图且地址栏位于页面上方时可用"
        case "tabs.liquid": return LiquidTab.available ? "仅在边栏显示标题或标签页位于顶部时可用" : "Liquid Glass 需要 macOS 26"
        case "window.glass.style": return GlassStyle.liquidAvailable ? "仅在开启 Glass 时可用" : "Liquid Glass 需要 macOS 26"
        case "window.glass.clear", "window.glass.grain": return "启用空间后，可在空间菜单 › 颜色… 中设置"
        case "sidebar.foldIcons", "sidebar.foldStays": return "仅在边栏固定于一侧且未设为贴边隐藏时可用"
        case "layout.cardsFullScreen": return "仅在标签栏位于侧边且页面以卡片显示时可用"
        case "sidebar.floating": return "仅在标签栏位于侧边且使用无边距模式时可用"
        case "icloud.erase": return "仅在开启 iCloud 同步时可用"
        case "tabs.clickKeepsName": return "需始终显示地址栏，在边栏中显示标题或使用顶部标签栏，并关闭“双击以重命名”"
        case "tabs.clickRenames": return "仅在边栏显示标题或标签栏位于顶部时可用"
        case "profiles.oneWindow": return "仅在拥有多个个人资料时可用"
        case "spaces.links", "links.ask", "spaces.buttons", "spaces.spread", "spaces.wrap", "spaces.heading", "pins.sameTab": return "仅在启用空间时可用"
        case "spaces.dots", "spaces.plus": return "仅在开启“每个空间单独显示按钮”时可用"
        case "spaces.spreadPages": return "仅在开启“并排显示所有空间”时可用"
        case "sidebar.player": return "仅在边栏显示标题时可用"
        case "tabs.frontBeside", "tabs.newAfterCurrent": return "仅在“新标签页位置”设为“当前标签页之后”时可用"
        case "newtab.recent", "newtab.arc": return "仅在开启“在悬浮栏中新建标签页”时可用"
        case "mail.default": return "仅在为邮件链接选择了网页邮箱时可用"
        case "links.peek.stays": return "仅在链接或固定标签页以速览打开时可用"
        case "tabs.splitRow": return "仅在开启“将标签页拖到另一个标签页上以分屏”时可用"
        case "launcher.key", "launcher.inSearch": return "仅在开启“在任意 App 中打开地址栏”时可用"
        case "bookmarks.side": return "仅在显示书签栏且标签栏位于侧边时可用"
        case "pins.folderPeek": return "仅在标签栏位于侧边或已启用标签页组时可用"
        case "pins.slash": return "仅在开启“固定行”时可用"
        default: return "仅在标签页位于侧边时可用"
        }
    }
}

// MARK: - merged controls

/// Tabs: across the top, a column down either side, or that column as
/// icons only. Reads and writes `sidebar` and `sidebar.position`, as the
/// two switches did, and `sidebar.icons`. Icons only keeps the side the
/// column was on.
enum TabsLayout: String, CaseIterable, Identifiable {
    case top, left, right, icons
    var id: String { rawValue }
    var title: String {
        switch self {
        case .top: return "顶部"
        case .left: return "左侧"
        case .right: return "右侧"
        case .icons: return "仅图标"
        }
    }
}

/// Sleep tabs: Never, or how soon. `tabs.sleep` and `tabs.sleep.pace`.
enum SleepChoice: String, CaseIterable, Identifiable {
    case never, later, normal, sooner
    var id: String { rawValue }
    var title: String { self == .never ? "永不" : pace!.title }
    var pace: SleepPace? { SleepPace(rawValue: rawValue) }
    var detail: String {
        guard let pace else { return "无论搁置多久，每个标签页都会保留其页面状态。" }
        return pace.detail.replacingOccurrences(of: ".", with: "") + ", a tab rests and wakes when you go back to it."
    }
}

/// Float the video on its own: `float.leave` and `float.away`.
enum FloatOwn: String, CaseIterable, Identifiable {
    case never, tabs, tabsOrApps
    var id: String { rawValue }
    var title: String {
        switch self {
        case .never: return "永不"
        case .tabs: return "切换标签页时"
        case .tabsOrApps: return "切换标签页或 App 时"
        }
    }
}

/// Auto-play, as Safari's three. `media.sound` and `media.click`.
enum AutoplayChoice: String, CaseIterable, Identifiable {
    case all, muted, never
    var id: String { rawValue }
    var title: String {
        switch self {
        case .all: return "允许所有自动播放"
        case .muted: return "停止播放有声媒体"
        case .never: return "从不自动播放"
        }
    }
}

/// Peek at a link: Off, or the click that does it. `links.peek` and
/// `links.peekClick`.
enum PeekChoice: String, CaseIterable, Identifiable {
    case off, shift, optionShift, optionCommand
    var id: String { rawValue }
    var title: String { self == .off ? "关闭" : click!.title }
    var click: PeekClick? { PeekClick(rawValue: rawValue) }
}

extension Preferences {
    var tabsLayout: TabsLayout {
        get { !sidebar ? .top : sideIcons ? .icons : (sidePosition == .right ? .right : .left) }
        set {
            switch newValue {
            case .top:
                sidebar = false
            case .icons:
                sideIcons = true
                sidebar = true
            case .left, .right:
                sidePosition = newValue == .right ? .right : .left
                sideIcons = false
                sidebar = true
            }
        }
    }

    var sleepChoice: SleepChoice {
        get { sleepsTabs ? (SleepChoice(rawValue: sleepPace.rawValue) ?? .normal) : .never }
        set {
            if let pace = newValue.pace { sleepPace = pace; sleepsTabs = true } else { sleepsTabs = false }
        }
    }

    /// Away alone (never seen from the switches, but possible) reads as the
    /// nearest choice that includes it.
    var floatOwn: FloatOwn {
        get { floatsAway ? .tabsOrApps : (floatsOnLeave ? .tabs : .never) }
        set {
            floatsOnLeave = newValue != .never
            floatsAway = newValue == .tabsOrApps
        }
    }

    var pinsKeepSite: Bool {
        get { pinsGoHome || pinsPeek }
        set { pinsGoHome = newValue; pinsPeek = newValue }
    }

    /// Both on (never from Settings, but possible) reads as Never.
    var autoplay: AutoplayChoice {
        get { waitsForPlay ? .never : (playsSound ? .all : .muted) }
        set {
            waitsForPlay = newValue == .never
            playsSound = newValue == .all
        }
    }

    var peekChoice: PeekChoice {
        get { peeksLinks ? (PeekChoice(rawValue: peekClick.rawValue) ?? .shift) : .off }
        set {
            if let click = newValue.click { peekClick = click; peeksLinks = true } else { peeksLinks = false }
        }
    }

    /// Set Up Like Arc: what it turns on, and what was there before, so
    /// Undo can put it back.
    struct ArcSetup {
        /// The three keys the tabs' layout is made of, so Undo puts back
        /// the side and icons a top layout kept underneath.
        var side: (shown: Bool, icons: Bool, position: SidebarPosition)
        var spaces: Bool
        var rows: Bool
        var keep: (home: Bool, peek: Bool)
        var floating: Bool
        /// Arc's habits, added after 1.0.7: tabs that close themselves,
        /// the video that floats out, swipe back closing a link's tab, and
        /// peek. Kept key by key, so Undo puts back the exact choice.
        var life: TabLife
        var float: (leave: Bool, away: Bool)
        var swipeCloses: Bool
        var peek: (on: Bool, click: PeekClick)
    }

    var arcSnapshot: ArcSetup {
        ArcSetup(side: (sidebar, sideIcons, sidePosition), spaces: usesSpaces, rows: listsPins, keep: (pinsGoHome, pinsPeek), floating: floatingNewTab,
                 life: tabLife, float: (floatsOnLeave, floatsAway), swipeCloses: swipeBackCloses, peek: (peeksLinks, peekClick))
    }

    /// Any duration, float or click someone chose counts: Set Up only
    /// turns on what is off, with Arc's own (12 hours, on leaving a tab,
    /// Shift-click), and leaves a choice already made alone.
    var looksLikeArc: Bool {
        tabsLayout == .left && usesSpaces && listsPins && pinsGoHome && pinsPeek && floatingNewTab
            && tabLife != .never && floatOwn != .never && swipeBackCloses && peeksLinks
    }

    /// Turns Arc's way on and says what changed.
    @discardableResult
    func setUpLikeArc() -> [String] {
        var changed: [String] = []
        if tabsLayout != .left { tabsLayout = .left; changed.append("左侧标签栏") }
        if !usesSpaces { usesSpaces = true; changed.append("空间") }
        if !listsPins { listsPins = true; changed.append("固定行") }
        if !(pinsGoHome && pinsPeek) { pinsKeepSite = true; changed.append("固定标签页保留原网站") }
        if !floatingNewTab { floatingNewTab = true; changed.append("悬浮栏新建标签页") }
        if tabLife == .never { tabLife = .halfDay; changed.append("12 小时后关闭标签页") }
        if floatOwn == .never { floatOwn = .tabs; changed.append("自动悬浮视频") }
        if !swipeBackCloses { swipeBackCloses = true; changed.append("轻扫返回以关闭由链接打开的标签页") }
        if !peeksLinks { peekChoice = .shift; changed.append("按住 Shift 点按链接以速览") }
        return changed
    }

    /// Only what differs is written back, so a key Set Up never touched
    /// stays as unwritten as it was.
    func restore(_ before: ArcSetup) {
        if sidePosition != before.side.position { sidePosition = before.side.position }
        if sideIcons != before.side.icons { sideIcons = before.side.icons }
        if sidebar != before.side.shown { sidebar = before.side.shown }
        if usesSpaces != before.spaces { usesSpaces = before.spaces }
        if listsPins != before.rows { listsPins = before.rows }
        if pinsGoHome != before.keep.home { pinsGoHome = before.keep.home }
        if pinsPeek != before.keep.peek { pinsPeek = before.keep.peek }
        if floatingNewTab != before.floating { floatingNewTab = before.floating }
        if tabLife != before.life { tabLife = before.life }
        if floatsOnLeave != before.float.leave { floatsOnLeave = before.float.leave }
        if floatsAway != before.float.away { floatsAway = before.float.away }
        if swipeBackCloses != before.swipeCloses { swipeBackCloses = before.swipeCloses }
        if peekClick != before.peek.click { peekClick = before.peek.click }
        if peeksLinks != before.peek.on { peeksLinks = before.peek.on }
    }

}

/// Set Up Like Arc, wherever it is offered (Settings, the welcome, after
/// Arc's spaces are brought over): what was there before it, for one Undo
/// shared by all three.
@MainActor
final class LikeArc: ObservableObject {
    static let shared = LikeArc()
    @Published private(set) var before: Preferences.ArcSetup?

    /// Sets it up, keeps what was there, and says what changed.
    @discardableResult
    func setUp(_ prefs: Preferences) -> [String] {
        let was = prefs.arcSnapshot
        let changed = prefs.setUpLikeArc()
        if !changed.isEmpty { before = was }
        return changed
    }

    func undo(_ prefs: Preferences) {
        guard let before else { return }
        prefs.restore(before)
        self.before = nil
    }

    /// Undo is there while it is still set up like Arc: changed by hand
    /// since, there is nothing to undo.
    func undoable(_ prefs: Preferences) -> Bool { before != nil && prefs.looksLikeArc }

    static func said(_ changed: [String]) -> String {
        changed.isEmpty ? "已设为 Arc 风格" : "已开启：" + changed.joined(separator: "、")
    }
}

// MARK: - for the bench

extension SettingsIndex {
    /// The merged controls as Settings shows them, and the switches whose
    /// defaults changed: what Tests/settings_layout.py reads back.
    @MainActor static func values(_ prefs: Preferences) -> [String: Any] {
        [
            "glyph": prefs.glyph.rawValue,
            "tabs.layout": prefs.tabsLayout.rawValue,
            "tabs.sleep": prefs.sleepChoice.rawValue,
            "float.own": prefs.floatOwn.rawValue,
            "pins.keep": prefs.pinsKeepSite,
            "pins.sameTab": prefs.pinsSameTab,
            "pins.home": prefs.pinsGoHome,
            "pins.peek": prefs.pinsPeek,
            "pins.linksNewTab": prefs.pinLinksOpenTabs,
            "keys.singleNavigation": prefs.singleKeyNavigation,
            "keys.backspaceBack": prefs.backspaceGoesBack,
            "keys.tabLinks": prefs.tabHighlightsLinks,
            "keys.escapeStops": prefs.escapeStopsLoading,
            "media.keepKeys": prefs.keepsMediaKeys,
            "motion.snappySpaces": prefs.snappySpaces,
            "swipe.taps": prefs.swipeTaps,
            "sites.scripts": prefs.userScripts,
            "tabs.newEveryTime": prefs.newTabEveryTime,
            "tabs.newAfterCurrent": prefs.newTabAfterCurrent,
            "links.peek": prefs.peekChoice.rawValue,
            "media.click": prefs.autoplay.rawValue,
            "pages.120": prefs.fastPages.rawValue,
            "swipe.history": prefs.holdsHistory,
            "tabs.address": prefs.showsAddress,
            "tabs.pullRequestStatus": prefs.showsPullRequestStatus,
            "links.show": prefs.showsLinks,
            "float.flicks": prefs.floatFlicks,
            "arc": prefs.looksLikeArc,
            "profiles.oneWindow": prefs.profilesInOneWindow,
            "tabs.privateWindow": prefs.privateTabsInSeparateWindow,
            "tabs.newPrivate": prefs.newTabsArePrivate,
            "tabs.mirror": prefs.mirrorsTabs,
            "tabs.livePages": prefs.movesLivePages,
            "sidebar.slides": prefs.slidesColumn,
            "always": [
                "splitView": prefs.splitView, "tabs.groups": prefs.usesTabGroups,
                "panel.sites": prefs.sitesInPanel, "translate": PageTranslator.enabled,
                "tabs.keepAwake": prefs.keepsSitesAwake, "search.sites": prefs.searchesSites,
                "pins.shared": prefs.sharesPins, "pins.numberBack": prefs.pinNumberGoesBack,
                "switcher.keys": prefs.switcherKeys,
            ],
        ]
    }

    /// A merged control moved as Settings moves it. False for an id or a
    /// value it doesn't know.
    @MainActor static func apply(_ id: String, _ value: Any, to prefs: Preferences) -> Bool {
        switch id {
        case "tabs.layout":
            guard let layout = (value as? String).flatMap(TabsLayout.init) else { return false }
            prefs.tabsLayout = layout
        case "tabs.pullRequestStatus":
            guard let on = value as? Bool else { return false }
            prefs.showsPullRequestStatus = on
        case "tabs.sleep":
            guard let choice = (value as? String).flatMap(SleepChoice.init) else { return false }
            prefs.sleepChoice = choice
        case "float.own":
            guard let choice = (value as? String).flatMap(FloatOwn.init) else { return false }
            prefs.floatOwn = choice
        case "pins.keep":
            guard let on = value as? Bool else { return false }
            prefs.pinsKeepSite = on
        case "tabs.privateWindow":
            guard let on = value as? Bool else { return false }
            prefs.privateTabsInSeparateWindow = on
        case "tabs.newPrivate":
            guard let on = value as? Bool else { return false }
            prefs.newTabsArePrivate = on
        case "tabs.mirror":
            guard let on = value as? Bool else { return false }
            prefs.mirrorsTabs = on
        case "tabs.livePages":
            guard let on = value as? Bool else { return false }
            prefs.movesLivePages = on
        case "pins.sameTab":
            guard let on = value as? Bool else { return false }
            prefs.pinsSameTab = on
        case "pins.folders":
            guard let on = value as? Bool else { return false }
            prefs.pinFolders = on
        case "pins.linksNewTab":
            guard let on = value as? Bool else { return false }
            prefs.pinLinksOpenTabs = on
        case "keys.singleNavigation":
            guard let on = value as? Bool else { return false }
            prefs.singleKeyNavigation = on
        case "keys.backspaceBack":
            guard let on = value as? Bool else { return false }
            prefs.backspaceGoesBack = on
        case "keys.tabLinks":
            guard let on = value as? Bool else { return false }
            prefs.tabHighlightsLinks = on
        case "keys.escapeStops":
            guard let on = value as? Bool else { return false }
            prefs.escapeStopsLoading = on
        case "media.keepKeys":
            guard let on = value as? Bool else { return false }
            prefs.keepsMediaKeys = on
        case "motion.snappySpaces":
            guard let on = value as? Bool else { return false }
            prefs.snappySpaces = on
        case "swipe.taps":
            guard let on = value as? Bool else { return false }
            prefs.swipeTaps = on
        case "sites.scripts":
            guard let on = value as? Bool else { return false }
            prefs.userScripts = on
        case "tabs.newEveryTime":
            guard let on = value as? Bool else { return false }
            prefs.newTabEveryTime = on
        case "tabs.newAfterCurrent":
            guard let on = value as? Bool else { return false }
            prefs.newTabAfterCurrent = on
        case "sidebar.slides":
            guard let on = value as? Bool else { return false }
            prefs.slidesColumn = on
        case "downloads.icons":
            guard let on = value as? Bool else { return false }
            prefs.downloadIcons = on
        case "sidebar.floating":
            guard let on = value as? Bool else { return false }
            prefs.floatingColumn = on
        case "window.lightsFullScreen":
            guard let on = value as? Bool else { return false }
            prefs.lightsInFullScreen = on
        case "window.menuBarOver":
            guard let on = value as? Bool else { return false }
            prefs.menuBarOverPage = on
        case "profiles.oneWindow":
            guard let on = value as? Bool else { return false }
            prefs.profilesInOneWindow = on
        case "links.peek":
            guard let choice = (value as? String).flatMap(PeekChoice.init) else { return false }
            prefs.peekChoice = choice
        case "media.click":
            guard let choice = (value as? String).flatMap(AutoplayChoice.init) else { return false }
            prefs.autoplay = choice
        case "arc.setup":
            LikeArc.shared.setUp(prefs)
        case "arc.undo":
            LikeArc.shared.undo(prefs)
        default:
            return false
        }
        return true
    }

    static func describe(_ item: SettingsItem) -> [String: Any] {
        ["id": item.id, "page": item.page.rawValue, "group": item.group,
         "groupTitle": group(item.group)?.title ?? "", "title": item.title, "detail": item.detail,
         "keys": item.keys, "findOnly": item.findOnly, "note": item.kind == .note,
         "parent": item.parent ?? "", "advanced": item.advanced, "within": item.within ?? ""]
    }
}
