import SwiftUI

// What's new, once, after an update.
//
// The first time a newer version opens, a small calm card says how many
// new features and changes and how many fixes it brought, with one button
// to Settings › What's New and a Close (27 Nov 2026: a list of switches
// to decide on was stressful, a reply on X). Every new setting keeps its
// default, so nobody has to decide anything. Closed, it doesn't come back
// for that version. Not after a fresh install: the welcome is for that.
// Every version's notes are in Settings › About › What's New…
//
// Settings › What's New, at the top of its sections, lists the settings
// the last update added or changed, each its live row, and a short line
// for each notable change with no setting; a dot on it until it's opened.
//
// A release edits `releases` (its counts from CHANGELOG, its SettingsIndex
// ids and lines; WhatsNewTests checks them) and `notes` (what it brought).
// `toggles` is the older record of every switch that came off by default,
// version by version; the card no longer shows it.

enum WhatsNew {
    /// A switch the card offers: the same setting as in Settings.
    struct Toggle {
        let title: String
        let detail: String
        /// The version it came in.
        let since: String
        let get: @MainActor (Preferences) -> Bool
        let set: @MainActor (Preferences, Bool) -> Void
        /// Whether it can do anything now: a switch that needs another one
        /// on stays off the card until it is.
        var shown: @MainActor (Preferences) -> Bool = { _ in true }
        /// First on every card while it is off, whatever its version.
        var lead = false
        /// Its row in Settings (SettingsIndex), for What's New's Worth a look.
        var settingsID: String? = nil
    }

    /// A version that has a card.
    struct Release {
        let version: String
        /// Its CHANGELOG section's lines under Added and Changed, and under
        /// Fixed: the card's one sentence (WhatsNewTests holds them to the
        /// CHANGELOG). Nil until the version has its section.
        var changes: Int? = nil
        var fixes: Int? = nil
        /// Settings › What's New: the SettingsIndex rows it added or
        /// changed, each drawn as its live row, in this order.
        var settings: [String] = []
        /// And a short line for each notable change with no setting.
        var lines: [String] = []
        /// What the card and Settings › What's New open with: four to six
        /// things the person will notice, each a symbol, a short title and
        /// one plain sentence (WhatsNewTests holds the count and the symbols).
        var highlights: [Highlight] = []
    }

    /// One thing a release changed, in the user's words.
    struct Highlight: Equatable {
        let symbol: String
        let title: String
        let text: String
    }

