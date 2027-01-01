import CoreGraphics

/// Aligns nearby paper edges in desktop coordinates.
enum PaperPlacement {
    static func snapped(_ frame: CGRect, beside neighbors: [CGRect]) -> CGRect {
        let distance: CGFloat = 10
        let nearby = neighbors.filter { $0.insetBy(dx: -distance, dy: -distance).intersects(frame) }
        let dx = closestOffset(
            from: [frame.minX, frame.maxX],
            to: nearby.flatMap { [$0.minX, $0.maxX] },
            within: distance
        )
        let dy = closestOffset(
            from: [frame.minY, frame.maxY],
            to: nearby.flatMap { [$0.minY, $0.maxY] },
            within: distance
        )
        return frame.offsetBy(dx: dx, dy: dy)
    }

    private static func closestOffset(from edges: [CGFloat], to targets: [CGFloat], within distance: CGFloat) -> CGFloat {
        var best: CGFloat?
        for edge in edges {
            for target in targets {
                let offset = target - edge
                if abs(offset) <= distance && abs(offset) < abs(best ?? .infinity) {
                    best = offset
                }
            }
        }
        return best ?? 0
    }
}
