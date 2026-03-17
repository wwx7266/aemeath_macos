# Ameath macOS Phase 1 Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a native macOS desktop pet app with transparent pet rendering, companion-style behavior, menu bar controls, launch-at-login, and persistent settings.

**Architecture:** Create a native Swift macOS app with an AppKit-backed transparent pet window and a SwiftUI settings surface. Keep behavior logic, animation playback, and settings persistence in testable core types, with the window and menu bar layers acting as thin adapters over those systems.

**Tech Stack:** Swift, SwiftUI, AppKit, XCTest, Xcode project, LaunchAtLogin-compatible native macOS APIs or package

---

## Proposed File Structure

- `AmeathMacOS.xcodeproj`
- `AmeathMacOS/App/AmeathMacOSApp.swift`
- `AmeathMacOS/App/AppDelegate.swift`
- `AmeathMacOS/App/MenuBarController.swift`
- `AmeathMacOS/App/Settings/SettingsView.swift`
- `AmeathMacOS/PetCore/BehaviorEngine.swift`
- `AmeathMacOS/PetCore/BehaviorState.swift`
- `AmeathMacOS/PetCore/BehaviorConfig.swift`
- `AmeathMacOS/PetCore/PetSettings.swift`
- `AmeathMacOS/PetCore/PetSettingsStore.swift`
- `AmeathMacOS/PetCore/PetPositioning.swift`
- `AmeathMacOS/PetCore/PointerTracker.swift`
- `AmeathMacOS/PetUI/PetWindowController.swift`
- `AmeathMacOS/PetUI/PetHostingView.swift`
- `AmeathMacOS/PetUI/PetDragController.swift`
- `AmeathMacOS/PetUI/PetAnimator.swift`
- `AmeathMacOS/PetUI/AnimationAsset.swift`
- `AmeathMacOS/PetUI/AnimationAssetLoader.swift`
- `AmeathMacOS/LaunchAtLogin/LaunchAtLoginController.swift`
- `AmeathMacOSTests/BehaviorEngineTests.swift`
- `AmeathMacOSTests/PetSettingsStoreTests.swift`
- `AmeathMacOSTests/PetPositioningTests.swift`
- `AmeathMacOS/Resources/Animations/idle/`
- `AmeathMacOS/Resources/Animations/wander/`
- `AmeathMacOS/Resources/Animations/follow/`
- `AmeathMacOS/Resources/Animations/rest/`
- `README.md`

### Task 1: Create the Xcode Project Skeleton

**Files:**
- Create: `AmeathMacOS.xcodeproj`
- Create: `AmeathMacOS/App/AmeathMacOSApp.swift`
- Create: `AmeathMacOS/App/AppDelegate.swift`
- Create: `AmeathMacOSTests/`
- Create: `README.md`

- [ ] **Step 1: Create the project shell**

Create a macOS App project named `AmeathMacOS` with a matching test target `AmeathMacOSTests`, using Swift as the language and SwiftUI as the app lifecycle entry point.

- [ ] **Step 2: Add a minimal app entry**

```swift
import SwiftUI

@main
struct AmeathMacOSApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Settings {
            Text("Ameath Settings")
        }
    }
}
```

- [ ] **Step 3: Build the empty app**

Run: `xcodebuild -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' build`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 4: Commit**

```bash
git add AmeathMacOS.xcodeproj AmeathMacOS AmeathMacOSTests README.md
git commit -m "chore: scaffold macOS app project"
```

### Task 2: Add the Core Behavior Types and Failing Tests

**Files:**
- Create: `AmeathMacOS/PetCore/BehaviorState.swift`
- Create: `AmeathMacOS/PetCore/BehaviorConfig.swift`
- Create: `AmeathMacOS/PetCore/BehaviorEngine.swift`
- Test: `AmeathMacOSTests/BehaviorEngineTests.swift`

- [ ] **Step 1: Write the failing behavior tests**