    /// Every switch worth meeting, the leading ones first, then oldest
    /// last. The card shows the leading ones still off, this version's, and
    /// the older ones still off. Only switches that are off unless turned
    /// on: the ones on for everyone who never touched them since 25 Nov 2026
    /// (HTTPS first, video keys, smooth wheel, the loading line, unread
    /// counts, swipe back closes, Home tiles, site styles, commands, Capture,
    /// pin folders) left the card then, so turning one off isn't asked about
    /// again.
    static let toggles: [Toggle] = [
        // Leading, in this order (see the top of this file).
        Toggle(title: "通过 iCloud 同步", detail: "在 iPhone 和其他 Mac 间同步你的标签页、固定标签页与空间，全程端到端加密。",
               since: "1.0.16", get: { _ in ICloudSync.shared.on },
               set: { _, on in on ? ICloudSync.shared.turnOnOrWait() : ICloudSync.shared.turnOff() },
               lead: true, settingsID: "icloud"),
        Toggle(title: "接力到 iPhone", detail: "当前页面会显示在 iPhone 和 iPad 的 App 切换器中。",
               since: "1.0.16", get: { $0.handoff }, set: { $0.handoff = $1 }, lead: true, settingsID: "handoff"),
    ] + (AI.shipped ? [
        Toggle(title: "页面 AI", detail: "总结页面内容或直接提问。可在“设置 › AI”中选择运行方式。",
               since: "1.0.5", get: { $0.ai }, set: { $0.ai = $1 }),
    ] : []) + [
        Toggle(title: "⌘T 也在当前标签页之后打开", detail: "将新标签页位置设为“当前标签页之后”时，⌘T 会在当前标签页后紧挨着打开新标签页。",
               since: "1.0.27", get: { $0.newTabAfterCurrent }, set: { $0.newTabAfterCurrent = $1 },
               shown: { $0.newTabPlace == .next }, settingsID: "tabs.newAfterCurrent"),

        Toggle(title: "全屏时在标签页旁显示窗口按钮", detail: "无需把指针移到屏幕顶部，即可关闭页面或退出全屏。",
               since: "1.0.25", get: { $0.lightsInFullScreen }, set: { $0.lightsInFullScreen = $1 }, settingsID: "window.lightsFullScreen"),

        Toggle(title: "将隐藏的边栏显示为悬浮卡片", detail: "在无边距模式下，边栏以圆角卡片形式浮在页面上方。",
               since: "1.0.25", get: { $0.floatingColumn }, set: { $0.floatingColumn = $1 },
               shown: { $0.sidebar && !$0.cards }, settingsID: "sidebar.floating"),

        Toggle(title: "偏离固定页面时在固定行显示斜杠", detail: "与 Arc 一样，依次显示图标、斜线和当前页面。",
               since: "1.0.25", get: { $0.pinSlash }, set: { $0.pinSlash = $1 },
               shown: { $0.sidebar && $0.listsPins }, settingsID: "pins.slash"),

        Toggle(title: "悬停时预览所有标签页", detail: "边栏里的所有标签页都能像固定标签页一样显示预览卡片。",
               since: "1.0.25", get: { $0.tabPreviews }, set: { $0.tabPreviews = $1 },
               shown: { $0.sidebar }, settingsID: "tabs.preview"),

        Toggle(title: "清除时保留当前标签页", detail: "首次点击会保留当前页面及已选的标签页。",
               since: "1.0.25", get: { $0.clearKeepsFront }, set: { $0.clearKeepsFront = $1 }, settingsID: "tabs.clearKeepsFront"),

        Toggle(title: "⌘T 始终新建标签页", detail: "与 Safari 一样，即使已有空白新标签页也会打开。",
               since: "1.0.25", get: { $0.newTabEveryTime }, set: { $0.newTabEveryTime = $1 }),

        Toggle(title: "按 Esc 停止载入页面", detail: "与 Safari 一样，按 Escape 关闭其他浮层后即可使用。",
               since: "1.0.25", get: { $0.escapeStopsLoading }, set: { $0.escapeStopsLoading = $1 }),

        Toggle(title: "按 Tab 键高亮网页上的每个项目", detail: "与 Safari 一样，Tab 键可在输入框、按钮和所有链接间移动焦点。",
               since: "1.0.25", get: { $0.tabHighlightsLinks }, set: { $0.tabHighlightsLinks = $1 }),

        Toggle(title: "存储在 Search 中的银行卡和地址", detail: "通过触控 ID 验证后，在结账表单下方显示。安全码永不保存。",
               since: "1.0.25", get: { $0.fillsCards }, set: { prefs, on in if !on || CardKeeper.usable { prefs.fillsCards = on } },
               settingsID: "cards.fill"),

        Toggle(title: "暂停后继续由该标签页响应媒体键", detail: "即使 Search 在后台，播放键和 AirPods 也能继续控制刚暂停的标签页。",
               since: "1.0.25", get: { $0.keepsMediaKeys }, set: { $0.keepsMediaKeys = $1 }, settingsID: "media.keepKeys"),

        Toggle(title: "允许自动保存的页面休眠", detail: "即使输入过内容，Google 文档、表格和幻灯片也能像其他标签页一样休眠。",
               since: "1.0.25", get: { $0.sleepsSelfSaving }, set: { $0.sleepsSelfSaving = $1 }),

        Toggle(title: "在图标中央显示关闭按钮", detail: "仅显示图标时，指针移到当前标签页上就会显示醒目的 ×。",
               since: "1.0.25", get: { $0.iconCrossInMiddle }, set: { $0.iconCrossInMiddle = $1 },
               shown: { $0.sidebar && $0.sideIcons }, settingsID: "sidebar.icons.crossMiddle"),

        Toggle(title: "在任意 App 中唤出地址栏，包括 Search", detail: "Search 在前台时也可用同一快捷键唤出浮动地址栏。",
               since: "1.0.25", get: { $0.launcherInSearch }, set: { $0.launcherInSearch = $1 },
               shown: { $0.launcher && $0.launcherKey != nil }, settingsID: "launcher.inSearch"),

        Toggle(title: "页面上方的地址栏", detail: "标签页位于侧边时，地址栏像 Chrome 一样独占页面顶部一行。",
               since: "1.0.23", get: { $0.addressPlace == .page }, set: { $0.addressPlace = $1 ? .page : .side },
               shown: { $0.addressLine && $0.sidebar }),

        Toggle(title: "预览折叠文件夹", detail: "将指针停在折叠的固定标签页文件夹上，可查看页面列表，点按即可打开。",
               since: "1.0.23", get: { $0.pinFolderPeek }, set: { $0.pinFolderPeek = $1 },
               shown: { $0.sidebar && $0.listsPins && $0.pinFolders }),

        Toggle(title: "点按固定行的 × 删除固定标签页", detail: "点按 × 即可移除固定标签页并关闭页面，按 ⇧⌘T 可恢复页面。",
               since: "1.0.23", get: { $0.pinCrossDeletes }, set: { $0.pinCrossDeletes = $1 },
               shown: { $0.sidebar && $0.listsPins }),

        Toggle(title: "页面顶部的加载进度线", detail: "一条细线显示页面加载进度。",
               since: "1.0.23", get: { $0.showsLoadingLine }, set: { $0.showsLoadingLine = $1 }),

        Toggle(title: "新标签页的网站快捷方式", detail: "地址栏下方显示常用网站，可直接添加、编辑和移动。",
               since: "1.0.22", get: { $0.homeTiles }, set: { $0.homeTiles = $1 }),

        Toggle(title: "在下载列表中查看截屏", detail: "截屏会显示在下载列表顶部，可直接拖到网页上。",
               since: "1.0.22", get: { $0.screenshotsInDownloads }, set: { $0.screenshotsInDownloads = $1 }),

        Toggle(title: "仅拷贝截屏", detail: "“截屏…”将图片拷贝到剪贴板，不会在下载文件夹中保存 PNG 文件。",
               since: "1.0.22", get: { $0.copiesCapturesOnly }, set: { $0.copiesCapturesOnly = $1 }),

        Toggle(title: "使用“隐藏元素”移动和调整大小", detail: "拖动选框可移动元素，拖动右边缘或下边缘可调整大小，设置将为该网站保留。",
               since: "1.0.22", get: { $0.hidingShapes }, set: { $0.hidingShapes = $1 }),

        Toggle(title: "分屏视图中的页面悬浮控件", detail: "指针所在的页面上会显示胶囊按钮，可左右移动页面、移出分屏或关闭。",
               since: "1.0.22", get: { $0.splitControls }, set: { $0.splitControls = $1 }),

        Toggle(title: "显示下载动画", detail: "新下载的项目会滑入下载按钮，完成后显示对勾。",
               since: "1.0.22", get: { $0.animatesDownloads }, set: { $0.animatesDownloads = $1 }),

        Toggle(title: "双击以重命名", detail: "点按当前标签页即可重命名，与菜单中的“重命名”操作相同，不会编辑地址。",
               since: "1.0.22", get: { $0.tabClickRenames }, set: { $0.tabClickRenames = $1 },
               shown: { !$0.iconColumn }),

        Toggle(title: "按退格键返回", detail: "未在输入框中打字时，按 ⌫ 后退，按 ⇧⌫ 前进。",
               since: "1.0.21", get: { $0.backspaceGoesBack }, set: { $0.backspaceGoesBack = $1 }),

        Toggle(title: "按回车键采用首条建议", detail: "与 Arc 命令栏一样，输入时按 Return 可打开首项建议，按 ↑ 可取消选中。",
               since: "1.0.21", get: { $0.returnTakesTop }, set: { $0.returnTakesTop = $1 }),

        Toggle(title: "在新标签页中打开固定标签页里的链接", detail: "点按固定标签页中的链接会在新标签页中打开，原页面保持不变。",
               since: "1.0.20", get: { $0.pinLinksOpenTabs }, set: { $0.pinLinksOpenTabs = $1 }),

        Toggle(title: "关闭最后一个标签页时保留窗口", detail: "与 Arc 一样，在最后一个空白标签页按 ⌘W 会保留它，⇧⌘W 仍可关闭窗口。",
               since: "1.0.20", get: { $0.keepWindowAfterLast }, set: { $0.keepWindowAfterLast = $1 }),

        Toggle(title: "点按当前标签页时保留名称", detail: "始终显示地址栏时，可在栏内编辑地址或按 ⌘L。",
               since: "1.0.20", get: { $0.tabClickKeepsName }, set: { $0.tabClickKeepsName = $1 },
               shown: { $0.addressLine && !$0.iconColumn && !$0.tabClickRenames }),

        Toggle(title: "自动淡出滚动条", detail: "滚动时页面上会显示细滚动条，停止后淡出，使用鼠标时也一样。",
               since: "1.0.20", get: { $0.scrollbarsFade }, set: { $0.scrollbarsFade = $1 }),

        Toggle(title: "仅在新标签页显示书签栏", detail: "与 Chrome 和 Edge 一样，书签栏仅在新标签页顶部显示，打开网页后隐藏。",
               since: "1.0.20", get: { $0.bookmarksNewTabOnly }, set: { $0.bookmarksNewTabOnly = $1 },
               shown: { $0.bookmarksBar && !$0.sideBookmarks }),

        Toggle(title: "在边栏中显示书签栏", detail: "在每个空间的边栏顶部显示书签栏，文件夹可就地展开。",
               since: "1.0.19", get: { $0.bookmarksInSidebar }, set: { $0.bookmarksInSidebar = $1 }),
        Toggle(title: "在窗口中央显示悬浮地址栏", detail: "与 Arc 一样，按 ⌘T 或 ⌘L 时，地址栏会显示在窗口中央略靠上的位置。",
               since: "1.0.19", get: { $0.fieldOnWindow }, set: { $0.fieldOnWindow = $1 }),
        Toggle(title: "填充密码前使用触控 ID", detail: "在网页上填充已存储的密码前，使用触控 ID 或 Mac 密码验证身份。",
               since: "1.0.19", get: { $0.asksBeforeFilling }, set: { $0.asksBeforeFilling = $1 }),
        Toggle(title: "书签栏仅显示图标", detail: "每个书签仅显示网站图标，悬停时显示名称。文件夹保留名称。",
               since: "1.0.19", get: { $0.bookmarksIconsOnly }, set: { $0.bookmarksIconsOnly = $1 },
               shown: { $0.bookmarksBar }),

        Toggle(title: "边栏按钮", detail: "位于窗口按钮旁，与 ⌘S 一样可隐藏边栏。",
               since: "1.0.18", get: { $0.foldButton }, set: { $0.foldButton = $1 }),
        Toggle(title: "⌘T 查找已打开的标签页", detail: "在 ⌘T 搜索栏中输入时，优先显示匹配的已打开标签页或固定标签页。",
               since: "1.0.17", get: { $0.arcTabPopup }, set: { $0.arcTabPopup = $1 },
               shown: { $0.floatingNewTab }),
        Toggle(title: "每个空间单独显示按钮", detail: "所有空间都位于书签旁，一键即可切换。",
               since: "1.0.17", get: { $0.spaceButtons }, set: { $0.spaceButtons = $1 },
               shown: { $0.usesSpaces }),

        Toggle(title: "始终显示地址栏", detail: "始终显示完整网址，方便随时编辑。",
               since: "1.0.16", get: { $0.addressLine }, set: { $0.addressLine = $1 }),
        Toggle(title: "毛玻璃窗口", detail: "边栏和窗口边缘呈现覆盖于桌面之上的磨砂玻璃效果。",
               since: "1.0.16", get: { $0.glass }, set: { $0.glass = $1 }),
        Toggle(title: "顶部按钮", detail: "将边栏底部按钮移至返回、前进和重新载入按钮旁。",
               since: "1.0.16", get: { $0.doorsUp }, set: { $0.doorsUp = $1 }),
        Toggle(title: "询问链接在哪个空间中打开", detail: "适用于来自其他 App 的链接。",
               since: "1.0.16", get: { $0.asksSpaceForLinks }, set: { $0.asksSpaceForLinks = $1 }),
        Toggle(title: "调暗休眠标签页", detail: "休眠的标签页会变淡显示，直到你再次切换回来。",
               since: "1.0.16", get: { $0.dimsSleepingTabs }, set: { $0.dimsSleepingTabs = $1 }),
        Toggle(title: "高对比度标签页文字", detail: "标签页标题以纯黑或纯白显示。",
               since: "1.0.16", get: { $0.highContrastText }, set: { $0.highContrastText = $1 }),

        Toggle(title: "使用 ⌘1–⌘9 切换空间", detail: "与 Arc 相同：标签页快捷键移至 ⌃1–⌃9。",
               since: "1.0.15", get: { $0.spacesOnCommand }, set: { $0.spacesOnCommand = $1 },
               shown: { $0.usesSpaces }),
        Toggle(title: "在所有窗口中同步标签页", detail: "所有窗口均显示相同的已打开标签页，与 Arc 边栏一致。",
               since: "1.0.15", get: { $0.mirrorsTabs }, set: { $0.mirrorsTabs = $1 }),
        Toggle(title: "按住 ⌥ 点按链接以在分屏视图中打开", detail: "显示在正在浏览的页面旁。",
               since: "1.0.15", get: { $0.optionClickSplits }, set: { $0.optionClickSplits = $1 }),
        Toggle(title: "边栏滑入与滑出动画", detail: "为 ⌘S 和自动隐藏边栏带来顺滑的缓动滑出动画。",
               since: "1.0.15", get: { $0.slidesColumn }, set: { $0.slidesColumn = $1 }),

        Toggle(title: "全屏时保持卡片样式", detail: "窗口占满屏幕时，页面仍保留留白与圆角。",
               since: "1.0.14", get: { $0.cardsInFullScreen }, set: { $0.cardsInFullScreen = $1 },
               shown: { $0.sidebar && $0.cards }),
        Toggle(title: "按住 ⌘ 点按固定标签页以在新标签页中打开", detail: "与 Arc 一致，或将偏离原站点的页面移入普通标签页。",
               since: "1.0.14", get: { $0.pinCommandOpensTab }, set: { $0.pinCommandOpensTab = $1 }),

        Toggle(title: "将链接发送到空间", detail: "所选网站的链接将在对应空间中打开并使用其登录状态，与 Arc 一致。",
               since: "1.0.11", get: { $0.sendsLinksToSpaces }, set: { $0.sendsLinksToSpaces = $1 },
               shown: { $0.usesSpaces }),

        Toggle(title: "单窗口切换个人资料", detail: "其他个人资料的空间可在同一窗口中打开并保留各自登录状态，与 Arc 一致。",
               since: "1.0.9", get: { $0.profilesInOneWindow }, set: { $0.profilesInOneWindow = $1 }),

        Toggle(title: "关闭后返回上一标签页", detail: "关闭当前标签页后，自动回到上一个浏览的标签页，效果如同按下 ⌃Tab。",
               since: "1.0.8", get: { $0.closeGoesBack }, set: { $0.closeGoesBack = $1 }),

        Toggle(title: "你的 Apple 密码", detail: "在登录框下方直接填充 Apple“密码” App 中的账号，并自动获取 Mac 验证码。",
               since: "1.0.7", get: { $0.applePasswords }, set: { $0.applePasswords = $1 }),
        Toggle(title: "退出前询问", detail: "按 ⌘Q 时先询问，以免误关所有窗口。",
               since: "1.0.7", get: { $0.confirmsQuit }, set: { $0.confirmsQuit = $1 }),
        Toggle(title: "按住 ⌘ 时显示标签页编号", detail: "直观查看 ⌘1–⌘9 分别对应的标签页。",
               since: "1.0.7", get: { $0.showsTabShortcuts }, set: { $0.showsTabShortcuts = $1 }),
        Toggle(title: "纯图标边栏", detail: "在侧边仅以图标显示标签页，指针悬停时不展开。",
               since: "1.0.7", get: { $0.sideIcons }, set: { $0.sideIcons = $1 }),
        Toggle(title: "连按两次 Esc 退出全屏", detail: "按一次 Esc 交给页面处理，再按一次退出全屏。",
               since: "1.0.7", get: { $0.escapeTwice }, set: { $0.escapeTwice = $1 }),

        Toggle(title: "搜索引擎建议", detail: "输入时实时显示搜索建议。输入内容将发送至搜索引擎，无痕标签页除外。",
               since: "1.0.6", get: { $0.engineSuggests }, set: { $0.engineSuggests = $1 }),
        Toggle(title: "自动调暗浅色页面", detail: "当 Search 处于深色外观时，自动将不支持深色模式的页面调暗。",
               since: "1.0.6", get: { $0.darkensPages }, set: { $0.darkensPages = $1 }),
        Toggle(title: "宽松标签页", detail: "边栏行高增加，标题和固定标签页方块也更大。",
               since: "1.0.6", get: { $0.roomyTabs }, set: { $0.roomyTabs = $1 }),
        Toggle(title: "在悬浮栏中新建标签页", detail: "按 ⌘T 在当前页面上方浮出地址栏，与 Arc 一致。",
               since: "1.0.6", get: { $0.floatingNewTab }, set: { $0.floatingNewTab = $1 }),

        Toggle(title: "固定行", detail: "在方形图标下方以带标题的固定行展示固定标签页，与 Arc 一致。右键点按标签页即可固定为行。",
               since: "1.0.5", get: { $0.listsPins }, set: { $0.listsPins = $1 }),
        Toggle(title: "启动时打开全新窗口", detail: "仅保留固定标签页、标签页组和已命名标签页，不恢复上次的其他标签页。",
               since: "1.0.5", get: { $0.startsFresh }, set: { $0.startsFresh = $1 }),

        Toggle(title: "右侧边栏", detail: "标签页沿窗口右侧排列。",
               since: "1.0.4", get: { $0.sidebar && $0.sidePosition == .right },
               set: { prefs, on in
                   if on { prefs.sidebar = true }
                   prefs.sidePosition = on ? .right : .left
               }),
        Toggle(title: "点按后才播放视频", detail: "阻止视频自动播放，即使是静音视频。",
               since: "1.0.4", get: { $0.waitsForPlay }, set: { $0.waitsForPlay = $1 }),
        Toggle(title: "始终显示下载按钮", detail: "下载按钮位于其他按钮旁，一键即可查看。",
               since: "1.0.4", get: { $0.alwaysShowsDownloads }, set: { $0.alwaysShowsDownloads = $1 }),

        Toggle(title: "空间", detail: "多组独立标签页，各自拥有独立登录状态。按 ⌃1–⌃9 切换。",
               since: "1.0.1", get: { $0.usesSpaces }, set: { $0.usesSpaces = $1 }),
        Toggle(title: "自动隐藏边栏", detail: "页面占满整个窗口，指针移至边缘时显示标签页。",
               since: "1.0.1", get: { $0.sidebar && $0.sideHides },
               set: { prefs, on in
                   if on { prefs.sidebar = true }
                   prefs.sideHides = on
               }),
        Toggle(title: "书签栏", detail: "在页面上方以单行显示书签。",
               since: "1.0.2", get: { $0.bookmarksBar }, set: { $0.bookmarksBar = $1 }),
        Toggle(title: "切换 App 时自动悬浮视频", detail: "离开标签页时，正在播放的视频会在小窗口中继续播放。",
               since: "1.0.2", get: { $0.floatsAway }, set: { prefs, on in if on { prefs.floatOwn = .tabsOrApps } else { prefs.floatsAway = false } }),
        Toggle(title: "120 Hz 网页刷新率", detail: "在支持的屏幕上启用更顺滑的滚动与动画，耗电量会略有增加。",
               since: "1.0.2", get: { $0.fastPages != .never }, set: { $0.fastPages = $1 ? .onPower : .never }),
        Toggle(title: "使用鼠标中键滚动", detail: "按下鼠标滚轮并移动鼠标即可滚动页面，与 Windows 一致。",
               since: "1.0.3", get: { $0.autoScroll }, set: { $0.autoScroll = $1 }),
    ]

