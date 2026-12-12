import SwiftUI

/// Settings › Passwords: the switch for the Mac's Passwords app, and, once
/// on, the pairing — Connect…, the code your Mac shows typed in here, and
/// Disconnect. The code is typed into Search, never into a page.
struct ApplePasswordsCard: View {
    @ObservedObject var prefs: Preferences
    /// Under Settings' own row for the switch: only the pairing, once on.
    var bare = false
    @ObservedObject private var apple = ApplePasswords.shared
    @State private var code = ""
    @FocusState private var typing: Bool
    private static let fillPrompt = "在“密码”设置中开启“填充登录信息”即可查看 Apple 密码建议。"

    var body: some View {
        Group {
            if bare {
                if prefs.applePasswords {
                    Rule()
                    pairing
                }
            } else {
                Card {
                    Line("使用 Apple“密码” App 中的密码",
                         "开启“填充登录信息”后显示账号和验证码。此集成为非官方实现，Search 以 Apple 的 Chrome 扩展身份连接其辅助程序。无痕标签页中停用此功能。") {
                        Switch(on: $prefs.applePasswords)
                    }
                    if prefs.applePasswords {
                        Rule()
                        pairing
                    }
                }
            }
        }
        .onChange(of: apple.state) { _, state in
            code = ""
            if state == .code { typing = true }
        }
    }

    @ViewBuilder private var pairing: some View {
        switch apple.state {
        case .idle, .starting:
            // One row for both, its button kept and only greyed while
            // starting: a start that fails at once leaves it as it was (idea 781).
            if apple.refused {
                Line(apple.trouble ?? "未连接", "Search 启动 Apple 密码辅助程序时，macOS 会立即将其停止。iCloud 密码扩展也需要此辅助程序。") { EmptyView() }
            } else {
                let timing = prefs.appleStaysConnected ? "只需验证一次，重启 Mac 后需重新验证" : "每次启动 Search 时验证一次"
                let suggestions = prefs.fillsPasswords
                    ? "首次需要使用账号时，也可在登录框下方连接。"
                    : Self.fillPrompt
                Line(ApplePasswords.title(state: apple.state, trouble: apple.trouble, connecting: apple.connecting),
                     "请在此输入 Mac 显示的验证码。\(timing)。\(suggestions)") {
                    Pill("连接…") { Task { await apple.connect() } }
                        .disabled(apple.state == .starting)
                }
            }
        case .code, .checking:
            Line("输入 Mac 显示的验证码", apple.state == .checking ? "正在检查…" : "来自“密码”窗口的六位数字") {
                Pill("取消") { apple.disconnect() }
            }
            PairingCodeField(code: $code, checking: apple.state == .checking, focus: $typing, send: send)
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
        case .paired:
            if apple.keptFromNextConnect {
                // Stay connected turned on after this pairing was made: it
                // still ends with Search, so the row says so, and offers the
                // one way to keep it (reported by email, 8 Dec).
                Line("已连接", Self.connectedDetail(kept: false, fromNextConnect: true, fillsPasswords: prefs.fillsPasswords)) {
                    HStack(spacing: 6) {
                        Pill("重新连接") { Task { await apple.reconnect() } }
                        Pill("断开连接") { apple.disconnect() }
                    }
                }
            } else {
                Line("已连接", Self.connectedDetail(kept: apple.kept && prefs.appleStaysConnected, fillsPasswords: prefs.fillsPasswords)) {
                    Pill("断开连接") { apple.disconnect() }
                }
            }
        }
    }

    static func connectedDetail(kept: Bool, fromNextConnect: Bool = false, fillsPasswords: Bool) -> String {
        let duration = kept ? "保持连接，直至你断开连接或重启 Mac"
            : fromNextConnect
            ? "连接将在退出 Search 时断开。此连接建立于开启“保持连接”之前，请使用新验证码重新连接一次，以便退出后保持连接"
            : "保持连接，直至退出 Search"
        let suggestions = fillsPasswords
            ? "账号会显示在登录框下方，并标注“Apple 密码”。填充前，macOS 可能会要求使用触控 ID。"
            : fillPrompt
        return "\(duration). \(suggestions)"
    }

    private func send() {
        guard code.count == 6, apple.state == .code else { return }
        let typed = code
        code = ""
        Task { await apple.enter(typed) }
    }
}

