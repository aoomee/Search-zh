import AppKit
import QuartzCore
import WebKit

// An extension's popup, hosted in a borderless floating NSPanel:
// - Bypasses macOS 26's oversized NSPopover mask so extension UI corners are
//   never sliced off.
// - Waits for WebKit to finish painting at the final size (2x rAF) before
//   fading/scaling in, eliminating the stale 25x25 black-square flash.
// - Presents with macOS 26 native glass chrome + smooth top-anchored pop-in.

@available(macOS 15.4, *)
@MainActor
private final class PopupPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func cancelOperation(_ sender: Any?) {
        ExtensionPopup.shared.close()
    }
}

@available(macOS 15.4, *)
@MainActor
final class ExtensionPopup: NSObject, WKUIDelegate, WKNavigationDelegate, NSWindowDelegate {
    static let shared = ExtensionPopup()

    private var panel: PopupPanel?
    private var chrome: NSView?
    private var stage: NSView?
    private var web: WKWebView?
    private var page: PopupPage?
    private var measuring: Timer?
    private var localMonitor: Any?
    private var globalMonitor: Any?
    private weak var parentWindow: NSWindow?

    private(set) var extensionID: String?
    private weak var button: NSView?
    private var closedByButton: (id: String, at: Date)?

    private var anchorScreenRect: NSRect = .zero
    private var preferredEdge: NSRectEdge = .minY

    /// The popup's web view, while one is up — for the bench.
    var view: WKWebView? { web }
    var isUp: Bool { panel?.isVisible == true }

    /// Where the last popup was hung from, for the bench.
    private(set) var placement: [String: Any] = [:]

    /// Each extension's popup size, so the next opening starts there, after
    /// a relaunch too.
    static var lastSize: [String: NSSize] {
        get {
            let kept = Store.settings.dictionary(forKey: "extensionPopupSizes") as? [String: [Double]] ?? [:]
            return kept.compactMapValues { $0.count == 2 ? bounded(NSSize(width: $0[0], height: $0[1])) : nil }
        }
        set {
            Store.settings.set(newValue.mapValues { [Double($0.width), Double($0.height)] }, forKey: "extensionPopupSizes")
        }
    }
    /// A size within a popup's limits (25 × 25 to 800 × 600), or nil for
    /// one that isn't a number: what is kept, or measured, is never trusted
    /// to be one the popover may take.
    static func bounded(_ size: NSSize) -> NSSize? {
        guard size.width.isFinite, size.height.isFinite else { return nil }
        return NSSize(width: min(800, max(25, size.width.rounded(.up))), height: min(600, max(25, size.height.rounded(.up))))
    }

    /// Forgotten with its extension.
    static func forget(_ id: String) { lastSize[id] = nil }

    var drawn: [String: Any] {
        guard let stage else { return [:] }
        return ["size": [Double(stage.bounds.width), Double(stage.bounds.height)], "shown": shown]
    }

    private static let minStableWidth: CGFloat = 120
    private static let minStableHeight: CGFloat = 80
    private static let cornerRadius: CGFloat = 16
    private static let anchorGap: CGFloat = 6
    private static let screenMargin: CGFloat = 8

    private var shown = false
    private var revealing = false

    /// The window this extension's popup was opened from, while it is open.
    func browser(for id: String) -> Browser? { extensionID == id ? page?.browser : nil }

    /// The popup asking for the camera or microphone: asked on the card of
    /// the window in front, named as the extension and remembered for it,
    /// as for any of its pages (see Browser.askedForCapture) — never
    /// WebKit's own dialog, and never without asking.
    func webView(_ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin,
                 initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType,
                 decisionHandler: @escaping (WKPermissionDecision) -> Void) {
        guard let browser = Browsers.front else { return decisionHandler(.deny) }
        browser.askedForCapture(webView, origin: origin, frame: frame, type: type, decisionHandler: decisionHandler)
    }

    /// navigator.permissions for the camera or microphone: what was answered
    /// for the extension (Browser.extensionPermission, #2122).
    @objc(_webView:queryPermission:forOrigin:completionHandler:)
    func webView(_ webView: WKWebView, queryPermission name: String, forOrigin origin: WKSecurityOrigin,
                 completionHandler: @escaping (WKPermissionDecision) -> Void) {
        completionHandler(Browser.extensionPermission(name, origin: origin, in: webView))
    }