    /// Newest first. A release fills in its counts, settings and lines.
    static let releases: [Release] = [
        Release(version: "1.0.28", changes: 5, fixes: 3,
                settings: ["tabs.closeGroupedTabs"],
                lines: [
                    "Search 现可再次在 macOS 14 Sonoma 上启动。",
                    "在 ⌘T 的输入框中按 ⌘Return 即可按原样打开输入的内容。",
                    "选择“显示 › 清除网站数据并重新载入…”并确认，即可清除当前网站的数据。",
                    "可隐藏最后一个空间按钮旁的 +。",
                ],
                highlights: [
                    Highlight(symbol: "checkmark.shield", title: "恢复对 macOS 14 的支持",
                              text: "修复了 1.0.25 至 1.0.27 在 macOS 14 Sonoma 上启动时退出的问题。"),
                    Highlight(symbol: "arrow.clockwise", title: "清除网站数据并重新载入",
                              text: "在“显示”菜单中选择此项，确认后即可清除网站的 Cookie、存储数据和缓存。"),
                    Highlight(symbol: "return", title: "按原样打开输入内容",
                              text: "在 ⌘T 的输入框中按 ⌘Return，可在新标签页中按原样打开地址或搜索词。"),
                    Highlight(symbol: "square.stack", title: "按一次 ⌘W 关闭整个组",
                              text: "在“设置 › 标签页”中开启后，按一次 ⌘W 即可关闭整组标签页。此选项默认关闭。"),
                ]),
        Release(version: "1.0.27", changes: 34, fixes: 47,
                settings: ["address.siteOnly", "address.paneToolbars", "address.floatingOnCommand", "address.floatingOnClick",
                           "tabs.newAfterCurrent", "tabs.livePages", "spaces.heading", "spaces.wrap", "motion.snappySpaces",
                           "keys.singleNavigation", "tabs.pullRequestStatus", "markdown.local"],
                lines: [
                    "分屏视图也支持上下排列，与 Arc 一样可任意组合最多四个页面。",
                    "选择“显示 › 显示工具栏”可将地址栏放到页面上方。",
                    "点按最后一个空间按钮旁的 + 可新建空间，创建后也可以更改登录身份。",
                    "自动播放提供与 Safari 相同的三种选项，开启“拦截广告和跟踪器”后还会阻止后台弹窗。",
                    "可从“文件 › 导出历史记录…”导出历史记录，也可按时间范围清除。",
                ],
                highlights: [
                    Highlight(symbol: "rectangle.split.2x2", title: "与 Arc 一样的分屏视图",
                              text: "将标签页拖到页面上边缘或下边缘即可上下排列，最多可任意组合四个页面。"),
                    Highlight(symbol: "menubar.rectangle", title: "页面上方的地址栏",
                              text: "选择“显示 › 显示工具栏”即可开启，还可仅显示网站名称，或为每个分屏页面显示工具栏。"),
                    Highlight(symbol: "play.rectangle", title: "与 Safari 一样的自动播放设置",
                              text: "可在“设置 › 通用”中选择“全部允许”“停止播放有声媒体”或“永不自动播放”。"),
                    Highlight(symbol: "hand.raised", title: "阻止后台弹窗",
                              text: "开启“拦截广告和跟踪器”后，首次点按不再在新标签页打开广告。"),
                    Highlight(symbol: "puzzlepiece.extension", title: "扩展运行更稳定",
                              text: "LastPass 和 Proton Pass 会保持登录，“所有网站”也不会再导致脚本重复运行。"),
                ]),
        Release(version: "1.0.26", changes: 8, fixes: 16,
                settings: ["spaces.dots", "tabs.sleep.dimWaitingPins"],
                lines: [
                    "每个个人资料都有独立的下载列表和保存文件夹。",
                    "按住 ⌥⇧ 点按后台标签页，无需切换即可让它休眠。",
                    "沿着空间按钮所在行拖动按钮即可调整顺序。",
                    "询问是否打开 App 时，可允许会议网站始终打开其 App。",
                    "圆环会显示还需滑动多远才能新建空间。",
                ],
                highlights: [
                    Highlight(symbol: "checkmark.shield", title: "修复 macOS 15 上的意外退出",
                              text: "在 macOS 15 上打开、切换或关闭标签页时，Search 不会再意外退出。"),
                    Highlight(symbol: "arrow.down.circle", title: "按个人资料管理下载",
                              text: "每个个人资料都有独立的下载列表和保存文件夹。"),
                    Highlight(symbol: "circle.grid.2x1", title: "用圆点显示空间",
                              text: "其他空间在边栏底部显示为小圆点，拖动空间按钮即可排序。"),
                    Highlight(symbol: "moon.zzz", title: "无需切换即可让标签页休眠",
                              text: "按住 ⌥⇧ 点按后台标签页即可让它休眠。"),
                    Highlight(symbol: "puzzlepiece.extension", title: "扩展运行更稳定",
                              text: "切换包含大量固定标签页的空间时不再卡住，使用“隐藏邮件地址”时 iCloud.com 也能保持登录。"),
                ]),
        Release(version: "1.0.25", changes: 44, fixes: 85,
                settings: ["window.menuBarOver", "window.lightsFullScreen", "sidebar.floating", "tabs.preview",
                           "keys.tabLinks", "swipe.taps", "keys.escapeStops", "tabs.newEveryTime", "tabs.newPrivate",
                           "newtab.high", "tabs.clearKeepsFront", "tabs.keysLeaveOutPins", "pins.slash", "pins.colours",
                           "pins.sameTab", "spaces.spreadPages", "sidebar.icons.crossMiddle", "tabs.liquid.pins",
                           "tabs.sleep.selfSaving", "downloads.icons", "media.keepKeys", "launcher.inSearch",
                           "cards.fill", "passwords.apple.keep", "sites.scripts"],
                lines: [
                    "将文字拖到标签栏即可在新标签页中使用默认搜索引擎搜索。",
                    "按住 ⌘ 点按历史记录中的页面可在后台打开，按住 ⇧⌘ 点按可在前台打开。",
                    "可在书签页面直接编辑书签名称和地址。",
                    "“标签页”菜单新增关闭上方或下方标签页的选项，“窗口”菜单新增“窗口置顶”。",
                    "按 ⌘D 时也会保留标签页的前进和后退历史记录。",
                ],
                highlights: [
                    Highlight(symbol: "arrow.up.left.and.arrow.down.right", title: "全屏缩放动画",
                              text: "进入和退出全屏时，窗口会放大和缩小，取代交叉淡化效果。"),
                    Highlight(symbol: "sidebar.left", title: "更窄的边栏",
                              text: "边栏可缩窄至 120 点，仍能显示标题。"),
                    Highlight(symbol: "mic", title: "标签页上的通话控制",
                              text: "通话中的标签页会显示摄像头和麦克风图标，点按即可暂停使用。"),
                    Highlight(symbol: "doc.richtext", title: "将完整页面导出为 PDF",
                              text: "银行对账单等在框内滚动的页面也能完整导出。"),
                    Highlight(symbol: "puzzlepiece.extension", title: "扩展更省内存",
                              text: "1Password 的辅助程序不再重复加载，“部分网站”模式也不会再占用数 GB 内存。"),
                ]),
        Release(version: "1.0.24", changes: 35, fixes: 70,
                settings: ["tabs.privateWindow", "spaces.spread", "tabs.closeWindowWithPage", "tabs.keysLeaveOutPins",
                           "tabs.dropOnto", "extensions.atAddress", "sidebar.foldStays", "window.squareFolded",
                           "bookmarks.fromMenu", "general.exportBookmarks", "sidebar.narrowIcons"],
                lines: [
                    "可从网页右键菜单前往选中的地址，也可通过“共享…”分享标签页。",
                    "通过“历史记录 › 清除…”可清除最近一小时、今天或全部历史记录。",
                    "小窗口会显示所在空间的名称，也可将页面发送到其他空间。",
                    "⌃Tab 切换器的卡片上新增 × 按钮，通话中的标签页上会显示红色标记。",
                    "“高级”中恢复了“收窄时仅显示图标”开关。",
                ],
                highlights: [
                    Highlight(symbol: "eye.slash", title: "使用独立窗口打开无痕标签页",
                              text: "在“设置 › 标签页”中开启后，所有无痕标签页都会在同一个无痕窗口中打开。"),
                    Highlight(symbol: "rectangle.split.3x1", title: "并排显示所有空间",
                              text: "点按边栏底部的按钮，可将所有空间展开为面板。"),
                    Highlight(symbol: "music.note", title: "音乐连续播放",
                              text: "后台标签页里的歌曲播完后会自动播放下一首，暂停时也会保留进度。"),
                    Highlight(symbol: "video", title: "通话不中断",
                              text: "其他 App 遮住 Search 时，Google Meet 不再卡住。"),
                    Highlight(symbol: "xmark.octagon", title: "按 ⌘W 不再崩溃",
                              text: "现在可以安全关闭仍在加载的标签页。"),
                ]),
        Release(version: "1.0.23", changes: 27, fixes: 62,
                settings: ["sidebar.roomy", "fold.loadingLine", "address.place", "pins.folderPeek", "pins.crossDeletes",
                           "tabs.doubleClickTitleBar", "sites.keep", "news.note"],
                lines: [
                    "“查找设置”仍可找到所有选项，并会自动展开“高级”以显示结果。",
                    "已移除标签页阅读进度填充、按压效果、阅读模式下的 Markdown 副本、⌘T 输入框后方的页面隐藏、点按标签页仅编辑地址及页面回弹。",
                    "主页背景保留“关闭”“纯色”“渐变”和“图片”。原先选择“壁画”或“贴纸”的设置已改为“关闭”。",
                ],
                highlights: [
                    Highlight(symbol: "slider.horizontal.3", title: "设置页缩短一半",
                              text: "多数选项现已内置，较少使用的选项可在各页底部的“高级”中找到。"),
                    Highlight(symbol: "person.crop.circle.badge.checkmark", title: "保持登录状态",
                              text: "重新启动 Search 后，银行等网站不再每次都要求重新登录。"),
                    Highlight(symbol: "network", title: "直接打开家庭网络地址",
                              text: "可直接打开 umbrel.local、.lan 或 .home 等地址。"),
                    Highlight(symbol: "eye.slash", title: "更简洁的无痕窗口",
                              text: "没有窗口时按 ⇧⌘N 只会打开一个无痕标签页，前面不再多出空白页。"),
                    Highlight(symbol: "icloud", title: "同步大型书签库",
                              text: "从 Zen 或 Arc 导入的数千个书签现可通过 iCloud 同步到 iPhone。"),
                    Highlight(symbol: "rectangle.topthird.inset.filled", title: "可选的加载进度条",
                              text: "页面顶部的细线恢复为默认关闭，可在“设置 › 外观”中开启。"),
                ]),
        Release(version: "1.0.22", changes: 26, fixes: 63,
                settings: ["meet.pip", "home.tiles", "pins.preview", "glyph", "downloads.screenshots",
                           "pages.capture.copyOnly", "hiding.shapes", "split.controls", "motion.downloads",
                           "tabs.clickRenames", "developer.local", "profiles"],
                lines: [
                    "可从 Dia、Ardia 和 Yab 导入空间、固定标签页和文件夹。",
                    "通过“文件 › 导出空间…”可将所有空间保存到一个文件。",
                    "右键点按地址栏即可选择“粘贴并前往”。",
                    "正在播放声音的固定标签页方块会显示扬声器，点按即可静音。",
                    "隐藏元素时按住 ⌥ 可隐藏所有与指针所指元素相似的元素。",
                    "打开数百个标签页依然轻快，Search 空闲时仅占用约 42 MB 内存。",
                ]),
        Release(version: "1.0.21"),
        Release(version: "1.0.20"),
        Release(version: "1.0.19"),
        Release(version: "1.0.18"),
        Release(version: "1.0.17"),
        Release(version: "1.0.16"),
        Release(version: "1.0.15"),
        Release(version: "1.0.14"),
        Release(version: "1.0.13"),
        Release(version: "1.0.12"),
        Release(version: "1.0.11"),
        Release(version: "1.0.10"),
        Release(version: "1.0.9"),
        Release(version: "1.0.8"),
        Release(version: "1.0.7"),
        Release(version: "1.0.6"),
        Release(version: "1.0.5"),
        Release(version: "1.0.4"),
    ]

