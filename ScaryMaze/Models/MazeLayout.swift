import CoreGraphics

struct MazeLayout {
    let grid: [[Bool]]   // true = wall
    let start: CGPoint   // grid-space position (center of starting cell)
    let end: CGPoint     // reserved for v2 win condition — unused in v1

    var rows: Int    { grid.count }
    var columns: Int { grid.first?.count ?? 0 }

    init(string: String, start: CGPoint, end: CGPoint) {
        let lines = string
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        grid = lines.map { $0.map { $0 == "#" } }
        self.start = start
        self.end = end
    }
}

// MARK: - Hardcoded levels

extension MazeLayout {
    // Two-cell-wide snake corridors — more forgiving on turns.
    static let level1 = MazeLayout(
        string: """
        ############
        #..........#
        #..........#
        ##########.#
        ##########.#
        #..........#
        #..........#
        #.##########
        #.##########
        #..........#
        #..........#
        ##########.#
        ##########.#
        #..........#
        #..........#
        #.##########
        #.##########
        #..........#
        #..........#
        ############
        """,
        start: CGPoint(x: 1.5, y: 1.5),
        end: CGPoint(x: 10.5, y: 18.5)
    )

    // One-cell-wide corridors — each turn is a single-cell gap, much harder.
    static let level2 = MazeLayout(
        string: """
        ############
        #..........#
        ##########.#
        #..........#
        #.##########
        #..........#
        ##########.#
        #..........#
        #.##########
        #..........#
        ##########.#
        #..........#
        #.##########
        #..........#
        ##########.#
        #..........#
        #.##########
        #..........#
        ##########.#
        ############
        """,
        start: CGPoint(x: 1.5, y: 1.5),
        end: CGPoint(x: 10.5, y: 18.5)
    )
}