    /// Recording the screen from the popup: only Search's own call
    /// (ExtensionCapture), never the extension's on its own.
    @objc(_webView:requestDisplayCapturePermissionForOrigin:initiatedByFrame:withSystemAudio:decisionHandler:)
    func displayCapture(_ web: WKWebView, origin: WKSecurityOrigin, frame: WKFrameInfo, systemAudio: Bool,
                        decisionHandler: @escaping (Int) -> Void) {
        decisionHandler(ExtensionCapture.shared.displayDecision(for: web))
    }

    /// The popup as its extension's worker finds it in clients.matchAll().
    func client(of id: String) -> [String: Any]? {
        guard extensionID == id, let url = web?.url else { return nil }
        return ["id": "popup", "url": url.absoluteString, "visible": isUp, "focused": isUp && panel?.isKeyWindow == true]
    }

    func show(_ url: URL, for context: WKWebExtensionContext, from anchor: NSView?, in browser: Browser? = nil) {
        close(immediate: true)
        guard let configuration = context.webViewConfiguration else { return }
        ExtensionSandbox.attach(configuration, for: context)

        let targetBrowser = browser ?? anchor?.window.flatMap(Browsers.browser(for:))
        let hostWindow = anchor?.window
            ?? targetBrowser?.window
            ?? NSApp.mainWindow
            ?? NSApp.windows.first(where: { $0.isVisible && $0.canBecomeMain && $0.frame.minX > -10_000 })

        let initialSize = ExtensionPopup.lastSize[context.uniqueIdentifier].flatMap { size in
            size.width >= Self.minStableWidth && size.height >= Self.minStableHeight ? size : nil
        } ?? NSSize(width: 340, height: 260)

        if let anchor, let win = anchor.window {
            let inWindow = anchor.convert(anchor.bounds, to: nil)
            anchorScreenRect = win.convertToScreen(inWindow)
            preferredEdge = .minY
        } else if let win = hostWindow, let content = win.contentView {
            let bounds = content.bounds
            let flipped = content.isFlipped
            let prefs = (targetBrowser ?? Extensions.shared.browser)?.prefs
            let column = prefs?.sidebar == true
            let right = prefs?.sidePosition == .right
            let spot = column
                ? NSRect(x: right ? bounds.maxX - 24 : bounds.minX + 24,
                         y: flipped ? bounds.maxY - 24 : bounds.minY + 24, width: 1, height: 1)
                : NSRect(x: bounds.maxX - 60,
                         y: flipped ? bounds.minY + 40 : bounds.maxY - 40, width: 1, height: 1)
            anchorScreenRect = win.convertToScreen(content.convert(spot, to: nil))
            preferredEdge = column ? (right ? .minX : .maxX) : .minY
        } else {
            anchorScreenRect = NSRect(x: 400, y: 600, width: 24, height: 24)
            preferredEdge = .minY
        }

        // A popup can choose its layout just once, from its starting height.
        // Give it the full height Chrome allows while the narrow width
        // still lets preferred tell a fixed width from one that fills (#1726).
        let web = WKWebView(frame: NSRect(x: 0, y: 0, width: 25, height: 600), configuration: configuration)
        web.uiDelegate = self
        web.navigationDelegate = self
        web.load(URLRequest(url: url))

        // Outer macOS 26 glass / vibrancy chrome + clipped content stage.
        let container = NSView(frame: NSRect(origin: .zero, size: initialSize))
        container.wantsLayer = true
        if let layer = container.layer {
            layer.cornerRadius = ExtensionPopup.cornerRadius
            layer.cornerCurve = .continuous
            layer.masksToBounds = true
            layer.borderWidth = 0.5
            layer.borderColor = NSColor.labelColor.withAlphaComponent(0.14).cgColor
        }

        let backdrop: NSView
        if #available(macOS 26.0, *) {
            let glass = NSGlassEffectView(frame: container.bounds)
            glass.autoresizingMask = [.width, .height]
            glass.cornerRadius = ExtensionPopup.cornerRadius
            backdrop = glass
        } else {
            let effect = NSVisualEffectView(frame: container.bounds)
            effect.autoresizingMask = [.width, .height]
            effect.material = .popover
            effect.blendingMode = .behindWindow
            effect.state = .active
            backdrop = effect
        }
        container.addSubview(backdrop)