    /// What a card opened now lists: first the leading switches still off,
    /// then the version's own; under their caption, the earlier ones still
    /// off.
    @MainActor static func rows(for release: Release, prefs: Preferences) -> (leading: [Toggle], own: [Toggle], earlier: [Toggle]) {
        (toggles.filter { $0.lead && !$0.get(prefs) && $0.shown(prefs) },
         toggles.filter { !$0.lead && $0.since == release.version && $0.shown(prefs) },
         toggles.filter { !$0.lead && older($0.since, than: release.version) && !$0.get(prefs) && $0.shown(prefs) })
    }

    /// This version's card, when it has one.
    static var current: Release? { releases.first { $0.version == Updater.version } }

    /// What Settings › What's New shows: this version's release, or the
    /// newest one before it (a build between releases).
    static var latest: Release? { latest(for: Updater.version) }

    static func latest(for version: String) -> Release? {
        releases.first { !older(version, than: $0.version) } ?? releases.first
    }

    /// The card's one sentence: "26 new features and changes, 63 fixes in
    /// 1.0.22", or plainer while the counts aren't in.
    static func summary(_ release: Release) -> String {
        let parts = [release.changes.map { "\($0) 项新功能和改进" },
                     release.fixes.map { "\($0) \($0 == 1 ? "fix" : "fixes")" }].compactMap { $0 }
        guard !parts.isEmpty else { return "\(release.version) 版新内容" }
        return parts.joined(separator: ", ") + "（\(release.version) 版）"
    }

    /// The rows Settings › What's New lists for a release: its ids, in its
    /// order, that SettingsIndex still has.
    static func items(_ release: Release) -> [SettingsItem] {
        release.settings.compactMap { id in SettingsIndex.items.first { $0.id == id } }
    }

    /// Settings › What's New › Worth a look: the leading switches (Sync with
    /// iCloud, Handoff), on for a new install, as their usual rows for whoever
    /// had Search before and has them off, until they have been seen there
    /// once. No card asks any more (27 Nov 2026).
    static let worthSeenKey = "whatsnew.worth.seen"

    @MainActor static func worthALook(_ prefs: Preferences, _ store: UserDefaults = Store.settings) -> [String] {
        let seen = Set(store.stringArray(forKey: worthSeenKey) ?? [])
        return toggles
            .filter { $0.lead && !$0.get(prefs) && $0.shown(prefs) }
            .compactMap(\.settingsID)
            .filter { !seen.contains($0) && SettingsIndex.item($0) != nil }
    }

    /// Shown once: not offered again, whatever they are left at.
    static func sawWorth(_ ids: [String], _ store: UserDefaults = Store.settings) {
        guard !ids.isEmpty else { return }
        let seen = store.stringArray(forKey: worthSeenKey) ?? []
        store.set(seen + ids.filter { !seen.contains($0) }, forKey: worthSeenKey)
    }

    /// Settings › What's New wears a dot until it's opened once after an
    /// update: set as the card comes (due), never on a fresh install.
    static let dotKey = "whatsnew.dot"

    static func unopened(_ store: UserDefaults = Store.settings) -> Bool {
        guard let latest, let dot = store.string(forKey: dotKey) else { return false }
        return dot == latest.version
    }

    static func opened(_ store: UserDefaults = Store.settings) {
        store.removeObject(forKey: dotKey)
    }

    /// Version strings in order: 1.0.10 after 1.0.9.
    static func older(_ one: String, than other: String) -> Bool {
        let a = one.split(separator: ".").compactMap { Int($0) }
        let b = other.split(separator: ".").compactMap { Int($0) }
        for i in 0..<max(a.count, b.count) {
            let x = i < a.count ? a[i] : 0, y = i < b.count ? b[i] : 0
            if x != y { return x < y }
        }
        return false
    }

    private static let seenKey = "whatsnew.seen"

    /// At launch, once: whether the card is due. Not on a fresh install (the
    /// welcome is up, and this version counts as seen), nor in a test world
    /// unless the bench asks; otherwise once per version that has a card.
    /// With the note switched off (Settings, or the card's own line) the
    /// version still counts as seen and Settings › What's New still gets its
    /// dot, but nothing is shown.
    @MainActor static func due(prefs: Preferences, welcoming: Bool, store: UserDefaults = Store.settings,
                               release: Release? = WhatsNew.current, testing: Bool = Store.testing) -> Bool {
        guard let current = release, !testing else { return false }
        if welcoming {
            store.set(current.version, forKey: seenKey)
            return false
        }
        guard store.string(forKey: seenKey) != current.version else { return false }
        // A card seen since the iPhone block came onto it (1.0.18) already
        // offered it, or the welcome did: not offered again (OptIn.shownKey).
        if let before = store.string(forKey: seenKey), !older(before, than: OptIn.shownSince) { OptIn.markShown(store) }
        store.set(current.version, forKey: seenKey)
        store.set(current.version, forKey: dotKey)
        return prefs.updateNote
    }

    /// Search › What's New… and the About window's button (idea 968): this
    /// version's card again, exactly as after an update, switches and all.
    /// Nothing is marked: the card was already seen once.
    @MainActor static func showAgain(in browser: Browser) {
        guard current != nil else { return }
        browser.newsShowing = true
    }

    // MARK: - every version's notes

    /// What a version brought, for Settings › About › What's New…
    struct Notes {
        let version: String
        let date: String
        /// A sentence or two: what the version is about.
        let headline: String
        let new: [String]
        let better: [String]
        let fixed: [String]
    }

