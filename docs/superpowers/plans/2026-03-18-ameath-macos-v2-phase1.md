# Ameath macOS v2 Phase 1 Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a new standalone macOS Python desktop pet project using `PySide6 + PyObjC`, preserving the original Python behavior semantics while replacing Windows-specific integrations.

**Architecture:** Split the project into a pure-Python core for behavior and config, a Qt UI layer for rendering and interaction, and a narrow macOS bridge for click-through, active-window inspection, and launch-at-login. The app controller owns the runtime tick loop and translates system inputs into core decisions and UI updates.

**Tech Stack:** Python 3.12+, PySide6, PyObjC, Pillow, pytest

---

## Proposed File Structure

- `ameath_macos_v2/pyproject.toml`
- `ameath_macos_v2/README.md`
- `ameath_macos_v2/src/ameath_app/__init__.py`
- `ameath_macos_v2/src/ameath_app/main.py`
- `ameath_macos_v2/src/ameath_app/app_controller.py`
- `ameath_macos_v2/src/ameath_core/__init__.py`
- `ameath_macos_v2/src/ameath_core/config.py`
- `ameath_macos_v2/src/ameath_core/constants.py`
- `ameath_macos_v2/src/ameath_core/models.py`
- `ameath_macos_v2/src/ameath_core/motion.py`
- `ameath_macos_v2/src/ameath_core/behavior.py`
- `ameath_macos_v2/src/ameath_ui/__init__.py`
- `ameath_macos_v2/src/ameath_ui/animation_player.py`
- `ameath_macos_v2/src/ameath_ui/pet_window.py`
- `ameath_macos_v2/src/ameath_ui/tray_controller.py`
- `ameath_macos_v2/src/ameath_ui/settings_dialog.py`
- `ameath_macos_v2/src/ameath_platform_macos/__init__.py`
- `ameath_macos_v2/src/ameath_platform_macos/window_bridge.py`
- `ameath_macos_v2/src/ameath_platform_macos/foreground_window.py`
- `ameath_macos_v2/src/ameath_platform_macos/login_items.py`
- `ameath_macos_v2/resources/gifs/`
- `ameath_macos_v2/tests/test_config.py`
- `ameath_macos_v2/tests/test_motion.py`
- `ameath_macos_v2/tests/test_behavior.py`
- `ameath_macos_v2/tests/test_app_controller.py`

### Task 1: Scaffold the Python Project

**Files:**
- Create: `ameath_macos_v2/pyproject.toml`
- Create: `ameath_macos_v2/README.md`
- Create: `ameath_macos_v2/src/ameath_app/__init__.py`
- Create: `ameath_macos_v2/src/ameath_core/__init__.py`
- Create: `ameath_macos_v2/src/ameath_ui/__init__.py`
- Create: `ameath_macos_v2/src/ameath_platform_macos/__init__.py`
- Create: `ameath_macos_v2/tests/__init__.py`

- [ ] **Step 1: Create the failing smoke test for package import**

```python
def test_packages_import():
    import ameath_app
    import ameath_core
    import ameath_platform_macos
    import ameath_ui
```

- [ ] **Step 2: Run the smoke test to verify failure**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_smoke.py -q`
Expected: FAIL with import errors because the packages do not exist yet.

- [ ] **Step 3: Create the minimal package scaffold**

Create the `src/` package tree, `pyproject.toml`, and a short `README.md` describing the app layout and development commands.

- [ ] **Step 4: Re-run the smoke test**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_smoke.py -q`
Expected: PASS

### Task 2: Add Config Persistence and Sanitization

**Files:**
- Create: `ameath_macos_v2/src/ameath_core/config.py`
- Create: `ameath_macos_v2/src/ameath_core/constants.py`
- Test: `ameath_macos_v2/tests/test_config.py`

- [ ] **Step 1: Write the failing config tests**

```python
def test_load_config_returns_defaults_for_missing_file(tmp_path):
    config = load_config(tmp_path / "config.json")
    assert config["follow_mouse"] is False
    assert config["click_through"] is False
    assert config["window_snap"] is True

def test_load_config_sanitizes_invalid_values(tmp_path):
    path = tmp_path / "config.json"
    path.write_text('{"scale_index": 999, "instance_count": -1}', encoding="utf-8")
    config = load_config(path)
    assert config["scale_index"] == DEFAULT_CONFIG["scale_index"]
    assert config["instance_count"] == DEFAULT_CONFIG["instance_count"]
```

- [ ] **Step 2: Run the config tests to verify failure**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_config.py -q`
Expected: FAIL because `load_config` and constants do not exist yet.

- [ ] **Step 3: Implement minimal config support**

Implement:

- `DEFAULT_CONFIG`
- sanitizers for booleans and bounded integers
- `load_config(path: Path | None = None)`
- `save_config(config, path: Path | None = None)`

Include macOS phase-1 keys:

- `follow_mouse`
- `click_through`
- `window_snap`
- `launch_at_login`
- `scale_index`
- `transparency_index`
- `display_priority`

- [ ] **Step 4: Re-run the config tests**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_config.py -q`
Expected: PASS

### Task 3: Extract Motion Helpers

**Files:**
- Create: `ameath_macos_v2/src/ameath_core/models.py`
- Create: `ameath_macos_v2/src/ameath_core/motion.py`
- Test: `ameath_macos_v2/tests/test_motion.py`

- [ ] **Step 1: Write the failing motion tests**

