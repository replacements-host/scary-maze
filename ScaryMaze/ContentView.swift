import SwiftUI

struct ContentView: View {
    @State private var gameState: GameState = .idle
    @State private var playerPosition: CGPoint = .zero
    @State private var currentLevelIndex: Int = 0

    // Track gesture baseline so the dot moves relative to where the drag started.
    @State private var dragBaseGridPosition: CGPoint = .zero
    @State private var lastDragStartLocation: CGPoint = CGPoint(x: -9999, y: -9999)

    // Stored in @State so they're created once per app lifecycle, not per render.
    @State private var audioManager = AudioManager()
    @State private var hapticsManager = HapticsManager()

    private let levels = [MazeLayout.level1, MazeLayout.level2]
    private var currentLayout: MazeLayout { levels[currentLevelIndex] }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            switch gameState {
            case .idle:
                StartOverlay { startGame() }

            case .playing:
                GeometryReader { geo in
                    let cs = cellSize(for: geo)
                    let origin = mazeOrigin(for: geo, cellSize: cs)

                    MazeView(
                        layout: currentLayout,
                        playerPosition: playerPosition,
                        cellSize: cs
                    )
                    .offset(x: origin.x, y: origin.y)

                    // Full-screen gesture capture — the player drags anywhere on screen.
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    handleDrag(value: value, origin: origin, cellSize: cs)
                                }
                        )
                }

            case .caught:
                JumpscareView { restartGame() }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { audioManager.prepare() }
    }

    // MARK: - Layout helpers

    private func cellSize(for geo: GeometryProxy) -> CGFloat {
        min(
            geo.size.width  / CGFloat(currentLayout.columns),
            geo.size.height / CGFloat(currentLayout.rows)
        )
    }

    private func mazeOrigin(for geo: GeometryProxy, cellSize cs: CGFloat) -> CGPoint {
        CGPoint(
            x: (geo.size.width  - CGFloat(currentLayout.columns) * cs) / 2,
            y: (geo.size.height - CGFloat(currentLayout.rows)    * cs) / 2
        )
    }

    // MARK: - Drag handling

    private func handleDrag(value: DragGesture.Value, origin: CGPoint, cellSize cs: CGFloat) {
        guard gameState == .playing else { return }

        // Detect the start of a new gesture and snapshot the current grid position.
        if value.startLocation != lastDragStartLocation {
            lastDragStartLocation = value.startLocation
            dragBaseGridPosition = playerPosition
        }

        let newGrid = CGPoint(
            x: dragBaseGridPosition.x + value.translation.width  / cs,
            y: dragBaseGridPosition.y + value.translation.height / cs
        )

        let engine = CollisionEngine(layout: currentLayout)
        if engine.hasCollision(from: playerPosition, to: newGrid) {
            triggerCaught()
        } else {
            playerPosition = newGrid
        }
    }

    // MARK: - State transitions

    private func startGame() {
        currentLevelIndex = 0
        playerPosition = currentLayout.start
        gameState = .playing
    }

    private func restartGame() {
        // Alternate levels on each restart so repeat players get a harder maze.
        currentLevelIndex = (currentLevelIndex + 1) % levels.count
        playerPosition = levels[currentLevelIndex].start
        gameState = .playing
    }

    private func triggerCaught() {
        gameState = .caught
        audioManager.playScare()
        hapticsManager.triggerScare()
    }
}
