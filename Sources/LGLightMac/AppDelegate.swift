import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSTextViewDelegate {
    let bluetooth = LightBluetoothManager()

    private var statusItem: NSStatusItem?
    private var popover: NSPopover?

    func applicationWillTerminate(_ notification: Notification) {
        bluetooth.persistUIStateForQuit()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem = item

        if let button = item.button {
            button.image = Self.loadMenuBarIcon()
            button.toolTip = "LG BLE Lighting Control"
            button.target = self
            button.action = #selector(statusItemClicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        let pop = NSPopover()
        pop.behavior = .transient
        pop.animates = true
        pop.contentSize = NSSize(width: 64, height: 274)
        let root = MenuBarPopoverView().environmentObject(bluetooth)
        let hosting = NSHostingController(rootView: root)
        hosting.view.focusRingType = .none
        pop.contentViewController = hosting
        popover = pop
    }

    @objc private func statusItemClicked(_ sender: Any?) {
        guard let event = NSApp.currentEvent else { return }

        let secondaryClick =
            event.type == .rightMouseUp
            || (event.type == .leftMouseUp && event.modifierFlags.contains(.control))

        if secondaryClick {
            popover?.performClose(nil)
            showContextMenu()
            return
        }

        togglePopover()
    }

    private func togglePopover() {
        guard let button = statusItem?.button, let popover else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    private func showContextMenu() {
        let menu = NSMenu()
        menu.addItem(makeConnectionStatusMenuItem())
        menu.addItem(NSMenuItem.separator())
        let about = NSMenuItem(
            title: L10n.Menu.about,
            action: #selector(showAbout(_:)),
            keyEquivalent: ""
        )
        about.target = self
        menu.addItem(about)
        let autoLaunch = NSMenuItem(
            title: L10n.Menu.openAtLogin,
            action: #selector(toggleLaunchAtLogin(_:)),
            keyEquivalent: ""
        )
        autoLaunch.target = self
        autoLaunch.state = Self.isLaunchAtLoginEnabled() ? .on : .off
        menu.addItem(autoLaunch)
        menu.addItem(NSMenuItem.separator())
        let quit = NSMenuItem(
            title: L10n.Menu.quit,
            action: #selector(quitApp(_:)),
            keyEquivalent: ""
        )
        quit.target = self
        menu.addItem(quit)

        if let button = statusItem?.button {
            menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.height), in: button)
        }
    }

    private static func isLaunchAtLoginEnabled() -> Bool {
        LaunchAtLoginController.isEnabled
    }

    @objc private func toggleLaunchAtLogin(_ sender: Any?) {
        do {
            try LaunchAtLoginController.setEnabled(!LaunchAtLoginController.isEnabled)
        } catch {
            let alert = NSAlert()
            alert.messageText = L10n.Alert.openAtLoginFailedTitle
            alert.informativeText = error.localizedDescription
            alert.alertStyle = .warning
            alert.runModal()
        }
    }

    /// 비활성 메뉴 항목은 시스템이 회색으로만 그리므로, 표준 라벨 색이 보이도록 커스텀 뷰를 씁니다.
    private func makeConnectionStatusMenuItem() -> NSMenuItem {
        let item = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        item.isEnabled = false

        let text = bluetooth.statusText
        let maxRowWidth: CGFloat = 288
        let padX: CGFloat = 13
        let padY: CGFloat = 5

        let field = NSTextField(wrappingLabelWithString: text)
        field.font = NSFont.menuFont(ofSize: NSFont.systemFontSize)
        field.textColor = NSColor.labelColor
        field.maximumNumberOfLines = 0
        field.isEditable = false
        field.isSelectable = true
        field.drawsBackground = false
        field.isBordered = false

        let targetWidth = maxRowWidth - padX * 2
        field.preferredMaxLayoutWidth = targetWidth
        field.frame = NSRect(x: padX, y: padY, width: targetWidth, height: 1)
        field.sizeToFit()

        let textHeight = field.frame.height
        let w = min(targetWidth + padX * 2, maxRowWidth)
        let h = textHeight + padY * 2
        let container = NSView(frame: NSRect(x: 0, y: 0, width: w, height: h))
        field.frame = NSRect(x: padX, y: padY, width: targetWidth, height: textHeight)
        container.addSubview(field)
        item.view = container
        return item
    }

    @objc private func showAbout(_ sender: Any?) {
        let alert = NSAlert()
        alert.messageText = "LG BLE Lighting Control"
        alert.alertStyle = .informational
        alert.icon = Self.loadAboutIcon()

        let centered = NSMutableParagraphStyle()
        centered.alignment = .center

        let introFont = NSFont.systemFont(ofSize: NSFont.smallSystemFontSize)
        let copyrightFont = NSFont.systemFont(ofSize: NSFont.systemFontSize)
        let linkURL = URL(string: "http://leesop.com")!

        let body = NSMutableAttributedString(
            string: L10n.About.intro,
            attributes: [
                .font: introFont,
                .paragraphStyle: centered,
                .foregroundColor: NSColor.secondaryLabelColor,
            ]
        )
        body.append(NSAttributedString(string: "(c) 2026 ", attributes: [
            .font: copyrightFont,
            .paragraphStyle: centered,
            .foregroundColor: NSColor.labelColor,
        ]))
        body.append(NSAttributedString(string: "leesop.com", attributes: [
            .link: linkURL,
            .font: copyrightFont,
            .paragraphStyle: centered,
            .underlineStyle: NSUnderlineStyle.single.rawValue,
        ]))

        let textView = NSTextView(frame: NSRect(x: 0, y: 0, width: 320, height: 96))
        textView.isEditable = false
        textView.isSelectable = true
        textView.drawsBackground = false
        textView.isHorizontallyResizable = false
        textView.isVerticallyResizable = false
        textView.textContainerInset = .zero
        textView.textContainer?.lineFragmentPadding = 0
        textView.textStorage?.setAttributedString(body)
        textView.linkTextAttributes = [
            .foregroundColor: NSColor.linkColor,
            .underlineStyle: NSUnderlineStyle.single.rawValue,
        ]
        textView.delegate = self

        alert.accessoryView = textView
        alert.runModal()
    }

    func textView(_ textView: NSTextView, clickedOnLink link: Any, at charIndex: Int) -> Bool {
        if let url = link as? URL {
            NSWorkspace.shared.open(url)
            return true
        }
        return false
    }

    @objc private func quitApp(_ sender: Any?) {
        bluetooth.persistUIStateForQuit()
        NSApplication.shared.terminate(nil)
    }

    private static func loadAboutIcon() -> NSImage? {
        if let url = Bundle.module.url(forResource: "app_icon", withExtension: "png"),
           let image = NSImage(contentsOf: url)
        {
            image.isTemplate = false
            image.size = NSSize(width: 64, height: 64)
            return image
        }
        guard let fallback = NSImage(systemSymbolName: "lightbulb.fill", accessibilityDescription: nil)
        else { return nil }
        fallback.isTemplate = true
        fallback.size = NSSize(width: 64, height: 64)
        return fallback
    }

    private static func loadMenuBarIcon() -> NSImage? {
        if let url = Bundle.module.url(forResource: "menu_bar_icon", withExtension: "png"),
           let image = NSImage(contentsOf: url)
        {
            image.isTemplate = false
            image.size = NSSize(width: 18, height: 18)
            return image
        }
        guard let fallback = NSImage(systemSymbolName: "lightbulb.fill", accessibilityDescription: L10n.Popover.powerA11y)
        else { return nil }
        fallback.isTemplate = true
        return fallback
    }
}
