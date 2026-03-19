from ameath_core.behavior import BehaviorEngine
from ameath_core.models import ForegroundWindow, RuntimeInput


def test_zero_sized_foreground_window_does_not_trigger_snap():
    engine = BehaviorEngine()

    result = engine.tick(
        RuntimeInput(
            pet_position=(100.0, 100.0),
            mouse_position=(120.0, 120.0),
            drag_active=False,
            snap_enabled=True,
            foreground_window=ForegroundWindow(
                frame=(0.0, 0.0, 0.0, 0.0),
                owner_name="Preview",
            ),
            dt=0.016,
        )
    )

    assert result.state != "snap"
