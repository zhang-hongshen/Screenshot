import AppKit
import CoreGraphics
import Observation
import PaperKit

/// Everything needed to render the markup later, taken at the moment the user exports.
struct MarkupSnapshot {
    let markup: PaperMarkup
    var editedImage: NSImage? = nil
}

/// The editable state of one screenshot: PaperKit markup and destructive brush edits with undo.
@MainActor
@Observable
final class MarkupDocument {
    let imageEdits = MarkupImageSession()
    var markup: PaperMarkup
    var contentVisibleFrame: CGRect
    let imageSize: CGSize

    init(imageSize: CGSize, markup: PaperMarkup? = nil) {
        let bounds = CGRect(origin: .zero, size: imageSize)
        self.imageSize = imageSize
        self.markup = markup ?? PaperMarkup(bounds: bounds)
        self.contentVisibleFrame = bounds
    }

    func snapshot() -> MarkupSnapshot {
        MarkupSnapshot(markup: markup, editedImage: imageEdits.acceptedImage)
    }
}

/// Converts between view points and image points while the canvas is zoomed or scrolled.
struct MarkupCoordinateMapper {
    let viewSize: CGSize
    let visibleContentFrame: CGRect

    private var scaleX: CGFloat {
        viewSize.width / max(1, visibleContentFrame.width)
    }

    private var scaleY: CGFloat {
        viewSize.height / max(1, visibleContentFrame.height)
    }

    func imagePoint(fromView point: CGPoint) -> CGPoint {
        CGPoint(
            x: visibleContentFrame.minX + point.x / max(0.0001, scaleX),
            y: visibleContentFrame.minY + point.y / max(0.0001, scaleY)
        )
    }
}