```swift
func test_farPointerTransitionsToFollow() {
    let engine = BehaviorEngine(config: .test)
    let state = engine.nextState(
        current: .idle,
        pointerDistance: 240,
        elapsedIdle: 2,
        randomValue: 0.1
    )
    XCTAssertEqual(state, .follow)
}

func test_idleMayTransitionToRestWhenUndisturbed() {
    let engine = BehaviorEngine(config: .test)
    let state = engine.nextState(
        current: .idle,
        pointerDistance: 999,
        elapsedIdle: 30,
        randomValue: 0.95
    )
    XCTAssertEqual(state, .rest)
}
```

- [ ] **Step 2: Run the test target to verify failure**

Run: `xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' -only-testing:AmeathMacOSTests/BehaviorEngineTests`
Expected: FAIL because `BehaviorEngine` and related types do not exist yet.

- [ ] **Step 3: Write the minimal behavior types**

```swift
enum BehaviorState {
    case idle
    case wander
    case follow
    case rest
}

struct BehaviorConfig {
    let followDistance: CGFloat
    let curiosityDistance: CGFloat
    let restTriggerIdleTime: TimeInterval

    static let test = BehaviorConfig(
        followDistance: 180,
        curiosityDistance: 90,
        restTriggerIdleTime: 20
    )
}
```

Implement `BehaviorEngine.nextState(...)` with deterministic threshold-based logic that matches the tests.

- [ ] **Step 4: Re-run the behavior tests**

Run: `xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' -only-testing:AmeathMacOSTests/BehaviorEngineTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add AmeathMacOS/PetCore AmeathMacOSTests/BehaviorEngineTests.swift
git commit -m "feat: add core behavior state engine"
```

### Task 3: Add Settings Persistence with Tests

**Files:**
- Create: `AmeathMacOS/PetCore/PetSettings.swift`
- Create: `AmeathMacOS/PetCore/PetSettingsStore.swift`
- Test: `AmeathMacOSTests/PetSettingsStoreTests.swift`

- [ ] **Step 1: Write the failing settings tests**

```swift
func test_roundTripsSettings() throws {
    let store = PetSettingsStore(userDefaults: UserDefaults(suiteName: "PetSettingsStoreTests")!)
    let settings = PetSettings.defaults

    try store.save(settings)
    let loaded = try store.load()

    XCTAssertEqual(loaded, settings)
}
```

- [ ] **Step 2: Run the settings tests to verify failure**

Run: `xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' -only-testing:AmeathMacOSTests/PetSettingsStoreTests`
Expected: FAIL because settings models and store do not exist yet.

- [ ] **Step 3: Implement settings and persistence**

```swift
struct PetSettings: Codable, Equatable {
    var scale: Double
    var opacity: Double
    var isVisible: Bool
    var launchAtLogin: Bool
    var lastKnownX: Double
    var lastKnownY: Double

    static let defaults = PetSettings(
        scale: 1.0,
        opacity: 1.0,
        isVisible: true,
        launchAtLogin: false,
        lastKnownX: 300,
        lastKnownY: 300
    )
}
```

Implement a JSON-backed `PetSettingsStore` over `UserDefaults` with safe fallback to defaults on decode failure.

- [ ] **Step 4: Re-run the settings tests**

Run: `xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' -only-testing:AmeathMacOSTests/PetSettingsStoreTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add AmeathMacOS/PetCore/PetSettings.swift AmeathMacOS/PetCore/PetSettingsStore.swift AmeathMacOSTests/PetSettingsStoreTests.swift
git commit -m "feat: add persistent pet settings"
```

### Task 4: Add Positioning Logic with Tests

**Files:**
- Create: `AmeathMacOS/PetCore/PetPositioning.swift`
- Test: `AmeathMacOSTests/PetPositioningTests.swift`

- [ ] **Step 1: Write the failing positioning tests**