    /// Newest first.
    static let notes: [Notes] = [
        Notes(
            version: "1.0.28", date: "2026 年 12 月 9 日",
            headline: "恢复对 macOS 14 Sonoma 的支持，并修复了用户反馈的问题。",
            new: [
                "在 ⌘T 输入框中按 ⌘Return 可原样打开所输入的内容，浮动菜单在输入为空时默认选中“打开空白标签页”。",
                "选择“显示 › 清除网站数据并重新载入…”并确认，即可清除当前网站的数据。",
                "可选择按一次 ⌘W 关闭整组标签页，默认关闭。",
            ],
            better: [
                "可隐藏最后一个空间按钮旁的 +。",
            ],
            fixed: [
                "修复自 1.0.25 起 Search 在 macOS 14 Sonoma 上启动时退出的问题。",
                "修复 ⇧⌘B 将 ⌘T 输入框下方页面加入书签，忽略已输入地址的问题。",
                "修复截屏时标签页编号遮住固定标签页图标的问题。",
            ]
        ),
        Notes(
            version: "1.0.27", date: "2026 年 12 月 9 日",
            headline: "新增类似 Arc 的分屏布局和页面上方的地址栏，并修复了用户反馈的问题。",
            new: [
                "分屏视图支持上下排列，可任意组合最多四个页面。",
                "通过“显示 › 显示工具栏”将地址栏置于页面上方，还可仅显示网站名称或为每个分屏页面显示工具栏。",
                "点按最后一个空间按钮旁的 + 可新建空间，创建后也可以更改登录身份。",
                "自动播放提供与 Safari 相同的三种选项，开启“拦截广告和跟踪器”后还会阻止后台弹窗。",
                "新增“文件 › 导出历史记录…”、按时间范围清除历史记录、“为所有标签页添加书签…”和可手动输入地址的“新建书签…”。",
                "新增在当前标签页之后打开 ⌘T、跨窗口共用一个活动页面、循环切换空间和单键导航等选项，均默认关闭。",
            ],
            better: [
                "“重新载入页面”会重新载入所有选中的标签页，Google Meet 迷你窗口新增“返回标签页”。",
                "多个编程智能体可同时使用 Search。",
                "窗口缩放和全屏切换更流畅，滑动切换空间时颜色也会随之变化。",
            ],
            fixed: [
                "修复打开书签列表导致书签名称清空的问题。",
                "修复扩展设为“所有网站”时重复运行脚本的问题。",
                "修复 LastPass 和 Proton Pass 丢失登录状态的问题。",
                "修复完整版开发者工具遇到极大数值时导致 Search 退出，以及扩展快捷键阻止 Search 启动的问题。",
                "修复 YouTube 广告移除后画面仍为黑屏的问题。",
                "修复开启深色网页后无法编辑 Google 表格的问题。",
                "修复 iCloud 同步时删除另一台 Mac 上新建空间的问题。",
                "修复固定的 Gmail 显示其他个人资料未读数量的问题。",
            ]
        ),
        Notes(
            version: "1.0.26", date: "2026 年 12 月 6 日",
            headline: "解决了 macOS 15 上的意外退出问题，并修复了用户反馈的问题。",
            new: [
                "每个个人资料都有独立的下载列表和保存文件夹。",
                "按住 ⌥⇧ 点按后台标签页，无需切换即可让它休眠。",
                "询问是否打开 App 时，可允许会议网站始终打开其 App。",
                "沿空间按钮所在行拖动即可重新排列空间。",
                "可将其他空间显示为圆点，也可淡化启动后从未打开的固定标签页，均默认关闭。",
            ],
            better: [
                "边栏中的圆环会显示还需滑动多远才能新建空间。",
                "新空间卡片的各部分依次出现。",
            ],
            fixed: [
                "修复在 macOS 15 上打开或切换标签页、输入地址或关闭最后一个标签页时 Search 意外退出的问题。",
                "修复安装扩展并打开大量标签页或固定标签页后切换空间卡住的问题。",
                "修复通过文件夹同步时，更改内容后窗口卡顿的问题。",
                "修复安装“隐藏邮件地址”扩展后 iCloud.com 退出登录的问题。",
                "修复每次打开扩展都重复请求麦克风或摄像头权限的问题。",
                "修复边栏仅显示图标时固定扩展不可见的问题，并修正液态玻璃标签页的边缘显示。",
                "修复在标签页地址栏按 ⌘Return 以及在新标签页按 Escape 时重新打开已关闭的固定标签页的问题。",
                "修复深色网页旁边栏边缘出现亮线的问题。",
            ]
        ),
        Notes(
            version: "1.0.25", date: "2026 年 12 月 5 日",
            headline: "新增全屏缩放动画、更窄的边栏和标签页通话标记，并修复了用户反馈的问题。",
            new: [
                "边栏可缩窄至 120 点，同时保留标题。",
                "通话中的标签页会显示摄像头和麦克风图标，点按即可暂停使用。",
                "将文字拖到标签栏即可搜索，将标签页拖出边栏即可在独立窗口中打开。",
                "历史记录支持按住 ⌘ 或 ⇧⌘ 点按，书签名称和地址可就地编辑。",
                "新增关闭上方或下方标签页、窗口置顶，以及添加密码时显示密码的按钮。",
                "可在全屏时让菜单栏浮在页面上方、悬停预览所有标签页、默认新建无痕标签页及使用自定义网页脚本，均默认关闭。",
            ],
            better: [
                "进入和退出全屏时，窗口会放大和缩小，取代交叉淡化效果。",
                "按 ⌘D 时也会保留标签页的前进和后退历史记录。",
                "并排显示空间时，每个空间的托盘中都有历史记录和归档。",
                "将新标签页位置设为“顶部”时，“新建标签页”行也会置顶。",
            ],
            fixed: [
                "修复 1Password 等扩展关联的 App 重复运行，最终导致 Search 崩溃的问题。",
                "修复扩展设为“部分网站”时占用数 GB 内存的问题。",
                "修复导出 PDF 时，框内滚动的页面只能导出窗口可见部分的问题。",
                "修复自定义过滤规则遗漏子域名，以及适用于 …/docs/* 的用户脚本未匹配 …/docs/ 的问题。",
                "修复小窗口标题栏双击操作和顶部标签栏布局下分屏关闭按钮的问题。",
                "修复单个窗口切换个人资料及居中输入框位置偏移的问题。",
                "修复显示密码后不再提示保存登录信息的问题，并修正 Apple“密码”账户的域名归类。",
                "修复从 Zen 导入时一直无法完成的问题。",
            ]
        ),
        Notes(
            version: "1.0.24", date: "2026 年 12 月 1 日",
            headline: "新增无痕窗口、并排显示所有空间，并修复了用户反馈的问题。",
            new: [
                "无痕标签页可使用独立窗口，程序坞菜单新增“新建无痕标签页”。",
                "可并排显示所有空间，每个空间各占一个面板。",
                "可从右键菜单前往选中的地址、共享标签页，并通过“历史记录 › 清除…”按时间范围清除记录。",
                "新增“文件 › 导出书签…”，边栏书签文件夹可就地展开，右键菜单新增“为此页添加书签”。",
                "可自行排列固定扩展，也可像 Arc 一样将它们放在地址栏旁。",
                "可选择用 ⌘W 关闭最后一个页面时关闭窗口、切换标签页时跳过固定标签页，以及拖放标签页来分屏，均默认关闭。",
                "防护功能支持自定义过滤规则和网站例外，AppleScript 支持切换个人资料。",
            ],
            better: [
                "小窗口会显示所在空间的名称，也可将页面发送到其他空间。",
                "⌃Tab 切换器的卡片新增 × 按钮，并标注通话中的标签页。",
                "订阅源和其他 XML 文件以树状结构显示。",
                "“高级”中恢复了“收窄时仅显示图标”开关。",
            ],
            fixed: [
                "修复用 ⌘W 关闭仍在加载的标签页时发生崩溃的问题。",
                "修复后台标签页播放音乐时无法自动切歌及暂停后丢失进度的问题。",
                "修复窗口被遮挡时 Google Meet 迷你窗口和通话卡住的问题。",
                "修复标签页唤醒后退出登录以及关闭最后一个窗口后声音仍在播放的问题。",
                "修复在 Threads 输入中文或日文时按 Return 意外发送消息的问题。",
                "修复小窗口打断全屏 App 及固定标签页图标边框显示异常的问题。",
                "修复在要求证明的网站添加通行密钥的问题，以及 Bitwarden 弹窗被截断的问题。",
                "修复每小时重复下载无法安装的更新的问题。",
            ]
        ),
        Notes(
            version: "1.0.23", date: "2026 年 11 月 29 日",
            headline: "重新启动后保持登录，iCloud 同步空间和固定标签页更安全，滚动更流畅，智能体速度也大幅提升。",
            new: [
                "标签页位于侧边时，可在“设置 › 外观”中将地址栏放在页面上方，与 Chrome 一样。",
                "可预览折叠的固定标签页文件夹、用 × 删除固定标签页、双击标签栏空白处缩放窗口，还可在页面顶部显示加载进度条。",
                "编程智能体可通过一次 run 调用完成整个任务，仅等待页面实际加载所需的时间，并大幅减少词元用量。",
                "可以同时开启 iCloud 同步和通过文件夹同步多台 Mac，由一台 Mac 在两者之间同步数据。",
                "为浅色或深色的固定标签页图标添加小衬底，让图标更醒目。X 等自带底色的图标会保留原样。",
                "按住 ⌃ 可查看各空间的编号，单独打开的图片会以深灰色为背景。",
            ],
            better: [
                "设置页缩短了一半。多数常用功能已内置，无需手动开启。较少使用的选项移至各页底部的“高级”，查找设置仍可找到所有选项并自动展开“高级”。",
                "已移除当前标签页阅读进度填充、标签页按压效果、阅读网站的 Markdown 副本、隐藏 ⌘T 输入框后方页面、点按标签页仅编辑地址、页面回弹，以及主页背景中的“壁画”和“贴纸”。原先使用这两种背景时会改为“关闭”，仍可选择纯色、渐变和图片。",
                "滚动时资源占用更低。仅在横向滑动时监听滚轮，每秒记录十次滚动位置，玻璃效果不再模糊页面后方的内容。",
                "网站证书改在主线程之外检查，加载 Gmail 和 YouTube 时窗口不再卡顿。",
                "与 Chrome 一样，“阻止跟踪器跨网站跟踪你”默认关闭，无痕标签页仍会启用。",
                "建议优先显示页面标题，组内标签页可一键关闭。",
            ],
            fixed: [
                "修复使用会话 Cookie 保持登录的网站在每次重新启动后退出登录的问题。",
                "修复 iCloud 同步收到其他设备的空列表或不完整列表后清空本机固定标签页或空间的问题。备份现也包含空间、固定标签页和标签页。",
                "修复开启 iCloud 同步但关闭空间同步时固定标签页未同步的问题。",
                "修复滑动、点按标签页或按 ⌘1–⌘9 后无法返回全屏视频的问题。",
                "修复启用防护后 YouTube 仍显示赞助内容和横幅，以及 YouMath 和 Chimica-online 拦截广告过滤器的问题。现在也会拦截 RaiPlay 广告。",
                "修复 Coupert 等扩展临时固定的标签页被保存为个人固定标签页的问题。",
                "修复大量导入的书签无法同步到 iPhone 的问题。",
                "修复在始终允许的网站上 Google Meet 找不到摄像头和麦克风的问题。",
                "修复暂停后按播放键打开“音乐”以及 MetaMask 一直加载的问题。",
                "修复查找设置时输入卡顿及设置输入框中 ⌘V 无效的问题。",
            ]
        ),
        Notes(
            version: "1.0.22", date: "2026 年 11 月 27 日",
            headline: "打开数百个标签页或闲置时都保持轻量。",
            new: [
                "与 Chrome 一样，离开通话标签页时 Google Meet 会显示自己的迷你窗口，摄像头、麦克风和背景模糊继续工作。默认开启，可在“设置 › 视频”中关闭。",
                "可从 Dia、Ardia 和 Yab 导入空间、固定标签页、文件夹和个人资料。",
                "在“设置 › 标签页”中开启后，新标签页地址栏下方会显示网站快捷方式，可直接添加、编辑和移动。",
                "悬停可预览固定标签页，播放声音的固定标签页方块会显示扬声器。",
                "新增在下载列表显示截屏、仅拷贝截屏、隐藏元素时移动和调整大小、分屏页面悬浮控件、下载动画及点按重命名当前标签页，均默认关闭。",
                "新增本地网站开发者模式、隐藏同类元素、“文件 › 导出空间…”和“粘贴并前往”。",
            ],
            better: [
                "即使打开 400 个标签页也能保持流畅。打开和关闭标签页、选择固定标签页及切换空间所需时间大幅缩短，边栏滚动也不卡顿。",
                "Search 空闲时仅运行一个进程，内存占用约 42 MB，1.0.21 则为三个进程共 66 MB。打开大量标签页时内存占用也有所下降。",
                "标签页和固定标签页默认显示网站图标，取代原来的字母。",
                "后台标签页分批加载，重新载入大量标签页时窗口不再卡顿。",
                "打开大量标签页时，访问链接或提交表单对窗口流畅度的影响更小。",
                "iCloud 同步未进行时，始终会显示原因。",
            ],
            fixed: [
                "修复深色网页几乎全黑、边框消失的问题。现在会依据网页原有配色调整亮度。",
                "切换 Wi-Fi 或连接 VPN 时，如果暂时找不到网站，会自动重试并加载。",
                "修复 ClickUp Brain 无法启动以及使用 Fabric 剪藏工具时页面反复重新载入的问题。",
                "当 macOS 阻止 Search 访问下载文件夹时，会询问一次保存位置，避免所有下载失败。",
                "修复仅显示图标时点按当前标签页会将其关闭的问题。",
                "修复 OneDrive 和 SharePoint 中的“在桌面应用中打开”无法启动 Word 或 Excel 的问题。",
                "修复从 iPhone 接力打开网页会关闭窗口内标签页的问题。",
                "修复 Discord、Zoom 和 Meet 的屏幕共享列表中找不到全屏视频的问题。",
                "修复使用重定向返回的网站上“通过 Apple 登录”会自行关闭标签页的问题。",
                "修复沿左边缘拖动时隐藏的边栏中途展开的问题。",
                "修复多个后台标签页播放媒体时“正在播放”仅显示最新一项的问题。",
                "修复删除从未打开过空间的个人资料时 Search 崩溃的问题。",
            ]
        ),
        Notes(
            version: "1.0.21", date: "2026 年 11 月 25 日",
            headline: "修复了用户反馈的 NordPass、YouTube 登录等问题。",
            new: [
                "在“设置 › 键盘与鼠标”中可开启未输入文字时按退格键后退、⇧⌫ 前进。",
                "在“设置 › 空间与固定标签页”中可选择隐藏 ⌘T 和 ⌘L 输入框后方的网页，显示纯色背景。",
                "在“设置 › 浏览”中可开启输入时按 Return 采用首项建议，与 Arc 命令栏一样。",
            ],
            better: [
                "“隐藏元素”会准确记录所选对象，下次访问时仅隐藏该元素，不影响其他相似元素。该网站所有已打开的页面都会立即生效。",
                "对于较长的 Google 文档等内部滚动的页面，标签页唤醒后会恢复原来的阅读位置。",
                "将指针快速移过窗口侧边即可展开用 ⌘S 收起的边栏。",
                "从 Zen 导入的标签页会进入同名空间，即使只保存在 Zen 自己的文件中也能导入。",
                "深色网页功能会保留 SVG 图片原样，也不会改变 Google 文档、表格和幻灯片的外观。",
                "扩展现在可以访问 chrome.identity.AccountStatus，Fathom AI Note Taker 等扩展会在每次请求前查询它。",
                "下载没有数据传入时会显示“已停滞”。下载列表的按钮位于文字下方，滚动后顶部逐渐淡出。",
                "连续关闭顶部标签页时，下一个标签页的关闭按钮会移到上一个按钮所在的位置。",
                "Apple“密码”再次请求验证码时，日志会说明上次配对结束的原因，也会记录扩展与本机 App 连接断开的原因。",
            ],
            fixed: [
                "修复 NordPass 卡住且弹窗显示为空白黑框的问题。",
                "修复主要观看视频时 YouTube 每隔几周退出登录的问题。操作浮动视频和边栏播放器现也算作使用网站。",
                "修复 Gmail“添加其他账号”等网站指定尺寸的弹窗中不显示已存密码和通行密钥的问题。",
                "修复部分员工门户等网站将所有输入框标为新字段时不提供已存密码的问题。",
                "修复小窗口中的页面自行关闭后窗口仍然保留的问题。",
                "修复 Search 在后台时待确认的扩展更新被丢弃的问题。现在可在“设置 › 扩展”中查看。",
                "修复当前固定标签页、用 ⌘W 收起的固定标签页、启动时恢复的固定标签页及图标边栏中的“网站信息…”无响应的问题。",
                "修复从 Arc 导入的空间在重新开关空间功能前显示为空的问题。",
                "修复在同一窗口切换个人资料时几乎每次都弹出空间名称的问题。",
                "修复通过迁移助理设置的两台 Mac 共用同步标识，互相将对方标签页识别为本机标签页的问题。",
                "修复浮动视频的返回箭头将其他窗口带到前台的问题。",
                "修复液态玻璃下标签页旁的按钮和标签页字母融入窗口后方背景，以及边栏滚动时玻璃效果未跟随标签页的问题。",
                "修复扩展新建的标签页未使用 ⌘T 空白页，以及主页背景超出窗口圆角的问题。",
                "修复大写输入的 LOCALHOST 等本地名称无法通过 HTTP 打开的问题。",
            ]
        ),
        Notes(
            version: "1.0.20", date: "2026 年 11 月 24 日",
            headline: "修复了用户反馈的程序坞、扩展弹窗等问题。",
            new: [
                "iCloud 会随打开的标签页同步标签页组。在另一台 Mac 上，“历史记录 › 其他设备上的标签页”会按组列出，并可选择“打开标签页组中的所有标签页”。",
                "在“设置 › 空间与固定标签页”中可选择在新标签页打开固定标签页中的链接。",
                "关闭最后一个标签页时保留窗口。与 Arc 一样，按 ⌘W 会保留最后一个空白标签页，可在“设置 › 标签页”中开启。",
                "可在“设置 › 标签页”中选择显示地址栏时点按当前标签页仍保留其名称。",
                "固定标签页离开原页面后，点按图标即可返回，与 Arc 一样。",
                "可同时移动多个选中的标签页到固定标签页文件夹或标签页组，按一次 ⌘Z 即可还原。",
                "编程智能体使用 Search 时，边栏底部会显示带“停止”按钮的卡片，与“更新已就绪”类似。",
                "在“设置 › 外观 › 窗口”中可选择停止滚动后淡出滚动条，使用鼠标时也适用。",
                "可将下载完成的文件从下载列表拖到网页或访达中。",
                "将链接发送到空间时，来自其他 App 且不匹配任何指定网站的链接可在选定空间打开。",
                "速览窗口支持屏幕共享，从固定的日历或 Gmail 中打开 Google Meet 也可以使用“立即演示”。",
                "输入 vnc://、ssh:// 等其他 App 的地址时，会在相应 App 中打开。",
                "可在“设置 › 视频”中开启使用空格键和方向键播放、暂停和快进快退已点按的视频。",
                "更新就绪时，边栏底部或标签页旁的胶囊按钮中会显示“更新已就绪”和“重新启动”。默认开启，可在“设置 › 关于”中调整。",
                "可在“设置 › 关于 › 开发者”中下载精简版开发者工具（Lighthouse、录制工具、设备工具栏）或完整版开发者工具（停靠在页面旁的 Chrome 风格面板）。默认仍使用网页检查器。",
                "固定标签页右键菜单新增“网站信息…”，可调整该网站的广告拦截等设置。",
                "在“设置 › 外观 › 标签页”中可选择仅在新标签页显示书签栏。",
                "在“设置 › 浏览 › 搜索引擎”中可为自定义搜索引擎设置搜索建议地址。",
            ],
            better: [
                "设置更易查找。“同步与其他设备”和“关闭与切换”各自成组，并说明了两种同步方式的区别。",
                "页面以卡片显示时按 ⌘S，页面、边栏和窗口按钮会一起滑动。收起后页面与侧面板铺满窗口，再次呼出时边栏以圆角卡片浮在页面上方。",
                "即使不使用小窗口，也可跳转到已打开该页面的标签页。",
                "“在页面上查找”可搜索 Reddit、MSN 等网页内部组件中的文字。",
                "扩展弹窗会随内容自动调整大小。",
                "安装 AdGuard 时，Search 不再在每次启动时重复编译规则。",
                "更多登录页面可在电子邮件输入框中提供已存密码。",
                "“此网站上已隐藏的元素…”窗口可以移动，恢复元素后对应项目会立即消失。",
                "空间的“颜色…”可预览颜色应用到窗口后的实际效果。",
            ],
            fixed: [
                "隐藏书签按钮时，按 ⇧⌘B 会提示“已添加书签”或“已有书签”。",
                "修复从任意 App 唤出地址栏后打开的小窗口被原 App 遮挡的问题。",
                "修复显示浮动视频时点按程序坞图标无响应，以及首个窗口未出现在“窗口”菜单中的问题。",
                "页面加载失败时，地址栏现在可显示并拷贝加载失败的地址，不再显示上一页地址。",
                "修复使用 Dvorak – QWERTY ⌘ 布局时，⌘T、⌘W、⌘L 等快捷键仍遵循 Dvorak 字母位置的问题。",
                "修复窗口中央的 ⌘T 和 ⌘L 输入框无法接收按键的问题。",
                "修复 macOS 27 上 ⌘T 和 ⌘L 输入框打开完成时丢失键盘焦点的问题。",
                "修复 ⌘W 在固定标签页与新标签页之间循环，以及关闭固定标签页后未返回上一个固定标签页的问题。",
                "修复标签页关闭后网页进程仍占满一个处理器核心的问题。",
                "修复扩展弹窗未沿用所在窗口的登录状态、扩展页面进入怪异模式以及扩展列表打开后立即关闭的问题。",
                "修复页面边缘的菜单被折叠边栏遮挡，以及沿隐藏边栏拖动标签页时意外进入分屏视图的问题。",
                "修正窄窗口中的“设置 › 主题”、Search 内置页滚动条、边栏底部按钮和长标签页标题的显示。",
            ]
        ),
        Notes(
            version: "1.0.19", date: "2026年11月23日",
            headline: "修复了你们反馈的问题，也带来了更多熟悉的 Arc 操作。",
            new: [
                "“设为 Arc 风格”现在也能启用 Arc 较新的操作习惯。你可以在欢迎页面或从 Arc 导入后选择它。",
                "选择“Search › 新版功能…”即可重新打开此卡片。",
                "新增“文件 › 打开文件…”、“粘贴并匹配样式”、“在无痕标签页中打开链接”、“在分屏视图中打开图像”和“在分组中新建标签页”。",
                "书签栏放不下的项目可从末端的 » 打开。书签可只显示图标；用鼠标中键或按住 ⌘ 点按文件夹可打开其中的全部书签。",
                "在“设置 › 密码”中，可要求在填充已存储的密码前使用触控 ID。",
                "固定标签页可显示未读数。在“设置 › 隐私”中，可查看各网站的摄像头、麦克风、位置和通知权限。",
                "在“设置 › 键盘与鼠标 › 快捷键”中，可为切换到上一个或下一个空间，以及切换到各个个人资料设置快捷键。",
                "在“设置 › 外观”中，可分别隐藏后退、前进、重新载入和边栏底部的各个按钮。",
                "在“设置 › 扩展”中，可添加其他 App 随附的 Safari 扩展。此功能默认关闭。",
            ],
            better: [
                "uBlock Origin Lite 现在从启动之初就能拦截内容。",
                "Chrome 网上应用店中的已安装扩展现在可获得与新安装时相同的更新。检查失败后会在一小时内重试。",
                "更多登录页面现在可以使用已存储的密码，填充过程也更加安全。",
                "在全屏窗口中，Esc 键会像在 Safari 中一样交由页面处理。",
                "启用“切换 App 时自动悬浮视频”后，视频会等到窗口离开视野才悬浮。",
                "点按“仍要继续”时，只会信任你刚查看的那份证书。",
                "扩展管理器现在可通过 chrome.management 查看已安装的扩展。",
            ],
            fixed: [
                "修复了 uBlock Origin 弹窗、Readwise Highlighter、Raindrop.io 登录、Zotero Connector 和 Claude 侧面板的问题。",
                "修复了在 Google 表格中横向轻扫或快速滚动时意外返回上一页的问题。",
                "修复了分屏时出现两排窗口按钮，以及全屏栏比 Safari 更高的问题。",
                "修复了退出全屏后视频画面变白，以及 YouTube 页面被当作下载打开的问题。",
                "提高了浅色模式下液态玻璃标签页的可见度，并修复了侧面板闪白的问题。",
                "修复了标签页很多时，地址栏获得键盘焦点会导致窗口短暂无响应的问题。",
                "修复了 Enhancer for YouTube 按钮重复出现四次，以及扩展列表在屏幕角落打开后立即关闭的问题。",
                "修复了跨空间使用画中画返回按钮、缩窄边栏后的行布局，以及标签页重命名后标题无法正确更新的问题。",
            ]
        ),
        Notes(
            version: "1.0.18", date: "2026年11月22日",
            headline: "初始即支持同步、邮件接收更新动态，以及大家反馈的问题修复。",
            new: [
                "Sync with iCloud and Handoff are on for a new install, with both switches on the welcome's first page.",
                "News by email and the Search for iPhone beta: leave your email on this card, in the welcome or in Settings › About.",
                "A sidebar button beside the window's buttons, and a sidebar that narrows to icons. Settings › Appearance › Tabs.",
            ],
            better: [
                "⌘S is smooth again with several spaces and the column made icons only.",
                "With the tabs across the top, an open group shows where it starts and ends.",
                "Buttons say the key you set for them in Settings › Shortcuts.",
            ],
            fixed: [
                "In full screen, the menu bar no longer comes down over the tabs.",
                "Selecting text in a field at the very top of a page, and Rename on a pinned square.",
                "Asking to save a password nobody typed, and YouTube previews floating as a video.",
                "Windows coming back twice, sites at .local names, and tabs showing a lone \u{2026}.",
            ]
        ),
        Notes(
            version: "1.0.17", date: "2026年11月22日",
            headline: "支持从 Zen 导入空间、新增更多可导入浏览器，以及大家反馈的问题修复。",
            new: [
                "Coming from Zen brings its spaces, pins and folders, and open tabs come over from Firefox and Zen.",
                "Eleven more browsers to come from, and Safari directly when macOS allows it.",
                "Themes for the blank tab, your Home bookmarks as tiles, and ⌘T finding your open tabs. Settings › Themes and Settings › Tabs.",
                "A split pinned as a split, one button per space, and Try HTTPS first. Settings › Spaces & Pins and Settings › Privacy.",
            ],
            better: [
                "⌘S slides the column smoothly again, as in 1.0.15.",
                "Any space can be deleted, the first one included, and profiles can be put in any order.",
                "A bookmarks folder of thousands opens at once.",
            ],
            fixed: [
                "Pinned-row folders syncing between Macs, and the history of signed-out spaces.",
                "YouTube videos held at 0:00, YouTube Music's floating player, and Reddit's promoted posts.",
                "Client certificates for company sign-ins, security keys with passkeys off, and games locking the pointer.",
                "Stylus, Monarch Money, Floccus, Similarweb and Brandsearch.",
            ]
        ),
        Notes(
            version: "1.0.16", date: "2026年11月20日",
            headline: "支持与 iPhone 同步、接力，以及两天来大家反馈的问题修复。",
            new: [
                "Sync with iCloud: open tabs, pins, spaces and bookmarks with Search on iPhone, in public beta. Settings › General.",
                "Handoff of the page in front to your iPhone and iPad. Settings › General.",
                "The address bar always in sight, a glass window, and buttons at the top. Settings › Appearance.",
                "Choose the space a link from another app opens in. Settings › Spaces & Pins.",
            ],
            better: [
                "Switching spaces is about three times quicker with many tabs.",
                "The accounts under a sign-in box answer ↓, ↑ and Return.",
                "A sideways scroll in Google Sheets scrolls the sheet instead of going back.",
            ],
            fixed: [
                "Swish and other window managers moving the window, and ⌃⌘F.",
                "Teams' Shared tab, PDFs that stopped zooming, and Zotero Connector.",
                "⌘S forgetting the hidden column, and spelling corrected with correction off.",
                "A crash on macOS 27.2.",
            ]
        ),
        Notes(
            version: "1.0.15", date: "2026年11月18日",
            headline: "空间渐变色、可用的扩展、编程智能体，以及一天来大家反馈的问题修复。",
            new: [
                "A gradient or a stronger colour for a space. The space's menu › Colour….",
                "The same tabs in every window. Settings › Tabs.",
                "⌘1–⌘9 switch spaces, as in Arc. Settings › Spaces & Pins.",
                "Email links open in Gmail, Outlook.com, Fastmail or Proton Mail. Settings › General.",
                "Choose where each extension runs: all sites, some, or on click. Settings › Extensions.",
                "Claude Code or Codex can browse in tabs of their own while you watch. Settings › About › Developer.",
            ],
            better: [
                "Pages load faster with extensions on.",
                "Spread two fingers on a peek to open it as a tab.",
                "A right-click anywhere in the tab column has a menu.",
            ],
            fixed: [
                "Eagle, Cosmos, Raindrop.io, Language Reactor and Voice-over-Translation.",
                "Signing in to X with passkeys off, and 1Password passkeys.",
                "Claude's side panel once signed in.",
                "Extensions reopening their welcome tab at every launch.",
            ]
        ),
        Notes(
            version: "1.0.14", date: "2026年11月17日",
            headline: "实时文件夹、自定义网站样式、窗口空间主题色，以及大家反馈的问题修复。",
            new: [
                "Live folders: a folder in the pinned rows that fills itself from a feed. Right-click a pinned row › New Live Folder….",
                "Your own CSS for a site, as Arc's Boosts. Turn it on in Settings › Browsing.",
                "Keep the page as a card in full screen. Settings › Appearance › Window.",
                "⌘-click on a pin opens a new tab, as in Arc. Settings › Spaces & Pins.",
            ],
            better: [
                "A space with a colour gives the window a faint wash of it.",
            ],
            fixed: [
                "⌘1–⌘9 counting a group's closed tabs.",
                "⌫ leaving the page you were typing in.",
                "Extension popups that open themselves, such as Inoreader's.",
            ]
        ),
        Notes(
            version: "1.0.13", date: "2026年11月17日",
            headline: "固定行文件夹、四页分屏视图、Mac 间同步，以及大家反馈的问题修复。",
            new: [
                "Sync your spaces, pins, bookmarks and a few settings between your Macs, through a folder they share. Settings › General.",
                "Folders in pinned rows, as in Arc. Settings › Spaces & Pins.",
                "Capture… in the View menu: a picture of part of a page, or all of it.",
                "Commands in the address field, as Arc's Command Bar.",
                "History › Archived Tabs: the tabs Search closed by itself, for 30 days.",
                "A colour for each space, from the space's menu.",
                "The address field from any app, with a key of your own. Settings › Keyboard & Mouse.",
            ],
            better: [
                "Split View holds up to four pages.",
                "Switching tabs shows the page sooner.",
                "A new install starts with the tabs down the side, and links from other apps in a small window.",
            ],
            fixed: [
                "⌘T opening its page in a group, from an empty tab left there.",
                "A window opened with ⌘N that the menus didn't act on.",
                "Control Panel for YouTube not saving its switches.",
                "The floating video coming back small in its tab.",
                "A link from another app bringing up the browser's window beside its small one.",
            ]
        ),
        Notes(
            version: "1.0.12", date: "2026年11月9日",
            headline: "表单自动填充联系人信息、重新支持在顶部拖动标签页，以及大家反馈的问题修复。",
            new: [
                "Your card in Contacts under a box for your name, email, phone or address, as in Safari. Turn it on in Settings › Passwords.",
                "Open All in New Tabs at the foot of each folder in the Bookmarks menu.",
            ],
            better: [
                "A tab carried off its row or column goes with the pointer.",
                "Pages with many frames load quicker with extensions such as 1Password.",
            ],
            fixed: [
                "A tab across the top that couldn't be dragged, moving the window instead, with Tabs give when pressed on.",
            ]
        ),
        Notes(
            version: "1.0.11", date: "2026年11月9日",
            headline: "将链接发送至指定空间、全局浏览器代理、多标签页窗口更流畅，以及大家反馈的问题修复。",
            new: [
                "Send links to a space, as in Arc: the sites you choose open in their space, in Settings › Spaces & Pins or a tab's right-click menu.",
                "An HTTP or SOCKS5 proxy for the whole browser, in Settings › Privacy.",
                "Bring Things Over can bring the tabs Helium, Chrome or another Chromium browser has open, with their groups.",
                "⌥-click a tab to put it beside the page in Split View.",
                "Replace a pin's page with the one it shows, from the pin's right-click menu.",
            ],
            better: [
                "Typing in the address field and swiping between spaces stay quick with many tabs open.",
                "Your site shortcuts are offered as you type, like the built-in sites.",
                "The tab column has no scroll bar, as the tabs across the top.",
                "Show how far you've read is off unless you turn it on.",
                "Passkeys and saved passwords are handled more carefully, and the sites you sign in to stay out of the Mac's log.",
            ],
            fixed: [
                "⌘-click opening a link in the same tab on some shops.",
                "The floating video flickering as it pops out of the page.",
                "Closing a window right after using it taking away its space's pins.",
                "And more, from your messages and pull requests.",
            ]
        ),
        Notes(
            version: "1.0.10", date: "2026年11月8日",
            headline: "网站卡片内管理权限、Claude for Chrome 现可在 Search 中运行、⇧⌘T 完整恢复关闭的标签页，以及大家反馈的问题修复。",
            new: [
                "Site Permissions in the site card: camera, microphone, location and notifications, each Ask, Allow or Block.",
                "Codes from Apple's Passwords app under the box that asks for one.",
                "Choose the language pages are translated into, in Settings › Browsing.",
                "Shift-Return searches with a second engine, if you pick one in Settings › Browsing.",
                "Copy Address in a download's right-click menu.",
                "With a site put in the address field with Tab, what you searched there before, read from this Mac only.",
            ],
            better: [
                "The address field says where Return goes, and the key that raised it puts it away.",
                "⇧⌘T brings a tab back with its Back and Forward, and brings back Settings, History and the other pages of Search.",
                "Turning the blocker off for one site is a switch in the site's card.",
                "With Tabs show: Letters, a tab's letter is beside its title.",
                "⌘S slides the column at once, and keeping a bookmark no longer stalls a window with many tabs.",
                "Dragging one of several selected tabs carries them all.",
                "A space's downloads folder is one Downloads submenu in its menu.",
            ],
            fixed: [
                "Claude in Chrome's actions, which all failed with \"No tabs to group\".",
                "Discord signing you out when reloaded with the column out.",
                "A video on a TV or second display floating out when you work in another app on this screen.",
                "A tab carried past another or a Split View pair drifting away from the pointer.",
                "A closed tab's video or music playing on in the background.",
                "uBlock Origin Lite leaving GitLab and similar pages half-drawn.",
                "A waking tab shown zoomed in, and a window stuck after a video's full screen.",
                "And many more, most from your messages and pull requests.",
            ]
        ),
        Notes(
            version: "1.0.9", date: "2026年11月4日",
            headline: "侧边面板集成 Claude、单窗口多个人资料，以及大家反馈的问题修复。",
            new: [
                "Profiles in one window, as in Arc, if you turn it on in Settings › Spaces & Pins.",
                "Downloads can open floating by its button, or in the side panel.",
                "Delete in a pin's right-click menu.",
            ],
            better: [
                "Claude in Chrome's side panel is signed in when your tabs are.",
                "Address suggestions match words anywhere in a page's title and forgive typos.",
                "⌘R reloads the page in a peek, and a link's menu starts with Open Link in New Tab.",
                "A video floats when you switch spaces, if automatic floating is on.",
            ],
            fixed: [
                "Copy Image copies at once, where a big picture took up to a minute.",
                "Google Docs and Sheets are sharp on macOS 26.3 and earlier.",
                "A pin no longer stays stuck mid-drag, and a page no longer stays shifted after a swipe back.",
                "A page that keeps crashing stops reloading itself and says so.",
                "And many more, most from your messages and pull requests.",
            ]
        ),
        Notes(
            version: "1.0.8", date: "2026年11月2日",
            headline: "数十项大家反馈的问题修复，以及一些小改进。",
            new: [
                "Open Link in Split View, in a link's right-click menu.",
                "Close Tabs Below, beside Close Other Tabs.",
                "File › Save Page As… keeps a page as one web archive.",
                "Closing a tab can take you back to the one you were on before, if you turn it on.",
            ],
            better: [
                "Bookmarks in the address field as you type, by name or address.",
                "Links opened behind a page go after it in the order you clicked them.",
                "⌘W closes every tab picked in the column; a tab in a group is put away rather than closed.",
                "Closing the last window lets its pages sleep, as Safari and Chrome do.",
            ],
            fixed: [
                "Typing in a new tab no longer stops with a beep after the first letters.",
                "The page under a peek no longer reacts to the pointer.",
                "1Password no longer quits Search on macOS 15; Claude's and ChatGPT's side panels and Vimium C work again.",
                "Picture in picture's button takes you back to the video, and a paused full-screen video takes clicks.",
                "And many more, most from your messages and pull requests.",
            ]
        ),
        Notes(
            version: "1.0.7", date: "2026年10月25日",
            headline: "网页式设置、个人资料、页面翻译、Apple 密码，以及无广告 YouTube。",
            new: [
                "Settings, History, Downloads, Bookmarks and Passwords open as pages in tabs of their own; Settings is sorted into sections with ⌘F to find a setting.",
                "Profiles: each keeps its own spaces, sign-ins, history and bookmarks, one per window.",
                "Translate a page on your Mac, from its right-click menu; nothing is sent anywhere.",
                "Your passwords from Apple's Passwords app, under the sign-in field.",
                "Shield blocks YouTube's ads.",
                "The tab you're on shows its site; plain http and look-alike names always show.",
                "A site in the side panel, a column of icons only, ask before quitting, tab numbers while ⌘ is held.",
                "Copy Clean Link, Fold All Groups, Move Group to Space, ⌃Tab on a key of your own, Open 2 Tabs in Split View.",
            ],
            better: [
                "Fewer switches: Split View, tab groups and more are simply there; pins keep their site by default.",
                "Drag tabs onto the pins and pins back among the tabs; small handles on the edges you resize.",
                "A call keeps its camera and sound when you switch tabs.",
                "Reading mode keeps pictures and charts and follows light and dark.",
            ],
            fixed: [
                "Saved accounts show under the sign-in field again, and only in real sign-in fields.",
                "Sites you allow get your location; links to other folders' files open.",
                "Norma's and other extensions' block pages show; an extension's rules no longer blank pages.",
                "And many more, most from your messages and pull requests.",
            ]
        ),
        Notes(
            version: "1.0.6", date: "2026年10月24日",
            headline: "侧边面板、可按需打开已拦截的弹窗，以及一个月来大家反馈的问题修复。新功能默认关闭，更新后的卡片可按需开启。",
            new: [
                "An extension's side panel, as in Chrome: Claude's, ChatGPT's or Sider's panel opens beside the page instead of in a tab.",
                "A pop-up refused because no click asked for it says so beside the tab's title, with Open and Always Allow, as in Safari.",
                "Suggestions from your search engine as you type, never from a private tab.",
                "Extensions in private tabs, each with its own switch in Settings › Extensions.",
                "Pins go back home and keep their site, with links elsewhere in a peek; pins can sit above every space.",
                "Tabs can close themselves after a while, and chosen sites can stay awake.",
                "⇧⌘W closes the window, the mouse's side buttons change space, and media keys reach the page.",
                "New tabs at the top or the bottom, a floating ⌘T, roomier tabs, and light pages darkened in dark mode.",
                "Select several tabs with ⌘- or ⇧-click, export a page as a PDF, and Open With from the Finder.",
            ],
            better: [
                "The page as a card can be turned off, and full screen goes edge to edge.",
                "Leaving a video's full screen happens in one move.",
                "Pins in spaces you aren't in sleep and give their memory back.",
                "A bookmark opens in a tab of its own, never in a pin's place.",
                "Claude in Chrome signs in, and signs in again quietly each time Search starts.",
                "Stylus and Vimium C work.",
            ],
            fixed: [
                "A pop-up rewritten by the page that opened it is no longer offered that site's saved passwords.",
                "Sites you allow to know your location get it.",
                "Start with a fresh window keeps your tab groups and named tabs.",
                "A Gmail link opens one tab, not two.",
                "A video file opened as a page plays.",
                "Links between files on your Mac open, and links in AI chats' answers too.",
                "Saved accounts show with Split View on.",
                "Dragging a tab across the top moves the tab, not the window.",
                "And many more, most from your messages and pull requests.",
            ]
        ),
        Notes(
            version: "1.0.5", date: "2026年10月14日",
            headline: "分屏视图、固定行、通知与屏幕录制支持。新功能默认关闭，更新后的卡片可按需开启。",
            new: [
                "With the tabs down the side, the page sits in the window as a card, a little apart from the column.",
                "Split View: two tabs side by side. Drag a tab to the left or right edge of a page, choose Open in Split View in its menu, or press ⌥⌘N.",
                "Pinned rows, as in Arc: a pin can be a row with its name, under the squares, and Clear closes the tabs below.",
                "Websites can send notifications and ask for your location, as in Safari, site by site.",
                "Loom and other screen recorders work: macOS asks what to share each time, and a pill says who is recording, with Stop.",
                "Search a site straight from the address field, as in Arc: type its name, then Tab.",
                "Passkeys show under the sign-in field, beside your saved passwords.",
                "Sign-ins that ask for your name first, or for a password alone, offer your saved accounts too.",
                "Your Mac's text replacements work in pages, and Edit › Substitutions turns them, smart quotes and smart dashes on or off.",
                "Find says “3 of 17”, paints every match, and can match case or whole words.",
                "Downloads pause and resume.",
                "Open Link in New Tab leaves you where you are; hold ⌥ to go to it.",
                "Search can start with a fresh window: your pinned tabs, tab groups and named tabs, and none of last time's others.",
                "Intel Macs get a download of their own.",
            ],
            better: [
                "Search is built for size, so all of this fits in 6.8 MB, and pages that change all the time, like a chat writing its answer, stay quick.",
                "An extension's popup window opens as a small window, as in Chrome: a password manager's vault, a sign-in.",
                "Esc closes a new tab you haven't used, and words typed into a new tab wait for you.",
                "Tampermonkey installs scripts from a link, and SingleFile saves pages again.",
                "Close Group in a tab group's menu, and one ⇧⌘T brings the whole group back.",
                "Don't Float Videos Here, in a site's card.",
                "Bringing Arc over keeps its shape: pinned pages as pinned rows, its folders as named tab groups.",
                "Too many pinned extensions no longer push the column off screen.",
                "Empty a bookmark's name and it is its icon alone on the bookmarks bar.",
            ],
            fixed: [
                "A live video, on X and elsewhere, no longer jumps every few seconds.",
                "A site's icon follows the page: GitHub's in the dark, a chat's unread count, and each port of localhost its own.",
                "Pins brought over from Arc wear their icons straight away.",
                "The tabs come back after a video's full screen.",
                "A folder in the bookmarks list opens whole.",
                "Signing in with a passkey works on GitHub again.",
                "Bitwarden's passkey window, its sync and its narrow popup.",
                "Keys in games no longer make the Mac beep.",
                "History keeps localhost:3000 and localhost:4000 apart.",
                "Copy Image works on WhatsApp Web's photos.",
                "Signing in to Claude's extension finishes on claude.ai.",
                "The Bookmarks menu keeps its bookmarks while a tab's title keeps changing.",
                "Popovers keep their rounded corners on macOS 15.",
                "Security hardening from a third careful private report, and many smaller fixes.",
            ]
        ),
        Notes(
            version: "1.0.4", date: "2026年9月27日",
            headline: "多窗口支持与众多新特性。大多数新功能默认关闭，更新后的卡片可按需开启。",
            new: [
                "Several windows. ⌘N opens one with its own tabs; drag a tab out of the row, or use Move to Window in its menu, and it moves with its page as it is. Pinned tabs are the same in every window.",
                "Tab groups, and a sidebar on the right.",
                "⌃Tab shows your recent tabs as pictures, the last one first: a quick ⌃Tab goes back to the tab you were on.",
                "Your own keyboard shortcuts, in Settings › Shortcuts.",
                "Downloads show while they happen: a small circle fills beside the other buttons, and the Finder and the Dock show the progress too. The button can stay there for good.",
                "Bring things over from Firefox, Zen, Helium, Comet, Opera, Chrome's other channels and Arc, its spaces and pinned tabs included, or from an exported file.",
                "Site shortcuts: a word of your own before a search sends it to that site, like yt cats to YouTube.",
                "Bookmarks in the order you choose, folders of your own, and a card to name a bookmark as you add it.",
                "Videos can wait for a click, and every site can start at a zoom of your choice.",
                "A double-click on a pinned tab takes it back to the page it was pinned at.",
                "Hold a back or forward swipe to pick a page from history.",
            ],
            better: [
                "Scrolling asks far less of the window, and a tab still loading no longer keeps the Mac busy.",
                "Where links go, peeking at a link with a shift-click, and flicking the floating video to a corner are now on.",
                "Tab managers and other extensions see every tab, in every window.",
                "Window › Move & Resize and the Mac's tiling work with Search's window.",
                "⌘K always opens the list of your tabs, whatever the page.",
            ],
            fixed: [
                "⌘← and ⌘→ go back and forward again.",
                "Links from Notion and other apps bring Search to the front.",
                "Addresses a dev server prints, like 0.0.0.0:3000, open.",
                "The tabs you had at quit are the ones that come back.",
                "The × closes a tab in the tab bar folded away with ⌘S.",
                "1Password, Bitwarden, NordPass, Passbolt, iCloud Passwords and the Claude extension each get their fixes.",
                "And many smaller fixes.",
            ]
        ),
        Notes(
            version: "1.0.3", date: "2026年9月24日",
            headline: "安全性改进与鼠标滚轮支持。",
            new: [
                "Copying a saved password asks for Touch ID.",
            ],
            better: [
                "A mouse wheel scrolls smoothly again on x.com and pages like it.",
                "History opens at once.",
                "Music keeps playing when you switch spaces.",
                "Pop-ups need a click.",
            ],
            fixed: [
                "The holes found in this week's reviews: an extension could read files outside its own folder, and a page or an ad could open another app without asking.",
                "Bitwarden signs in to a self-hosted server, and extension popups hear what changes while they're open.",
                "A link from Mail brings Search to the front, and a full-screen video no longer goes black.",
                "Your extensions may each ask once more for their permissions at their next update.",
            ]
        ),
        Notes(
            version: "1.0.2", date: "2026年9月24日",
            headline: "通行密钥、密码管理器与 Google 支持。",
            new: [
                "A site's passkey button brings up the Mac's own passkey sheet: Touch ID, your iPhone, a security key.",
                "Search can be the Mac's default browser.",
                "Each off until you turn it on in Settings: a bookmarks bar, a peek at a link with a shift-click, the video that follows you to another app, pages at 120 Hz, and where a link goes.",
                "Mute a tab, share a page, copy a link as Markdown, the mouse's back and forward buttons, and spaces in the bar across the top.",
            ],
            better: [
                "Faster to open, and new tabs in about 10 ms.",
                "Pages see nothing of Search that Safari doesn't show them, and a saved password is offered only on its own site.",
            ],
            fixed: [
                "1Password, Bitwarden and Proton Pass.",
                "If passkeys still fail after the update, restart your Mac once.",
            ]
        ),
        Notes(
            version: "1.0.1", date: "2026年9月23日",
            headline: "首个更新，凝聚了一天来大家的回复与 Pull Request。",
            new: [
                "Each off until you turn it on in Settings: Spaces, a sidebar that hides until the pointer reaches the edge, and the search engine of your choice.",
                "⌘S folds the sidebar away, a middle-click closes a tab, a tab can be renamed, and the Web Inspector is in the View menu.",
            ],
            better: [],
            fixed: [
                "Search opens again on macOS 14.",
                "Signing in to Google no longer reloads the page over and over with iCloud Passwords installed.",
                "⌘1–⌘9 on every keyboard layout, Tab between a form's fields, dragging tabs, a double-click along the top to fill the screen, and the Mac's beep while typing.",
            ]
        ),
        Notes(
            version: "1.0", date: "2026年9月23日",
            headline: "首个版本。一款纯粹、无干扰的 Mac 浏览器。",
            new: [
                "Tabs in a row or down the side, pinned tabs that keep their place, and one field for addresses and searches.",
                "Ads blocked before they load; passwords and passkeys in your keychain.",
                "Anything on a page can be hidden; articles open in a reading mode and videos float.",
                "Chrome extensions from the Chrome Web Store, on macOS 15.4 or later.",
                "Tabs you haven't looked at for half an hour sleep and give their memory back.",
                "It runs on the engine already in macOS and weighs 2.9 MB.",
            ],
            better: [],
            fixed: []
        ),
    ]
}

