import CoreGraphics

struct CollisionEngine {
    let layout: MazeLayout

    // Player radius in grid-space units. Must match the visual radius in MazeView.
    static let playerRadius: CGFloat = 0.35

    func isWall(at point: CGPoint) -> Bool {
        let col = Int(floor(point.x))
        let row = Int(floor(point.y))
        guard row >= 0, row < layout.rows, col >= 0, col < layout.columns else {
            return true  // out of bounds counts as a wall
        }
        return layout.grid[row][col]
    }

    // Checks whether the circle (radius playerRadius) centered at `position` overlaps any wall.
    func circleHitsWall(at position: CGPoint) -> Bool {
        let r = Self.playerRadius
        // Sample 9 points: center + 4 cardinal + 4 diagonal edges of the bounding circle.
        let d = r * 0.707  // sin/cos 45°
        let offsets: [(CGFloat, CGFloat)] = [
            (0, 0),
            (r, 0), (-r, 0), (0, r), (0, -r),
            (d, d), (-d, d), (d, -d), (-d, -d),
        ]
        for (dx, dy) in offsets {
            if isWall(at: CGPoint(x: position.x + dx, y: position.y + dy)) { return true }
        }
        return false
    }

    // Sweeps the circle from `from` to `to`, sampling every 0.1 grid units.
    // Returns true if any sample point collides with a wall.
    func hasCollision(from: CGPoint, to: CGPoint) -> Bool {
        let dx = to.x - from.x
        let dy = to.y - from.y
        let distance = sqrt(dx * dx + dy * dy)
        let steps = max(Int(distance / 0.1), 1)
        for i in 0...steps {
            let t = CGFloat(i) / CGFloat(steps)
            let sample = CGPoint(x: from.x + dx * t, y: from.y + dy * t)
            if circleHitsWall(at: sample) { return true }
        }
        return false
    }
}