```swift
func test_clampsPetIntoVisibleFrame() {
    let visibleFrame = CGRect(x: 0, y: 0, width: 1440, height: 900)
    let petSize = CGSize(width: 160, height: 160)
    let proposed = CGPoint(x: 1500, y: -40)

    let clamped = PetPositioning.clamp(
        proposed,
        petSize: petSize,
        visibleFrame: visibleFrame
    )

    XCTAssertEqual(clamped, CGPoint(x: 1280, y: 0))
}
```

- [ ] **Step 2: Run the positioning tests to verify failure**

Run: `xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' -only-testing:AmeathMacOSTests/PetPositioningTests`
Expected: FAIL because `PetPositioning` does not exist yet.

- [ ] **Step 3: Implement visible-frame clamping**

```swift
enum PetPositioning {
    static func clamp(_ point: CGPoint, petSize: CGSize, visibleFrame: CGRect) -> CGPoint {
        CGPoint(
            x: min(max(point.x, visibleFrame.minX), visibleFrame.maxX - petSize.width),
            y: min(max(point.y, visibleFrame.minY), visibleFrame.maxY - petSize.height)
        )
    }
}
```

- [ ] **Step 4: Re-run the positioning tests**

Run: `xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' -only-testing:AmeathMacOSTests/PetPositioningTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add AmeathMacOS/PetCore/PetPositioning.swift AmeathMacOSTests/PetPositioningTests.swift
git commit -m "feat: add screen positioning utilities"
```

### Task 5: Add Animation Asset Types and a Placeholder Resource Layout

**Files:**
- Create: `AmeathMacOS/PetUI/AnimationAsset.swift`
- Create: `AmeathMacOS/PetUI/AnimationAssetLoader.swift`
- Create: `AmeathMacOS/Resources/Animations/idle/metadata.json`
- Create: `AmeathMacOS/Resources/Animations/wander/metadata.json`
- Create: `AmeathMacOS/Resources/Animations/follow/metadata.json`
- Create: `AmeathMacOS/Resources/Animations/rest/metadata.json`

- [ ] **Step 1: Define the asset metadata model**

```swift
struct AnimationAsset: Decodable, Equatable {
    let frameRate: Double
    let loops: Bool
    let anchorX: Double
    let anchorY: Double
    let frameNames: [String]
}
```

- [ ] **Step 2: Create placeholder metadata files**

Create one `metadata.json` per action with a minimal frame list, even if the actual frame images are temporary placeholders during early development.

- [ ] **Step 3: Implement the loader**

Implement `AnimationAssetLoader` to load metadata and resolve frame image names from the app bundle.

- [ ] **Step 4: Build the app**

Run: `xcodebuild -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' build`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 5: Commit**

```bash
git add AmeathMacOS/PetUI/AnimationAsset.swift AmeathMacOS/PetUI/AnimationAssetLoader.swift AmeathMacOS/Resources/Animations
git commit -m "feat: add animation asset metadata model"
```

### Task 6: Add the Pet Animator

**Files:**
- Create: `AmeathMacOS/PetUI/PetAnimator.swift`
- Modify: `AmeathMacOS/PetUI/AnimationAsset.swift`
- Modify: `AmeathMacOS/PetUI/AnimationAssetLoader.swift`

- [ ] **Step 1: Write a focused animator test if the project structure allows it**

If `PetAnimator` can be made UI-free, add an XCTest that verifies frame advancement wraps correctly for looping animations.

- [ ] **Step 2: Implement the animator**

```swift
final class PetAnimator: ObservableObject {
    @Published private(set) var currentFrameName: String = ""

    func play(_ action: BehaviorState) {
        // switch assets and reset frame index
    }

    func tick() {
        // advance frame based on elapsed time
    }
}
```

- [ ] **Step 3: Hook the animator to asset metadata**

Make action playback choose the corresponding asset directory and publish a frame name or image for the render surface.

- [ ] **Step 4: Build and run tests**