        let stage = NSView(frame: container.bounds)
        stage.autoresizingMask = [.width, .height]
        stage.wantsLayer = true
        if let layer = stage.layer {
            layer.cornerRadius = ExtensionPopup.cornerRadius
            layer.cornerCurve = .continuous
            layer.masksToBounds = true
            layer.backgroundColor = NSColor.white.cgColor
        }
        stage.addSubview(web)
        container.addSubview(stage)

        let frame = frameForSize(initialSize)
        let panel = PopupPanel(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .popUpMenu
        panel.collectionBehavior = [.transient, .ignoresCycle, .fullScreenAuxiliary]
        panel.isMovable = false
        panel.hidesOnDeactivate = true
        panel.contentView = container
        panel.delegate = self
        // Completely invisible until WebKit finishes painting at the full size.
        panel.alphaValue = 0

        self.panel = panel
        self.chrome = container
        self.stage = stage
        self.web = web
        self.parentWindow = hostWindow
        extensionID = context.uniqueIdentifier
        button = anchor != nil && Extensions.shared.isOwnButton(anchor, for: context.uniqueIdentifier) ? anchor : nil

        let page = PopupPage(web: web, browser: targetBrowser)
        self.page = page
        Extensions.shared.controller.didOpenTab(page)

        shown = false
        revealing = false
        placement = anchor.map(ExtensionPopup.describe) ?? ["from": "window"]

        hostWindow?.addChildWindow(panel, ordered: .above)
        panel.makeKeyAndOrderFront(nil)
        installDismissMonitors()

        // Fallback reveal in case an extension is genuinely tiny or slow.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self, weak panel] in
            guard let self, let panel, panel === self.panel, !self.shown, !self.revealing else { return }
            self.follow()
            self.measure(force: true)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self, weak panel] in
            guard let self, let panel, panel === self.panel, !self.shown, !self.revealing else { return }
            self.prepareAndReveal()
        }
    }

    private func frameForSize(_ size: NSSize) -> NSRect {
        let mid = NSPoint(x: anchorScreenRect.midX, y: anchorScreenRect.midY)
        let visible = NSScreen.screens.first(where: { $0.frame.contains(mid) })?.visibleFrame
            ?? parentWindow?.screen?.visibleFrame
            ?? NSScreen.main?.visibleFrame
            ?? NSRect(x: 0, y: 0, width: 1440, height: 900)

        let w = min(800, max(25, size.width))
        let h = min(600, max(25, size.height))
        let margin = ExtensionPopup.screenMargin
        let gap = ExtensionPopup.anchorGap

        var x: CGFloat
        var y: CGFloat

        switch preferredEdge {
        case .minX:
            x = anchorScreenRect.minX - gap - w
            y = anchorScreenRect.midY - h / 2
        case .maxX:
            x = anchorScreenRect.maxX + gap
            y = anchorScreenRect.midY - h / 2
        default:
            x = anchorScreenRect.midX - w / 2
            y = anchorScreenRect.minY - gap - h
            if y < visible.minY + margin {
                y = anchorScreenRect.maxY + gap
            }
        }

        x = min(max(x, visible.minX + margin), visible.maxX - margin - w)
        y = min(max(y, visible.minY + margin), visible.maxY - margin - h)
        return NSRect(x: x.rounded(), y: y.rounded(), width: w.rounded(.up), height: h.rounded(.up))
    }

    private func installDismissMonitors() {
        removeDismissMonitors()
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            guard let self, let panel = self.panel else { return event }
            if event.window === panel { return event }
            if let id = self.extensionID, let button = self.button, let win = button.window, event.window === win {
                let spot = button.convert(event.locationInWindow, from: nil)
                if button.bounds.contains(spot) {
                    self.closedByButton = (id, Date())
                }
            }
            self.close()
            return event
        }
        // A hidden probe is driven through the bench. Clicks in unrelated
        // applications on the same desktop don't belong to its test window.
        guard getenv("SEARCH_PROBE") == nil, let observedPanel = panel else { return }
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self, weak observedPanel] _ in
            Task { @MainActor in
                // A queued click must never close a replacement popup.
                guard let self, let observedPanel, observedPanel === self.panel else { return }
                self.close()
            }
        }
    }

    private func removeDismissMonitors() {
        if let localMonitor { NSEvent.removeMonitor(localMonitor) }
        if let globalMonitor { NSEvent.removeMonitor(globalMonitor) }
        localMonitor = nil
        globalMonitor = nil
    }

    static func describe(_ view: NSView) -> [String: Any] {
        guard let window = view.window, let content = window.contentView else { return ["from": "view", "inWindow": false] }
        let r = view.convert(view.bounds, to: nil)
        var alpha = view.alphaValue
        var up = view.superview
        while let v = up { alpha *= v.alphaValue; up = v.superview }
        return ["from": "view", "inWindow": true, "hidden": view.isHiddenOrHasHiddenAncestor, "alpha": Double(alpha),
                "rect": [Int(r.minX), Int(r.minY), Int(r.width), Int(r.height)],
                "content": [Int(content.bounds.width), Int(content.bounds.height)],
                "onWindow": content.convert(content.bounds, to: nil).intersects(r)]
    }

    /// Resizes WKWebView to the full stage while the panel is still invisible,
    /// waits for 2 animation frames so WebKit's GPU process finishes painting
    /// the full-size layout (preventing the 25x25 black-square flash), and then
    /// runs a smooth macOS 26 pop-in animation.
    private func prepareAndReveal() {
        guard !shown, !revealing, let panel, let stage, let web else { return }
        revealing = true

        // Resize WebKit while panel.alphaValue is still 0.
        web.frame = stage.bounds
        web.autoresizingMask = [.width, .height]
        stage.layoutSubtreeIfNeeded()
        panel.invalidateShadow()

        let finishReveal: @MainActor () -> Void = { [weak self, weak panel] in
            guard let self, let panel, panel === self.panel, !self.shown else { return }
            self.shown = true
            self.revealing = false
            self.animateIn(panel)
        }

        // Wait for 2 rAFs so WebKit commits a painted frame at the full size.
        Task { @MainActor in
            _ = try? await web.callAsyncJavaScript(
                "await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r))); return true;",
                arguments: [:],
                in: nil,
                contentWorld: .page
            )
            finishReveal()
        }

        // Safety cap so slow/suspended pages still appear promptly.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            finishReveal()
        }
    }

    private func animateIn(_ panel: PopupPanel) {
        guard let layer = chrome?.layer else {
            panel.alphaValue = 1
            return
        }
        if Motion.instant {
            panel.alphaValue = 1
            return
        }

        // Subtle macOS 26 pop-in: scale 0.96 -> 1.0 + translateY -6pt -> 0 + fade 0 -> 1.
        let bounds = layer.bounds
        let cx = bounds.midX
        let topY = bounds.maxY
        let start = CATransform3DConcat(
            CATransform3DMakeTranslation(-cx, -topY, 0),
            CATransform3DConcat(
                CATransform3DMakeScale(0.96, 0.96, 1),
                CATransform3DMakeTranslation(cx, topY + 4, 0)
            )
        )
        let timing = CAMediaTimingFunction(controlPoints: 0.22, 1.0, 0.36, 1.0)
        let duration = Motion.seconds(0.18)

        let anim = CABasicAnimation(keyPath: "transform")
        anim.fromValue = NSValue(caTransform3D: start)
        anim.toValue = NSValue(caTransform3D: CATransform3DIdentity)
        anim.duration = duration
        anim.timingFunction = timing
        layer.add(anim, forKey: "popupReveal")

        NSAnimationContext.runAnimationGroup { context in
            context.duration = duration
            context.timingFunction = timing
            panel.animator().alphaValue = 1
        }
    }

    private func follow() {
        measure()
        guard measuring == nil else { return }
        measuring = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.measure() }
        }
    }

    func close(immediate: Bool = false) {
        measuring?.invalidate()
        measuring = nil
        removeDismissMonitors()
        let closing = panel
        let parent = parentWindow
        let wasShown = shown
        forget()
        guard let closing else { return }

        if immediate || !wasShown || Motion.instant {
            parent?.removeChildWindow(closing)
            closing.orderOut(nil)
            closing.close()
        } else {
            NSAnimationContext.runAnimationGroup({ context in
                context.duration = Motion.seconds(0.11)
                context.timingFunction = CAMediaTimingFunction(name: .easeIn)
                closing.animator().alphaValue = 0
            }, completionHandler: {
                Task { @MainActor in
                    parent?.removeChildWindow(closing)
                    closing.orderOut(nil)
                    closing.close()
                }
            })
        }
    }

    private func forget() {
        if let page { Extensions.shared.controller.didCloseTab(page, windowIsClosing: false) }
        page = nil
        panel = nil
        chrome = nil
        stage = nil
        web = nil
        parentWindow = nil
        extensionID = nil
        button = nil
        shown = false
        revealing = false
    }

    func closes(_ id: String) -> Bool {
        defer { closedByButton = nil }
        if panel != nil, extensionID == id {
            close()
            return true
        }
        guard let closed = closedByButton, closed.id == id else { return false }
        return Date().timeIntervalSince(closed.at) < 1.5
    }

    // MARK: - Sizing (Chrome-compatible Blink auto-size)

    static let preferred = """
    () => {
      const d = document.documentElement, v = document.compatMode === "BackCompat" ? document.body : d;
      if (!v) return null;
      const m = window.__searchSizing || (window.__searchSizing = {});
      const saved = d.getAttribute("style");
      const back = () => saved === null ? d.removeAttribute("style") : d.setAttribute("style", saved);
      // The overflow the view takes: the root's, or the body's handed up.
      const root = getComputedStyle(d), body = document.body && getComputedStyle(document.body);
      const view = root.overflowX === "visible" && root.overflowY === "visible" && body ? body : root;
      const bar = innerWidth - v.clientWidth, barAcross = innerHeight - v.clientHeight;
      const across = view.overflowX === "scroll" ? barAcross : 0;
      let gutter = view.overflowY === "scroll" ? bar : 0;
      const box = d.getBoundingClientRect();
      // A width the page sets for itself shows as one the view doesn't
      // have, excluding its scrollbar; one equal to the view is either
      // filling it or the width it was given last time, remembered.
      let w;
      if (Math.abs(box.width - v.clientWidth) > 1) w = m.w = box.width;
      else if (m.w && Math.abs(m.w - v.clientWidth) <= 1) w = m.w;
      else {
        d.style.setProperty("width", "min-content", "important");
        const narrowest = d.getBoundingClientRect().width;
        back();
        w = narrowest >= 100 ? narrowest : Math.max(narrowest, d.scrollWidth);
      }
      const below = (root) => {
        let bottom = 0, n = 0;
        const walk = (el) => {
          for (const c of el.children) {
            if (++n > 3000) return;
            const s = getComputedStyle(c);
            if (s.display === "none") continue;
            const r = c.getBoundingClientRect();
            if (r.width > 0 && r.height > 0) bottom = Math.max(bottom, r.bottom);
            if (s.overflowY === "visible" && s.overflowX === "visible") walk(c);
          }
        };
        walk(root);
        return bottom + scrollY;
      };
      let width;
      const lay = () => {
        back();
        width = Math.min(800, Math.max(25, Math.ceil(w + gutter)));
        d.style.setProperty("width", (width - gutter) + "px", "important");
        // The height it names for itself, if it names one: one that is
        // not what its content spans. Equal to the view inside its scroll
        // bar, it either fills the view (100%) or
        // is the height it named last time, remembered. Its content's
        // height alone is never remembered: the popup, grown to it, kept
        // it when the content got shorter.
        const viewportHeight = v.clientHeight;
        let h = d.getBoundingClientRect().height;
        d.style.setProperty("height", "auto", "important");
        // Keep a minimum the page asks for. A percentage of the viewport
        // just fills the room given, so it doesn't set the popup's size.
        if (getComputedStyle(d).minHeight.includes("%")) d.style.setProperty("min-height", "0", "important");
        const content = d.getBoundingClientRect().height;
        if (Math.abs(h - content) <= 1) { m.h = 0; h = content; }
        else if (Math.abs(h - viewportHeight) > 1) m.h = h;
        else h = m.h && Math.abs(m.h - viewportHeight) <= 1 ? m.h : content;
        // What hangs out of the body below it (a list positioned under a
        // body of fixed height) counts too, as in Chrome's measure; not
        // what a box that scrolls or clips keeps inside it.
        if (document.body && v === d) h = Math.max(h, below(document.body));
        return h;
      };
      let h = lay();
      // Taller than the popup: it scrolls, and a scroll bar shown always
      // takes its room across.
      if (gutter !== bar && h + across > 600) { gutter = bar; h = lay(); }
      back();
      return [width, Math.min(600, Math.max(25, Math.ceil(h + across)))];
    }
    """

    /// The document is built — DOMContentLoaded, the moment Chrome sizes a
    /// popup, before the page's scripts look at the room they have (Proton
    /// Pass takes whatever size it finds then for good). WebKit tells a
    /// navigation delegate that has this method; the configuration
    /// extension pages share can't be given a script of our own.
    @objc(_webView:navigationDidFinishDocumentLoad:)
    func webView(_ webView: WKWebView, navigationDidFinishDocumentLoad navigation: WKNavigation?) {
        guard webView === web else { return }
        follow()
    }

    /// Where the popup is watched and measured: a world of Search's own,
    /// so nothing of it is the page's to see or to touch.
    static let world = WKContentWorld.world(name: "search-popup-size")

    /// Counts the page's changes, from the first call: its boxes' sizes
    /// (ResizeObserver on the root and the body), its nodes and attributes,
    /// and an image or a font loading. Then, if it changed since the last
    /// measure (or `force`), measures it (preferred) and gives up the
    /// records its own measuring left, so measuring isn't a change.
    static func watch(force: Bool) -> String {
        """
        (() => {
          const w = window.__searchWatch || (window.__searchWatch = { n: 1, seen: 0 });
          if (!w.mo) {
            const bump = () => { w.n++; };
            w.mo = new MutationObserver(bump);
            w.mo.observe(document, { subtree: true, childList: true, attributes: true, characterData: true });
            try {
              w.ro = new ResizeObserver(bump);
              w.ro.observe(document.documentElement);
              if (document.body) w.ro.observe(document.body);
            } catch (e) {}
            addEventListener("load", bump, true);
            try { document.fonts.addEventListener("loadingdone", bump); } catch (e) {}
          }
          if (w.ro && document.body && w.body !== document.body) { w.body = document.body; w.ro.observe(document.body); }
          if (!\(force) && w.seen === w.n) return null;
          w.seen = w.n;
          const size = (\(preferred))();
          w.mo.takeRecords();
          return size;
        })()
        """
    }

    private func measure(force: Bool = false) {
        guard let web else { return }
        web.evaluateJavaScript(Self.watch(force: force), in: nil, in: Self.world) { [weak self] result in
            MainActor.assumeIsolated {
                guard let self, web === self.web, self.panel != nil,
                      case .success(let value) = result, let pair = value as? [Double], pair.count == 2,
                      let size = Self.bounded(NSSize(width: pair[0], height: pair[1])) else { return }
                // An empty document can fill the width while its height is still
                // WebKit's 25-point minimum. A timeout reveals the current frame,
                // never the placeholder. Keep watching for real content.
                guard size.width >= Self.minStableWidth, size.height >= Self.minStableHeight else {
                    if force { self.prepareAndReveal() }
                    return
                }
                self.apply(size)
            }
        }
    }

    private func apply(_ target: NSSize) {
        guard let panel, let chrome, let stage else { return }
        let nextFrame = frameForSize(target)
        if abs(nextFrame.width - panel.frame.width) > 1 || abs(nextFrame.height - panel.frame.height) > 1 ||
           abs(nextFrame.origin.x - panel.frame.origin.x) > 1 || abs(nextFrame.origin.y - panel.frame.origin.y) > 1 {
            panel.setFrame(nextFrame, display: true, animate: false)
            chrome.frame = NSRect(origin: .zero, size: nextFrame.size)
            stage.frame = chrome.bounds
            if shown || revealing {
                web?.frame = stage.bounds
            }
            panel.invalidateShadow()
        }
        if let id = extensionID, Self.lastSize[id] != target {
            Self.lastSize[id] = target
        }
        prepareAndReveal()
    }

    /// How far the page reaches, as a function of "width" or "height":
    /// its own width if it names one wider than the view, else its
    /// narrowest (min-content — what is positioned off to the side doesn't
    /// count, as in Chrome's measure), else, for a page that only fills the
    /// view and has next to no width of its own, what its content spans.
    /// Height: all it spans.
    static let reach = """
    ((key) => {
      const d = document.documentElement, v = document.compatMode === "BackCompat" ? document.body : d;
      if (!v) return null;
      if (key === "height") return d.scrollHeight;
      const own = d.getBoundingClientRect().width, gutter = innerWidth - v.clientWidth;
      if (own > v.clientWidth + 1) return own + gutter;
      const saved = d.getAttribute("style");
      d.style.setProperty("width", "min-content", "important");
      const narrowest = d.getBoundingClientRect().width;
      saved === null ? d.removeAttribute("style") : d.setAttribute("style", saved);
      return (narrowest >= 100 ? narrowest : Math.max(narrowest, d.scrollWidth)) + gutter;
    })
    """

    func webViewDidClose(_ webView: WKWebView) { close() }

    /// Loaded: followed, and shown a moment later whatever it has, for a
    /// popup that really is next to nothing.
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard webView === web else { return }
        follow()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self, weak webView] in
            guard let self, let webView, webView === self.web, !self.shown else { return }
            self.measure(force: true)
        }
    }

    /// A link that asks for a new window becomes a tab, and the popup goes —
    /// the way it does in Chrome when you follow a link out of one.
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        leave(for: action.request.url)
        return nil
    }

    /// A link with target="_blank" (or a form aimed at a new window): in a
    /// view built from an extension's configuration WebKit asks for its
    /// policy and then never asks for the new view, so the click did
    /// nothing — Raindrop.io's Sign in (idea 972). It's taken here instead.
    /// window.open still comes through createWebViewWith above.
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard action.targetFrame == nil, webView === web else { return decisionHandler(.allow) }
        decisionHandler(.cancel)
        leave(for: action.request.url)
    }

    private func leave(for url: URL?) {
        // The same rule as tabs.create: never a file on this Mac, never javascript:.
        if let url, (try? Extensions.mayOpen(url)) != nil {
            Extensions.shared.browser?.open(url, foreground: true)
        }
        close()
    }

    func windowDidResignKey(_ notification: Notification) {
        guard (notification.object as? PopupPanel) === panel else { return }
        close()
    }
}

/// The popup page, as WebKit finds it: in the browser's window, but not
/// among its tabs — which is where Chrome puts a popup too.
@available(macOS 15.4, *)
@MainActor
final class PopupPage: NSObject, WKWebExtensionTab {
    weak var web: WKWebView?
    weak var browser: Browser?

    init(web: WKWebView, browser: Browser? = nil) {
        self.web = web
        self.browser = browser
    }

    func window(for context: WKWebExtensionContext) -> (any WKWebExtensionWindow)? {
        (browser ?? Extensions.shared.browser).map(Extensions.shared.window(of:))
    }
    func indexInWindow(for context: WKWebExtensionContext) -> Int { NSNotFound }
    func webView(for context: WKWebExtensionContext) -> WKWebView? { web }
    func title(for context: WKWebExtensionContext) -> String? { web?.title }
    func url(for context: WKWebExtensionContext) -> URL? { web?.url }
    func isLoadingComplete(for context: WKWebExtensionContext) -> Bool { !(web?.isLoading ?? false) }
    func isSelected(for context: WKWebExtensionContext) -> Bool { false }
    func close(for context: WKWebExtensionContext) async throws { ExtensionPopup.shared.close() }
}
