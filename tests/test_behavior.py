from ameath_core.behavior import BehaviorEngine
from ameath_core.models import ForegroundWindow, RuntimeInput


def test_far_pointer_enters_follow():
    engine = BehaviorEngine()

    result = engine.tick(
        RuntimeInput(
            pet_position=(100.0, 100.0),
            mouse_position=(400.0, 100.0),
            drag_active=False,
            snap_enabled=False,
            foreground_window=None,
            dt=0.016,
        )
    )

    assert result.state == "follow"


def test_drag_forces_drag_state():
    engine = BehaviorEngine()

    result = engine.tick(
        RuntimeInput(
            pet_position=(100.0, 100.0),
            mouse_position=(100.0, 100.0),
            drag_active=True,
            snap_enabled=True,
            foreground_window=None,
            dt=0.016,
        )
    )

    assert result.state == "drag"


def test_foreground_window_enables_snap():
    engine = BehaviorEngine()

    result = engine.tick(
        RuntimeInput(
            pet_position=(100.0, 100.0),
            mouse_position=(120.0, 120.0),
            drag_active=False,
            snap_enabled=True,
            foreground_window=ForegroundWindow(
                frame=(200.0, 200.0, 500.0, 400.0),
                owner_name="Preview",
            ),
            dt=0.016,
            pet_size=(220.0, 220.0),
        )
    )

    assert result.state == "snap"
    assert result.target_position == (480.0, 0.0)
