import AppKit
import KeyboardShortcuts
import SwiftUI

/// The app lives in the menu bar: no Dock icon, just a menu, global shortcuts,
/// the Settings window and the markup editor window.
@main
struct ScreenshotApp: App {
    private let appUpdates = AppUpdates()
    @State private var settingsPresentation = SettingsWindowPresentation()
    @Environment(\.openSettings) private var openSettings
    @Environment(\.openWindow) private var openWindow

    init() {
        NSApplication.shared.setActivationPolicy(.accessory)
        KeyboardShortcuts.onKeyUp(for: .capture) {
            CaptureManager.shared.start()
        }
        KeyboardShortcuts.onKeyUp(for: .scrollingCapture) {
            ScrollCaptureManager.shared.start()
        }
    }

    var body: some Scene {
        MenuBarExtra("Screenshot", image: "MenuBarIcon") {
            Button("Capture") {
                CaptureManager.shared.start()
            }
            .globalKeyboardShortcut(.capture)

            Button("Scrolling Capture") {
                ScrollCaptureManager.shared.start()
            }
            .globalKeyboardShortcut(.scrollingCapture)

            Button("Open Latest Capture") {
                openWindow(id: "markup-editor")
            }
            .disabled(CaptureResultManager.shared.latestImage == nil)

            Divider()

            Button("Settings") {
                settingsPresentation.open(using: openSettings)
            }
            .keyboardShortcut(",", modifiers: .command)

            AppUpdateMenu(updates: appUpdates)

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        }

        Settings {
            SettingsView()
                .background(SettingsWindowPresentation.WindowReader(presentation: settingsPresentation))
        }

        WindowGroup("Screenshot", id: "markup-editor") {
            if let image = CaptureResultManager.shared.latestImage {
                MarkupEditorView(image: image)
                    // A new screenshot gets a new editor with its own markup.
                    .id(ObjectIdentifier(image))
                    .frame(minWidth: 820, minHeight: 460)
            }
        }
        .windowResizability(.contentMinSize)

        WindowGroup("Combine Screenshots", id: "collage") {
            let images = CaptureResultManager.shared.previewImages
            if images.count >= 2 {
                CollageEditorView(images: images)
                    // Screenshots added or closed in the preview start a fresh arrangement.
                    .id(images.map(ObjectIdentifier.init))
                    .frame(minWidth: 640, minHeight: 480)
            }
        }
        .windowResizability(.contentMinSize)
    }
}

@MainActor
final class SettingsWindowPresentation {
    private weak var window: NSWindow?
    private var needsForeground = false

    func open(using action: OpenSettingsAction) {
        needsForeground = true
        action()
        bringWindowForward()
    }

    private func bringWindowForward() {
        guard needsForeground, window != nil else { return }

        // Let the menu dismiss and SwiftUI finish presenting the window.
        Task { @MainActor in
            guard needsForeground, let window else { return }
            needsForeground = false
            NSApp.activate()
            if window.isMiniaturized {
                window.deminiaturize(nil)
            }
            window.makeKeyAndOrderFront(nil)
        }
    }

    struct WindowReader: NSViewRepresentable {
        let presentation: SettingsWindowPresentation

        func makeNSView(context: Context) -> WindowView {
            WindowView(presentation: presentation)
        }

        func updateNSView(_ nsView: WindowView, context: Context) {}
    }

    final class WindowView: NSView {
        private weak var presentation: SettingsWindowPresentation?

        init(presentation: SettingsWindowPresentation) {
            self.presentation = presentation
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) is unavailable")
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window else { return }
            presentation?.window = window
            presentation?.bringWindowForward()
        }
    }
}