/// The card after an update, as simple as it can be (Drice, 28 Nov 2026:
/// it must not list what is new, the details live in Settings › What's
/// New): that Search was updated, one line, and the email box, in plain
/// view, for whoever hasn't left an email yet. Close, and a quiet way to
/// Settings › What's New.
struct WhatsNewCard: View {
    let release: WhatsNew.Release
    let close: () -> Void
    /// Settings › What's New.
    let settings: () -> Void
    /// A link from the card (the privacy page), opened in a tab.
    var open: (URL) -> Void = { NSWorkspace.shared.open($0) }
    /// For pictures: the email block's state, and whether it is offered
    /// whatever this Mac remembers.
    var optInStart: OptInForm.Phase = .idle
    var optInEmail = ""
    var optInForced: Bool? = nil
    /// Where "Don't show this after updates" is kept.
    @ObservedObject var prefs: Preferences = Shared.prefs

    /// The words on the card, short on purpose (WhatsNewTests holds them).
    static let title = "Search 已是最新版本"
    static let stopLabel = "更新后不再显示此窗口"
    static let lines = ["一些小幅改进和问题修复。", "新增支持打开 umbrel.local 等地址。"]

    /// The email block (OptIn.swift), read once as the card opens: offered
    /// on one card only (OptIn.cardOffers), and kept after an email is
    /// given, for its thanks.
    @State private var offering: Bool?
    @ObservedObject private var reach = OptIn.Reach.shared

