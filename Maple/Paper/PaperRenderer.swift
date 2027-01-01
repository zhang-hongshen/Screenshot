import CoreGraphics

/// Composites the screenshots with desktop spacing and transparent gaps.
nonisolated enum PaperRenderer {
    /// A screenshot and its frame in AppKit desktop coordinates.
    struct Piece {
        let image: CGImage
        let frame: CGRect
        let opacity: CGFloat
    }

    /// The bitmap and its logical size for the pasteboard and PNG export.
    struct Result {
        let image: CGImage
        let pointSize: CGSize
    }

    @concurrent
    static func compose(_ pieces: [Piece], scale: CGFloat) async -> Result? {
        let bounds = pieces.reduce(CGRect.null) { $0.union($1.frame) }
        guard !bounds.isEmpty else { return nil }

        // A selection can span several displays. Bound the allocation while preserving its proportions.
        let pixelBudget: CGFloat = 24_000_000
        let maxSide: CGFloat = 32_768
        let density = min(
            scale,
            maxSide / max(bounds.width, bounds.height),
            (pixelBudget / (bounds.width * bounds.height)).squareRoot()
        )
        let width = max(1, Int((bounds.width * density).rounded(.up)))
        let height = max(1, Int((bounds.height * density).rounded(.up)))
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                data: nil,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: 0,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ) else { return nil }

        context.interpolationQuality = .high
        context.scaleBy(x: density, y: density)
        context.translateBy(x: -bounds.minX, y: -bounds.minY)
        for piece in pieces {
            context.saveGState()
            context.setAlpha(piece.opacity)
            context.draw(piece.image, in: piece.frame)
            context.restoreGState()
        }
        guard let image = context.makeImage() else { return nil }
        return Result(image: image, pointSize: bounds.size)
    }
}