/// Connect Apple Passwords, from under a sign-in box: a small card of
/// Search's own where the list was, that takes the code your Mac shows and
/// goes once paired, the caret back in the box. Six digits are sent as soon
/// as they are typed. Esc or Cancel stops the helper, its window with it.
struct ApplePairingCard: View {
    @ObservedObject var browser: Browser
    @ObservedObject var apple: ApplePasswords
    let pairing: Browser.ApplePairing
    /// Where the card is, from its host's top-left: the host takes a click
    /// only there (PairingHost.card).
    var onFrame: ((CGRect) -> Void)? = nil
    @State private var code = ""
    @FocusState private var typing: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "key.icloud")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Palette.ink)
                    .frame(width: 22, height: 22)
                    .background(Palette.wash, in: Capsule(style: .continuous))
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 12.5))
                        .foregroundStyle(Palette.ink)
                    Text(detail)
                        .font(.system(size: 10.5))
                        .foregroundStyle(Palette.muted)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            if apple.state == .code || apple.state == .checking {
                // Under the words, not the icon, as the Passwords window
                // sets its code under its own.
                PairingCodeField(code: $code, checking: apple.state == .checking, focus: $typing, send: send)
                    .padding(.leading, 30)
            }
            HStack(spacing: 8) {
                Spacer(minLength: 0)
                Pill("取消") { browser.endApplePairing(paired: false) }
                if !apple.refused, apple.state == .idle {
                    Pill("重试", filled: true) { Task { await apple.connect() } }
                }
            }
        }
        .padding(10)
        .frame(width: max(240, min(360, pairing.spot.width)), alignment: .leading)
        .background(Palette.ground, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Palette.hairline, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.14), radius: 22, y: 8)
        // Measured inside the offset, so where it is drawn, not laid out:
        // measured after it, the host took clicks at the page's corner and
        // a click on the card went to the page.
        .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .named(FromTopLeft<ApplePairingCard>.space)) }) { onFrame?($0) }
        .offset(x: pairing.spot.minX, y: pairing.spot.maxY + 6)
        .onExitCommand { browser.endApplePairing(paired: false) }
        .onAppear { if apple.state == .code { typing = true } }
        .onChange(of: apple.state) { _, state in
            code = ""
            if state == .code { typing = true }
        }
    }

    private var title: String {
        switch apple.state {
        case .idle: return apple.trouble ?? "未连接"
        case .starting: return apple.connecting ? "正在连接 Apple 密码…" : apple.trouble ?? "正在连接 Apple 密码…"
        case .code: return "输入 Mac 显示的验证码"
        case .checking: return "正在检查…"
        case .paired: return "已连接"
        }
    }

    private var detail: String {
        switch apple.state {
        case .starting: return "你的 Mac 稍后会显示一个六位验证码"
        case .code, .checking: return "输入“密码”窗口中显示的六位验证码。每次启动 Search 只需验证一次。"
        default: return "Apple 密码"
        }
    }

    private func send() {
        guard code.count == 6, apple.state == .code else { return }
        let typed = code
        code = ""
        Task { await apple.enter(typed) }
    }
}

/// The box the six-digit code goes in: as wide as the words above it, the
/// digits large and in two threes, as the Passwords window shows them, so
/// what is typed reads against what is shown at a glance. The digits are
/// drawn here, the places still to fill as faint zeros, with no caret; a
/// field nobody sees takes the keys, so only digits ever land and a click
/// anywhere on the box gives it the keys again. The sixth digit sends, a
/// moment after it shows.
struct PairingCodeField: View {
    @Binding var code: String
    var checking: Bool
    var focus: FocusState<Bool>.Binding
    var send: () -> Void
    /// What the unseen field holds: put back to the digits at once, so a
    /// letter never stays in it to be deleted later.
    @State private var typed = ""

    var body: some View {
        ZStack {
            TextField("", text: $typed)
                .textFieldStyle(.plain)
                .focused(focus)
                .disabled(checking)
                .onSubmit(send)
                .opacity(0)
                .accessibilityHidden(true)
            shown
                .font(.system(size: 24, design: .monospaced))
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 7)
        .background(Palette.wash, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            // With no caret, the edge says the box has the keys.
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(Color.accentColor.opacity(focus.wrappedValue && !checking ? 0.7 : 0), lineWidth: 1.5)
        )
        .opacity(checking ? 0.6 : 1)
        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .onTapGesture { if !checking { focus.wrappedValue = true } }
        .accessibilityElement()
        .accessibilityLabel("验证码")
        .accessibilityValue(code.isEmpty ? "空" : code.map(String.init).joined(separator: " "))
        .onChange(of: typed) { _, now in
            let digits = String(now.filter { $0.isASCII && $0.isNumber }.prefix(6))
            if digits != now { typed = digits }
            if digits != code { code = digits }
        }
        .onChange(of: code) { _, digits in
            if typed != digits { typed = digits }
        }
        // The sixth digit is seen before the card goes: sent 200ms after it,
        // and not at all if it is taken back meanwhile (the task is
        // cancelled as the code changes).
        .task(id: code) {
            guard code.count == 6 else { return }
            try? await Task.sleep(for: .milliseconds(200))
            if !Task.isCancelled, code.count == 6 { send() }
        }
    }

    /// The typed digits in ink, the rest as faint zeros, a space after the third.
    private var shown: Text {
        let all = Array(code.prefix(6)) + Array(repeating: Character("0"), count: max(0, 6 - code.count))
        var ink = Text(""), faint = Text("")
        for (at, digit) in all.enumerated() {
            let piece = at == 3 ? " \(digit)" : String(digit)
            if at < code.count { ink = ink + Text(piece) } else { faint = faint + Text(piece) }
        }
        return ink.foregroundColor(Palette.ink) + faint.foregroundColor(Palette.faint)
    }
}