    /// Left off while the Mac is offline, where a press could only fail.
    private var showsOptIn: Bool { (optInForced ?? offering ?? OptIn.cardOffers()) && (optInForced != nil || reach.online) }

    var body: some View {
        Plate(Self.title, width: 420, close: close) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Self.lines, id: \.self) { line in
                        Text(line)
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if showsOptIn {
                    OptInBlock(source: .whatsNew, open: open, start: optInStart, startEmail: optInEmail)
                }
            }
        } foot: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Button("查看更新内容", action: settings)
                        .buttonStyle(.plain)
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.muted)
                        .accessibilityLabel("在设置中查看更新内容")
                    Spacer()
                    Pill("关闭", filled: true, action: close)
                        .keyboardShortcut(.defaultAction)
                        .accessibilityLabel("关闭")
                }
                Button { prefs.updateNote.toggle() } label: {
                    HStack(spacing: 6) {
                        Image(systemName: prefs.updateNote ? "square" : "checkmark.square.fill")
                            .font(.system(size: 12))
                        Text(Self.stopLabel)
                            .font(.system(size: 11.5))
                    }
                    .foregroundStyle(Palette.muted)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Self.stopLabel)
                .accessibilityValue(prefs.updateNote ? "off" : "on")
                .accessibilityAddTraits(.isButton)
            }
        }
        .onExitCommand(perform: close)
        .onAppear {
            if offering == nil { offering = OptIn.cardOffers() }
            // Seen once is enough: the next version's card leaves it out.
            if optInForced == nil, showsOptIn { OptIn.markShown() }
        }
    }
}

