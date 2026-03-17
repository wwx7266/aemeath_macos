# Ameath macOS Desktop Pet Design

**Status:** Approved for planning

**Goal:** Build a first-phase macOS desktop pet inspired by the Windows Ameath reference, targeting a daily-usable companion experience with native macOS behavior and a reduced but solid feature set.

## Context

The reference implementation at `ameath-reference/` is a Windows-focused Python desktop pet built around `Tkinter`, `pystray`, `pywin32`, animated assets, and a behavior-driven pet loop. It provides strong guidance for animation states and interaction feel, but its windowing, DPI handling, click-through behavior, tray integration, and packaging are tied to Windows APIs.

The macOS version should not be treated as a direct port. The correct first-phase target is a native macOS application that preserves the companion feel while choosing architecture and system integrations that fit macOS cleanly.

## Product Scope

### In Scope for Phase 1

- Transparent, borderless, always-on-top desktop pet window
- Dragging and repositioning on screen
- Multi-display awareness
- Menu bar control surface
- Launch at login
- Persistent local settings
- Animation states for:
  - idle
  - wander
  - follow
  - rest
- Behavior state machine that produces a companion-like feel:
  - idle when undisturbed
  - occasional wander
  - random rest periods
  - curiosity when the pointer is nearby
  - follow behavior when the pointer is far enough away
- User controls for:
  - show or hide
  - scale
  - opacity
  - behavior mode toggles
  - quit

### Explicitly Out of Scope for Phase 1

- Multi-instance pets
- Mouse click-through
- Automatic updates
- Voice lines and sound effects
- Full parity with every Windows tray action
- Attempting to preserve the Windows code structure directly

## Technical Approach

### Recommendation

Use a native macOS implementation based on `Swift` with `AppKit` for the pet window and macOS-specific behavior, plus `SwiftUI` where it improves settings UI ergonomics.

### Why This Approach

- Transparent floating windows are more reliable with native APIs.
- Menu bar integration and launch-at-login are first-class macOS concerns.
- Animation timing, screen transitions, and event handling will be easier to make feel natural.
- The project remains maintainable if later phases add richer interaction, sound, packaging, or signing.

### Rejected Alternatives

#### Python + PySide6 / Qt

This would reduce initial rewrite cost but would likely create friction around transparent window behavior, menu bar UX, packaging, and long-term macOS polish.

#### Tkinter Migration

This tracks the Windows reference structurally, but it is the weakest option for native macOS behavior, animation quality, and future extensibility.

## Architecture

The application is split into four major responsibilities.

### 1. `PetWindow`

Responsible for the visible pet:

- Owns the transparent, borderless, floating window
- Handles dragging and on-screen positioning
- Keeps the pet visible when display layout changes
- Hosts the rendering surface for animation

This layer is system-facing and should stay thin.

### 2. `PetAnimator`

Responsible for visual playback:

- Loads animation definitions and frames
- Advances frames at the configured cadence
- Switches actions cleanly when behavior changes
- Applies scaling and opacity

This layer should not decide *when* a behavior changes; it only renders the current action.

### 3. `BehaviorEngine`

Responsible for state transitions:

- Decides between `idle`, `wander`, `follow`, and `rest`
- Measures pointer distance
- Uses timers and thresholds to create natural transitions
- Produces smoothed movement targets instead of hard snapping

This is the core of the companion feel and should be testable without UI.

### 4. `MenuBarController` and `Settings`

Responsible for user-facing controls:

- Menu bar item and commands
- Launch-at-login toggle
- Scale and opacity controls
- Show or hide commands
- Settings persistence and recovery

## Animation and Resource Model

Do not build the macOS version around direct GIF playback as the primary abstraction.

Instead, define animations as action-based sequences:

- One directory per action, such as `idle/`, `wander/`, `follow/`, `rest/`
- Frame files stored as per-frame images such as `PNG` or `WebP`
- One metadata file per action defining:
  - frame rate
  - looping behavior
  - anchor point
  - logical bounds
  - suggested scale defaults

### Reasons for This Model

- Frame cadence can differ by action.
- Action switching becomes explicit and deterministic.
- Future expansion to tap reactions, special actions, facing direction, or audio sync remains straightforward.
- Native rendering is easier to control than opaque GIF playback behavior.

## Behavior Design

Phase 1 should implement a compact but expressive state machine.

### States

- `idle`
- `wander`
- `follow`
- `rest`

### Inputs

- Pointer position relative to pet position
- Elapsed idle time
- Randomized rest or wander intervals
- Drag interactions
- Visibility and user preference toggles

### Transition Principles

- When the pointer is near, the pet becomes curious rather than immediately chasing.
- When the pointer is beyond a threshold, the pet follows with smooth movement.
- When undisturbed, the pet alternates between idle, wander, and rest with randomness inside bounded intervals.
- Dragging temporarily overrides the state machine.

### Movement Model

Movement should use smoothed interpolation toward target positions. The goal is to preserve the "companion" feeling of the Windows version rather than have the pet snap directly to the cursor.

## Persistence

Persist at least the following:

- pet position
- current display reference if possible
- scale
- opacity
- visibility state
- launch-at-login preference
- behavior toggles

If stored configuration becomes invalid, the app should fall back safely to defaults instead of refusing to launch.

## Error Handling

Phase 1 should explicitly guard against these cases:

- Missing or malformed animation resources:
  - Fall back to a default idle asset or fail gracefully with a developer-visible error.
- Display topology changes:
  - Reposition the pet into a visible region.
- Launch-at-login registration failure:
  - Keep the app usable and report the failure in the settings surface.
- Corrupt configuration:
  - Reset to defaults while preserving app startup.

## Suggested Project Structure

The project should be kept intentionally small:

- `App/`
  - application entry
  - menu bar integration
  - settings UI
- `PetCore/`
  - behavior engine
  - movement logic
  - settings model
- `PetUI/`
  - transparent window
  - animation rendering
  - drag handling
- `Resources/`
  - action frames
  - action metadata
- `LaunchAtLogin/`
  - launch-at-login wrapper

The exact directory names can be adapted to the chosen Xcode target structure, but the separation of responsibilities should remain.

## Testing Strategy

### Automated Tests

Write unit tests for:

- behavior state transitions
- pointer distance threshold logic
- randomized rest and wander selection under deterministic seeds or injected clocks
- settings encode and decode behavior
- screen boundary and position calculations

### Manual Verification

Manually verify:

- transparent window appearance
- drag behavior
- menu bar interactions
- launch-at-login toggle flow
- recovery after connecting or disconnecting displays
- scale and opacity persistence

UI automation is not required in phase 1.

## Delivery Criteria

Phase 1 is successful when:

- The pet launches as a native macOS app.
- It remains visible and movable on normal desktop setups.
- It exhibits idle, wander, follow, and rest behavior that feels intentional rather than scripted or abrupt.
- The user can control it through the menu bar.
- Settings persist across relaunches.
- Launch at login works on supported macOS versions.

## Open Follow-Up Items for Later Phases

- richer interaction on click or tap
- sound and voice lines
- click-through mode
- multi-instance pets
- update delivery
- additional action sets and reaction logic