Run: `xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS'`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add AmeathMacOS/PetUI
git commit -m "feat: add animation playback engine"
```

### Task 7: Add the Transparent Pet Window and Dragging

**Files:**
- Create: `AmeathMacOS/PetUI/PetWindowController.swift`
- Create: `AmeathMacOS/PetUI/PetHostingView.swift`
- Create: `AmeathMacOS/PetUI/PetDragController.swift`
- Modify: `AmeathMacOS/App/AppDelegate.swift`

- [ ] **Step 1: Create a transparent floating window**

Implement an `NSWindowController` that configures:

- borderless style
- transparent background
- floating window level
- hidden title bar
- non-activating visual behavior if appropriate

- [ ] **Step 2: Add a hosting view for the current animation frame**

Use either `NSImageView` or a hosted SwiftUI view that renders the animator's current frame.

- [ ] **Step 3: Add drag handling**

Implement drag gesture logic that updates the window origin and persists the position through `PetSettingsStore`.

- [ ] **Step 4: Build the app and manually verify**

Run: `xcodebuild -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' build`
Expected: `** BUILD SUCCEEDED **`

Manual check: launch the app and confirm the pet window is transparent, draggable, and remains on top.

- [ ] **Step 5: Commit**

```bash
git add AmeathMacOS/PetUI AmeathMacOS/App/AppDelegate.swift
git commit -m "feat: add draggable transparent pet window"
```

### Task 8: Integrate the Behavior Engine with Movement

**Files:**
- Modify: `AmeathMacOS/PetCore/BehaviorEngine.swift`
- Create: `AmeathMacOS/PetCore/PointerTracker.swift`
- Modify: `AmeathMacOS/PetUI/PetWindowController.swift`
- Modify: `AmeathMacOS/PetUI/PetAnimator.swift`

- [ ] **Step 1: Add pointer tracking abstraction**

Wrap pointer location reads behind a small `PointerTracker` interface so the behavior engine remains testable.

- [ ] **Step 2: Extend behavior evaluation for movement targets**

Have the behavior layer emit target positions or movement intents rather than only raw states.

- [ ] **Step 3: Apply smoothed movement in the window controller**

Use a timer-driven update loop that:

- reads pointer position
- computes next behavior state
- computes a target point
- moves the window incrementally
- asks the animator to switch actions when state changes

- [ ] **Step 4: Run tests and manually verify**

Run: `xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS'`
Expected: PASS

Manual check: confirm the pet idles when undisturbed, wanders occasionally, rests occasionally, and follows the pointer smoothly when sufficiently far away.

- [ ] **Step 5: Commit**

```bash
git add AmeathMacOS/PetCore AmeathMacOS/PetUI
git commit -m "feat: integrate companion behavior with pet movement"
```

### Task 9: Add the Menu Bar Controller and Settings UI

**Files:**
- Create: `AmeathMacOS/App/MenuBarController.swift`
- Create: `AmeathMacOS/App/Settings/SettingsView.swift`
- Modify: `AmeathMacOS/App/AmeathMacOSApp.swift`
- Modify: `AmeathMacOS/App/AppDelegate.swift`
- Modify: `AmeathMacOS/PetCore/PetSettings.swift`

- [ ] **Step 1: Create the menu bar item**

Add menu commands for:

- show or hide
- open settings
- scale presets
- opacity presets
- quit

- [ ] **Step 2: Create the settings view**

Use SwiftUI for the settings surface with controls bound to `PetSettings`.

- [ ] **Step 3: Wire settings changes into the pet window**

When settings change, immediately update window opacity, pet scale, and visibility.

- [ ] **Step 4: Build and manually verify**

Run: `xcodebuild -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' build`
Expected: `** BUILD SUCCEEDED **`

Manual check: confirm menu actions and settings changes affect the live pet and persist after relaunch.

- [ ] **Step 5: Commit**

```bash
git add AmeathMacOS/App AmeathMacOS/PetCore/PetSettings.swift
git commit -m "feat: add menu bar controls and settings"
```

