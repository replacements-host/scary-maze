# Scary Maze

A minimal iOS jumpscare maze game. The player navigates a dot through a winding corridor; touching a wall triggers a full-screen jumpscare (image + sound + haptic). No win state — the maze narrows until wall contact is nearly unavoidable.

**Target:** iOS 17.0+, iPhone only, SwiftUI, no third-party dependencies.

---

## Getting started (build machine setup)

> You need **macOS 14 Sonoma or later** and **Xcode 16+**. The machine this was authored on runs macOS 12 and cannot build iOS apps for App Store submission.

```bash
git clone <this repo>
cd scary-maze

# Edit project.yml first — replace "com.YOURDOMAIN" with your real reverse-domain.
# Then generate the Xcode project:
./setup.sh
```

`setup.sh` installs [xcodegen](https://github.com/yonaskolb/XcodeGen) via Homebrew if needed, then runs `xcodegen generate` to produce `ScaryMaze.xcodeproj`. Open that in Xcode.

### Before the first build

| What | Where | Notes |
|---|---|---|
| Bundle ID + Team | Xcode → Signing & Capabilities | Required for device/submission |
| Scare image | `ScaryMaze/Resources/Assets.xcassets/scare_image.imageset/` | Drop in a PNG, then update `Contents.json` with the filename. Re-run `./setup.sh` if Xcode doesn't pick it up. |
| Scare sound | `ScaryMaze/Resources/scare_sound.caf` | Must be `.caf` format for zero-latency playback. Convert from MP3/WAV with: `afconvert -f caff -d LEI16 input.wav scare_sound.caf`. After adding, re-run `./setup.sh` or drag into Xcode. |
| App icon | `ScaryMaze/Resources/Assets.xcassets/AppIcon.appiconset/` | 1024×1024 PNG. Update `Contents.json` with the filename. |

> **Audio category:** `AudioManager` sets the AVAudioSession category to `.playback`, which **bypasses the iPhone mute switch**. This is intentional — a silent scare undermines the effect. The start screen already prompts "Turn your volume up." If you prefer to respect mute, change the category to `.ambient` in `AudioManager.swift:prepare()`.

---

## File structure

```
scary-maze/
  project.yml                     xcodegen config — edit Bundle ID here
  setup.sh                        one-time project generation script
  ScaryMaze/
    ScaryMazeApp.swift            app entry point
    ContentView.swift             root view; owns game state machine + drag handling
    Info.plist                    orientation lock, dark mode, launch screen
    PrivacyInfo.xcprivacy         Apple-required privacy manifest (no data collected)
    Models/
      GameState.swift             enum: idle / playing / caught
      MazeLayout.swift            static grid definitions for both levels
    Views/
      MazeView.swift              SwiftUI Canvas rendering walls + player dot
      JumpscareView.swift         full-screen scare overlay + restart button
      StartOverlay.swift          title screen
    Engine/
      CollisionEngine.swift       circle-vs-grid wall detection
      HapticsManager.swift        wraps UINotificationFeedbackGenerator
      AudioManager.swift          preloads + plays scare_sound.caf
    Resources/
      Assets.xcassets/            app icon + scare image imagesets
      scare_sound.caf             ← you must add this (see above)
```

---

## How it works

### Game loop

`ContentView` owns a `GameState` enum (`idle → playing → caught`). A `DragGesture(minimumDistance: 0)` on the full screen captures finger movement. On each `.onChanged` event the drag translation (in points) is divided by `cellSize` to get a delta in grid-space, then added to the snapshot grid position taken at gesture start. This gives 1:1 relative movement with no physics.

### Coordinate system

- Grid space: `(col, row)` where `(0,0)` is the top-left of cell (0,0). Walls occupy integer-aligned cells; a position like `(1.5, 1.5)` is the center of cell `(col=1, row=1)`.
- Screen space: `gridPoint * cellSize`. `cellSize` is computed dynamically as `min(screenWidth/cols, screenHeight/rows)` so the maze fills the screen on any iPhone.
- The maze is always centered in the safe area.

### Collision detection

`CollisionEngine.hasCollision(from:to:)` sweeps the player's circular hitbox (radius = 0.35 grid units, matching the rendered dot) from the previous position to the proposed new position, sampling every 0.1 grid units. At each sample it checks 9 points around the circle perimeter. This catches fast diagonal flicks that would skip over a single-cell wall.

### Audio latency

`AudioManager.prepare()` is called at `onAppear`. It initializes `AVAudioPlayer` and calls `prepareToPlay()` so the buffer is ready. `playScare()` just resets `currentTime` to 0 and calls `play()` — no file I/O at trigger time, so audio fires in the same frame as the visual state change.

### Maze layouts

Two snake-shaped mazes hardcoded as string literals in `MazeLayout.swift`. `#` = wall, `.` = path. Level 1 has 2-cell-wide corridors (more forgiving); Level 2 has 1-cell-wide corridors (tight turns). The game alternates levels on each restart. To add or edit mazes, update the string literals — no other code changes needed.

---

## Debugging common problems

**Jumpscare fires immediately at game start**
The player's start position (`MazeLayout.start`) is landing inside a wall cell. Check that the `start` CGPoint in `MazeLayout.swift` corresponds to a `.` cell in the grid string (remember: grid is 0-indexed, start is `(1.5, 1.5)` = center of col 1 / row 1).

**Wall contact isn't detected on fast swipes**
The sampling interval in `CollisionEngine.hasCollision` is 0.1 grid units. If players are still skipping through walls, lower this to 0.05 (more samples per sweep, negligible perf cost at 60Hz).

**Player dot clips visually into walls without triggering collision**
`CollisionEngine.playerRadius` (0.35) must match the rendered radius in `MazeView` (`CollisionEngine.playerRadius * cellSize`). If you change one, change both — they share the constant.

**No scare sound**
- Confirm `scare_sound.caf` is in `ScaryMaze/Resources/` and was added to the Xcode target's "Copy Bundle Resources" phase. Re-run `./setup.sh` after adding the file.
- Confirm the file is `.caf` format. `afconvert` command above converts from WAV.
- Check Console for AVAudioPlayer errors — `AudioManager` silently swallows setup failures by design.

**Scare image not showing (red placeholder screen instead)**
Drop your image file into `ScaryMaze/Resources/Assets.xcassets/scare_image.imageset/` and update `Contents.json` to reference the filename under the `"filename"` key. The `UIImage(named: "scare_image")` call in `JumpscareView` falls through to the red placeholder if the asset isn't found.

**Build fails: "No such module" or missing files**
Run `./setup.sh` again — any file added to the repo after the last `xcodegen generate` won't appear in the Xcode project until you regenerate.

**App Store rejection: missing privacy manifest**
`PrivacyInfo.xcprivacy` must appear in the app target's "Copy Bundle Resources" phase. Verify in Xcode → target → Build Phases. If `NSPrivacyAccessedAPITypes` ever needs an entry (e.g., if `UserDefaults` gets used), add the appropriate reason code — see [Apple's required reason API list](https://developer.apple.com/documentation/bundleresources/privacy_manifest_files/describing_use_of_required_reason_api).

---

## App Store submission checklist

- [ ] Bundle ID updated in `project.yml` and Xcode signing
- [ ] Real scare image + sound added (original assets — do not reuse existing internet memes)
- [ ] App icon added (1024×1024)
- [ ] Tested on physical device at multiple drag speeds, including fast flicks
- [ ] Audio/visual perceived as simultaneous (no desync)
- [ ] Restart resets player position cleanly with no leftover state
- [ ] Age rating set to 12+ / "Horror/Fear Themes" in App Store Connect
- [ ] All "Data Not Collected" in App Privacy section
- [ ] Price set to $0.99
- [ ] Screenshots: maze mid-play + blurred/teased scare screen
- [ ] Description notes mute-switch bypass ("turn volume up") so users aren't surprised