/// The highlights, one per row: a small symbol, a bold title and one
/// sentence. The card and Settings › What's New draw the same list.
struct HighlightList: View {
    let highlights: [WhatsNew.Highlight]

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            ForEach(highlights, id: \.title) { item in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: item.symbol)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(Palette.muted)
                        .frame(width: 22, height: 22)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                        Text(item.text)
                            .font(.system(size: 12))
                            .foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(item.title). \(item.text)")
            }
        }
    }
}

/// Every version's notes, newest first: Settings › About › What's New…
struct ReleaseNotesPanel: View {
    let close: () -> Void

    var body: some View {
        Plate("新版功能", width: 560, close: close) {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    ForEach(WhatsNew.notes, id: \.version) { note in
                        version(note)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
            }
            .listHeight(480)
        }
    }

    private func version(_ note: WhatsNew.Notes) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("Search \(note.version)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                if !note.date.isEmpty {
                    Text(note.date)
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.faint)
                }
            }
            Text(note.headline)
                .font(.system(size: 13))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            list("新功能", note.new)
            list("改进", note.better)
            list("问题修复", note.fixed)
        }
    }

    @ViewBuilder
    private func list(_ title: String, _ lines: [String]) -> some View {
        if !lines.isEmpty {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(Palette.muted)
                ForEach(lines, id: \.self) { line in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("•").foregroundStyle(Palette.faint)
                        Text(line)
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .font(.system(size: 12.5))
                }
            }
        }
    }
}
