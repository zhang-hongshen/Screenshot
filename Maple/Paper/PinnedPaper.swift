import AppKit
import Observation

/// The screenshot and editable state of one pinned paper.
@Observable
final class PinnedPaper {
    static let minimumWidth: CGFloat = 104
    static let minimumHeight: CGFloat = 44
    static let noteMinimumHeight: CGFloat = 122

    let image: NSImage
    var screenshotSize: CGSize
    var note = ""
    var opacity = 1.0
    var isShowingNote = false
    var isSelected = false

    init(image: NSImage) {
        self.image = image
        screenshotSize = image.size
    }

    var imageSize: CGSize {
        let scale = min(screenshotSize.width / image.size.width, screenshotSize.height / image.size.height)
        return CGSize(width: image.size.width * scale, height: image.size.height * scale)
    }

    var windowSize: CGSize {
        let height = isShowingNote ? max(Self.noteMinimumHeight, screenshotSize.height) : screenshotSize.height
        return CGSize(width: screenshotSize.width, height: height)
    }
}
