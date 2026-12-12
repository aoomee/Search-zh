import SwiftUI

struct ShieldSettings: View {
    @ObservedObject private var shield = Shield.shared
    @ObservedObject private var custom = CustomFilters.shared
    @State private var site = ""
    @State private var listURL = ""
    @State private var draft = ""

    private var newSite: String? {
        Shield.normalizedHost(site).flatMap { shield.paused.contains($0) ? nil : $0 }
    }

    private var newList: URL? {
        CustomFilters.subscriptionURL(listURL).flatMap { custom.lists.contains($0.absoluteString) ? nil : $0 }
    }

    var body: some View {
        Rule()
        Line("已停用防护的网站", "包括子域名。已打开的页面重新载入后生效。") {
            HStack(spacing: 8) {
                TextField("网站", text: $site, prompt: Text(verbatim: "example.com"))
                    .frame(maxWidth: 145)
                    .onSubmit(addSite)
                Pill("添加", action: addSite)
                    .fixedSize(horizontal: true, vertical: false)
                    .disabled(newSite == nil)
            }
        }
        ForEach(shield.paused.sorted(), id: \.self) { host in
            Rule()
            Line(host) {
                Pill("移除") { shield.pause(host, false) }
                    .accessibilityLabel("从已停用防护的网站中移除 \(host)")
            }
        }
        Rule()
        Line("使用自定义过滤规则", "添加使用 uBlock Origin 或 Adblock Plus 语法的规则和过滤列表。") {
            Switch(on: Binding(get: { custom.enabled }, set: custom.setEnabled))
                .accessibilityLabel("使用自定义过滤规则")
        }
        if custom.enabled {
            customSettings
        }
    }

    private var customSettings: some View {
        Group {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("我的过滤规则").font(.system(size: 13)).foregroundStyle(Palette.ink)
                    Spacer()
                    Pill("存储") { custom.save(draft) }.disabled(draft == custom.myFilters)
                }
                TextEditor(text: $draft)
                    .font(.system(size: 12, design: .monospaced))
                    .frame(height: 100)
                    .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(Palette.hairline))
                    .accessibilityLabel("我的过滤规则")
                Text("每行输入一条规则。例外仅适用于自定义规则。要为某个网站完全关闭防护，请使用“已停用防护的网站”。")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .onAppear { draft = custom.myFilters }
            .onChange(of: custom.myFilters) { old, new in
                if draft == old { draft = new }
            }
            Rule()
            Line("过滤列表订阅", "添加 HTTPS 过滤列表网址。") {
                HStack(spacing: 8) {
                    TextField("过滤列表网址", text: $listURL, prompt: Text(verbatim: "https://example.com/filters.txt"))
                        .frame(maxWidth: 160)
                        .onSubmit(addList)
                    Pill("添加", action: addList)
                        .fixedSize(horizontal: true, vertical: false)
                        .disabled(newList == nil)
                }
            }
            ForEach(custom.lists, id: \.self) { list in
                Rule()
                Line(list, listStatus(list)) {
                    Pill("移除") { custom.remove(list) }
                        .accessibilityLabel("取消订阅 \(list)")
                }
            }
            Rule()
            Line("\(custom.ruleCount) 条规则，已跳过 \(custom.skippedCount) 条",
                 custom.trouble ?? (custom.refreshing ? "正在更新订阅…"
                    : (custom.compiling ? "正在准备过滤规则，可能需要几分钟…" : nil))) {
                Pill("立即更新") { custom.updateNow() }
                    .disabled(custom.lists.isEmpty || custom.refreshing)
            }
        }
    }

    private func addSite() {
        guard let host = newSite else { return }
        shield.pause(host, true)
        site = ""
    }

    private func addList() {
        guard let url = newList else { return }
        custom.add(url)
        listURL = ""
    }

    private func listStatus(_ list: String) -> String? {
        let date = custom.lastUpdated[list]?.formatted(date: .abbreviated, time: .shortened)
        if let trouble = custom.listTrouble[list] {
            if let date { return "\(trouble)。上次更新于 \(date)" }
            return trouble
        }
        return date.map { "上次更新于 \($0)" }
    }
}