### Task 10: Add Launch-at-Login Integration

**Files:**
- Create: `AmeathMacOS/LaunchAtLogin/LaunchAtLoginController.swift`
- Modify: `AmeathMacOS/App/Settings/SettingsView.swift`
- Modify: `AmeathMacOS/PetCore/PetSettingsStore.swift`

- [ ] **Step 1: Add a launch-at-login wrapper**

Implement a small controller around the chosen native API or package so the rest of the app does not depend directly on platform registration details.

- [ ] **Step 2: Expose the toggle in settings**

Bind the UI toggle to the wrapper and persist the preferred state.

- [ ] **Step 3: Handle registration failures cleanly**

If enabling launch at login fails, keep the app running and present a user-visible failure state instead of silently ignoring the error.

- [ ] **Step 4: Build and manually verify**

Run: `xcodebuild -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' build`
Expected: `** BUILD SUCCEEDED **`

Manual check: toggle launch at login on and off and verify the registration state changes as expected.

- [ ] **Step 5: Commit**

```bash
git add AmeathMacOS/LaunchAtLogin AmeathMacOS/App/Settings/SettingsView.swift AmeathMacOS/PetCore/PetSettingsStore.swift
git commit -m "feat: add launch at login support"
```

### Task 11: Add Display Change Recovery

**Files:**
- Modify: `AmeathMacOS/PetCore/PetPositioning.swift`
- Modify: `AmeathMacOS/PetUI/PetWindowController.swift`
- Modify: `AmeathMacOSTests/PetPositioningTests.swift`

- [ ] **Step 1: Write a failing recovery test**

Add a test that simulates a saved point that no longer exists on the current visible display layout and asserts the point is remapped into the nearest visible frame.

- [ ] **Step 2: Run the recovery test to verify failure**

Run: `xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' -only-testing:AmeathMacOSTests/PetPositioningTests`
Expected: FAIL because no topology recovery logic exists yet.

- [ ] **Step 3: Implement display-change recovery**

Listen for macOS screen change notifications and move the pet back into a visible region using `PetPositioning`.

- [ ] **Step 4: Re-run tests and manually verify**

Run: `xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS'`
Expected: PASS

Manual check: attach or detach a display and confirm the pet stays reachable.

- [ ] **Step 5: Commit**

```bash
git add AmeathMacOS/PetCore/PetPositioning.swift AmeathMacOS/PetUI/PetWindowController.swift AmeathMacOSTests/PetPositioningTests.swift
git commit -m "feat: recover pet position after display changes"
```

### Task 12: Finish Packaging Basics and Project Documentation

**Files:**
- Modify: `README.md`
- Modify: `AmeathMacOS.xcodeproj`
- Modify: `docs/superpowers/specs/2026-03-17-ameath-macos-design.md`
- Modify: `docs/superpowers/plans/2026-03-17-ameath-macos-phase1.md`

- [ ] **Step 1: Document local development and resource expectations**

Update `README.md` with:

- minimum macOS version
- how to open and build the project
- where animation frames live
- current phase 1 feature scope

- [ ] **Step 2: Confirm the app target bundles resource folders**

Ensure the Xcode project copies animation metadata and frame assets into the app bundle.

- [ ] **Step 3: Run the full verification pass**

Run: `xcodebuild test -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS'`
Expected: `** TEST SUCCEEDED **`

Run: `xcodebuild -project AmeathMacOS.xcodeproj -scheme AmeathMacOS -destination 'platform=macOS' build`
Expected: `** BUILD SUCCEEDED **`

- [ ] **Step 4: Commit**

```bash
git add README.md AmeathMacOS.xcodeproj docs/superpowers/specs/2026-03-17-ameath-macos-design.md docs/superpowers/plans/2026-03-17-ameath-macos-phase1.md
git commit -m "docs: finalize phase 1 implementation plan and setup notes"
```
