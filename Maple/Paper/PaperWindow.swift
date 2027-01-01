import AppKit
import SwiftUI

/// Uses a nonactivating NSPanel with native edge resizing and keyboard focus on the note face.
final class PaperWindow: NSPanel, NSWindowDelegate {
    let paper: PinnedPaper
    private weak var manager: PaperManager?
    private var isFittingCard = false

    override var canBecomeKey: Bool { paper.isShowingNote }
    override var canBecomeMain: Bool { false }

    init(paper: PinnedPaper, visibleFrame: CGRect, initialOffset: CGFloat, manager: PaperManager) {
        self.paper = paper
        self.manager = manager
        let initialScale = min(
            1,
            min(360, visibleFrame.width * 0.6) / max(1, paper.image.size.width),
            min(280, visibleFrame.height * 0.55) / max(1, paper.image.size.height)
        )
        paper.screenshotSize = CGSize(
            width: max(PinnedPaper.minimumWidth, paper.image.size.width * initialScale),
            height: max(PinnedPaper.minimumHeight, paper.image.size.height * initialScale)
        )
        let size = paper.windowSize
        let frame = CGRect(
            x: visibleFrame.midX - size.width / 2 + initialOffset,
            y: visibleFrame.midY - size.height / 2 - initialOffset,
            width: size.width,
            height: size.height
        )
        super.init(
            contentRect: frame,
            styleMask: [.titled, .closable, .resizable, .fullSizeContentView, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        title = String(localized: "Pin")
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        titlebarSeparatorStyle = .none
        standardWindowButton(.closeButton)?.isHidden = true
        standardWindowButton(.miniaturizeButton)?.isHidden = true
        standardWindowButton(.zoomButton)?.isHidden = true
        isFloatingPanel = true
        becomesKeyOnlyIfNeeded = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        backgroundColor = .clear
        isOpaque = false
        hasShadow = true
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        animationBehavior = .none
        let hostingView = NSHostingView(rootView: PaperCardView(paper: paper, window: self, manager: manager))
        hostingView.sizingOptions = []
        contentView = hostingView
        contentMinSize = CGSize(width: PinnedPaper.minimumWidth, height: PinnedPaper.minimumHeight)
        contentAspectRatio = size
        setFrame(frame, display: false)
        delegate = self
    }

    /// The image can be smaller than the minimum width of the controls.
    var imageFrame: CGRect {
        let size = paper.imageSize
        return CGRect(
            x: frame.midX - size.width / 2,
            y: frame.maxY - (paper.screenshotSize.height + size.height) / 2,
            width: size.width,
            height: size.height
        )
    }

    func flip(animated: Bool) {
        paper.isShowingNote.toggle()
        if paper.isShowingNote {
            makeKey()
        }
        fitCard(animated: animated)
        if !paper.isShowingNote, isKeyWindow {
            orderOut(nil)
            orderFrontRegardless()
        }
    }

    func fitCard(animated: Bool) {
        isFittingCard = true
        defer { isFittingCard = false }
        let size = paper.windowSize
        contentAspectRatio = size
        setFrame(
            CGRect(x: frame.minX, y: frame.maxY - size.height, width: size.width, height: size.height),
            display: true,
            animate: animated
        )
    }

    override func animationResizeTime(_ newFrame: NSRect) -> TimeInterval { 0.28 }

    func windowDidResize(_ notification: Notification) {
        guard !isFittingCard else { return }
        if paper.isShowingNote {
            let scale = frame.width / paper.screenshotSize.width
            paper.screenshotSize = CGSize(width: frame.width, height: paper.screenshotSize.height * scale)
        } else {
            paper.screenshotSize = frame.size
        }
    }

    func windowDidMove(_ notification: Notification) {
        guard !isFittingCard, !inLiveResize, let manager else { return }
        let snapped = manager.snappedFrame(for: self)
        if snapped.origin != frame.origin { setFrameOrigin(snapped.origin) }
    }

    func windowWillClose(_ notification: Notification) {
        manager?.remove(self)
    }
}
