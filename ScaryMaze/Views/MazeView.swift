import SwiftUI

struct MazeView: View {
    let layout: MazeLayout
    let playerPosition: CGPoint  // grid-space coordinates
    let cellSize: CGFloat

    var body: some View {
        Canvas { context, _ in
            // Walls
            for row in 0..<layout.rows {
                for col in 0..<layout.columns {
                    guard layout.grid[row][col] else { continue }
                    let rect = CGRect(
                        x: CGFloat(col) * cellSize,
                        y: CGFloat(row) * cellSize,
                        width: cellSize,
                        height: cellSize
                    )
                    context.fill(Path(rect), with: .color(.white))
                }
            }

            // Player dot
            let cx = playerPosition.x * cellSize
            let cy = playerPosition.y * cellSize
            let r  = CollisionEngine.playerRadius * cellSize
            let dotRect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
            context.fill(Path(ellipseIn: dotRect), with: .color(.red))
        }
        .frame(
            width:  CGFloat(layout.columns) * cellSize,
            height: CGFloat(layout.rows)    * cellSize
        )
        .background(Color.black)
    }
}
