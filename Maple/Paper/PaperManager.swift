import AppKit
import Observation

/// Owns the floating panels and combines the selected screenshot faces in desktop order.
@Observable
final class PaperManager {
    static let shared = PaperManager()

    private var windows: [PaperWindow] = []
    private(set) var isCombining = false

    var selectedCount: Int { windows.filter(\.paper.isSelected).count }

    func pin(_ image: NSImage, on screen: NSScreen? = nil) {
        let pointerScreen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) }
        guard let screen = screen ?? pointerScreen ?? NSScreen.main,
              image.size.width > 0, image.size.height > 0 else { return }
        let offset = CGFloat(windows.count % 6) * 22
        let window = PaperWindow(
            paper: PinnedPaper(image: image),
            visibleFrame: screen.visibleFrame,
            initialOffset: offset,
            manager: self
        )
        windows.append(window)
        window.orderFrontRegardless()
    }

    func remove(_ window: PaperWindow) {
        windows.removeAll { $0 === window }
    }

    func snappedFrame(for window: PaperWindow) -> CGRect {
        let nearbyFrames = windows.filter { $0 !== window && $0.isVisible }.map(\.frame)
        return PaperPlacement.snapped(window.frame, beside: nearbyFrames)
    }

    func combine(saving: Bool) async {
        guard !isCombining else { return }
        let selected = windowsInDrawingOrder().filter(\.paper.isSelected)
        guard selected.count > 1 else { return }

        let pieces = selected.compactMap { window -> PaperRenderer.Piece? in
            let paper = window.paper
            guard let image = paper.image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }
            return PaperRenderer.Piece(
                image: image,
                frame: window.imageFrame,
                opacity: paper.opacity
            )
        }
        guard pieces.count == selected.count else {
            NSSound.beep()
            return
        }

        isCombining = true
        defer { isCombining = false }
        let scale = selected.map(\.backingScaleFactor).max() ?? 1
        guard let result = await PaperRenderer.compose(pieces, scale: scale) else {
            NSSound.beep()
            return
        }
        let image = NSImage(cgImage: result.image, size: result.pointSize)
        if saving {
            ImageExportService.shared.save(image)
        } else {
            ImageExportService.shared.copy(image)
        }
    }

    private func windowsInDrawingOrder() -> [PaperWindow] {
        let windowInfo = CGWindowListCopyWindowInfo(
            [.optionOnScreenOnly, .excludeDesktopElements],
            kCGNullWindowID
        ) as? [[String: Any]] ?? []
        var ordered: [PaperWindow] = []
        for info in windowInfo.reversed() {
            guard let number = info[kCGWindowNumber as String] as? Int,
                  let window = windows.first(where: { $0.windowNumber == number }) else { continue }
            ordered.append(window)
        }
        return windows.filter { window in !ordered.contains { $0 === window } } + ordered
    }
}