```python
def test_clamp_point_keeps_pet_on_screen():
    clamped = clamp_point(
        point=(1500, -40),
        pet_size=(160, 160),
        bounds=(0, 0, 1440, 900),
    )
    assert clamped == (1280, 0)

def test_step_toward_target_moves_with_inertia():
    next_point = step_toward_target(
        position=(100.0, 100.0),
        velocity=(0.0, 0.0),
        target=(200.0, 100.0),
        speed=12.0,
        inertia=0.2,
    )
    assert next_point.position[0] > 100.0
```

- [ ] **Step 2: Run the motion tests to verify failure**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_motion.py -q`
Expected: FAIL because motion helpers do not exist yet.

- [ ] **Step 3: Implement minimal motion primitives**

Implement:

- `MotionStep`
- `clamp_point(...)`
- `distance(...)`
- `step_toward_target(...)`
- `pick_random_target(...)`

Keep these pure and platform-independent.

- [ ] **Step 4: Re-run the motion tests**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_motion.py -q`
Expected: PASS

### Task 4: Add the Behavior Engine

**Files:**
- Create: `ameath_macos_v2/src/ameath_core/behavior.py`
- Test: `ameath_macos_v2/tests/test_behavior.py`

- [ ] **Step 1: Write the failing behavior tests**

```python
def test_far_pointer_enters_follow():
    engine = BehaviorEngine()
    result = engine.tick(
        RuntimeInput(
            pet_position=(100.0, 100.0),
            mouse_position=(400.0, 100.0),
            drag_active=False,
            snap_enabled=True,
            foreground_window=None,
            dt=0.016,
        )
    )
    assert result.state == "follow"

def test_drag_forces_drag_state():
    engine = BehaviorEngine()
    result = engine.tick(RuntimeInput(..., drag_active=True, ...))
    assert result.state == "drag"
```

- [ ] **Step 2: Run the behavior tests to verify failure**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_behavior.py -q`
Expected: FAIL because `BehaviorEngine` and runtime models do not exist yet.

- [ ] **Step 3: Implement the minimal deterministic engine**

Implement:

- runtime input / output models
- threshold-based follow decision
- drag override
- idle / wander / rest switching
- snap eligibility when a foreground window frame exists and snap is enabled

Do not add Qt or macOS imports.

- [ ] **Step 4: Re-run the behavior tests**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_behavior.py -q`
Expected: PASS

### Task 5: Add the App Controller Adapter Layer

**Files:**
- Create: `ameath_macos_v2/src/ameath_app/app_controller.py`
- Create: `ameath_macos_v2/tests/test_app_controller.py`

- [ ] **Step 1: Write the failing controller tests**

```python
def test_tick_maps_runtime_state_to_ui_commands():
    controller = AppController(
        engine=FakeEngine(...),
        window=FakeWindow(...),
        tray=FakeTray(),
        platform=FakePlatform(),
        settings_store=FakeSettingsStore(),
    )
    controller.tick()
    assert controller.window.last_action == "follow"
```

- [ ] **Step 2: Run the controller tests to verify failure**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_app_controller.py -q`
Expected: FAIL because `AppController` does not exist yet.

- [ ] **Step 3: Implement the minimal controller**

Implement:

- dependency-injected `AppController`
- one `tick()` method that collects environment input and applies engine output
- config-backed toggles for follow, click-through, and snap

- [ ] **Step 4: Re-run the controller tests**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_app_controller.py -q`
Expected: PASS

### Task 6: Add the Qt UI Skeleton and macOS Bridge Interfaces

**Files:**
- Create: `ameath_macos_v2/src/ameath_ui/animation_player.py`
- Create: `ameath_macos_v2/src/ameath_ui/pet_window.py`
- Create: `ameath_macos_v2/src/ameath_ui/tray_controller.py`
- Create: `ameath_macos_v2/src/ameath_ui/settings_dialog.py`
- Create: `ameath_macos_v2/src/ameath_platform_macos/window_bridge.py`
- Create: `ameath_macos_v2/src/ameath_platform_macos/foreground_window.py`
- Create: `ameath_macos_v2/src/ameath_platform_macos/login_items.py`
- Create: `ameath_macos_v2/src/ameath_app/main.py`

- [ ] **Step 1: Write the failing smoke test for the Qt entry point**

```python
def test_main_builds_application_objects(monkeypatch):
    from ameath_app.main import build_application
    bundle = build_application(test_mode=True)
    assert bundle.controller is not None
```

- [ ] **Step 2: Run the smoke test to verify failure**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_main.py -q`
Expected: FAIL because the UI and main entry files do not exist yet.

- [ ] **Step 3: Implement the minimal Qt/macOS skeleton**

Implement:

- placeholder animation player API
- frameless pet window API
- tray controller API
- settings dialog API
- macOS bridge interfaces with safe fallback stubs when native modules are unavailable
- `build_application(test_mode: bool = False)`

This task is about structure and safe wiring, not full rendering polish.

- [ ] **Step 4: Re-run the smoke test**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest tests/test_main.py -q`
Expected: PASS

### Task 7: Add Resources and Project Documentation

**Files:**
- Create: `ameath_macos_v2/resources/gifs/`
- Modify: `ameath_macos_v2/README.md`

- [ ] **Step 1: Copy the phase-1 GIF resources from the reference project**

Copy:

- `move.gif`
- `drag.gif`
- `idle1.gif` through `idle4.gif`
- `screen1.gif` through `screen4.gif`

- [ ] **Step 2: Document local development commands**

Add:

- install command
- test command
- run command
- note about Accessibility permission for snap behavior

- [ ] **Step 3: Run the full test suite**

Run: `cd /Users/wwx/opensource/ameath_macos_v2 && pytest -q`
Expected: PASS

