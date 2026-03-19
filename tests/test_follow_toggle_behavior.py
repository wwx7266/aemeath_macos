from ameath_core.behavior import BehaviorEngine
from ameath_core.models import RuntimeInput


def test_engine_does_not_follow_when_follow_mouse_disabled():
    engine = BehaviorEngine(target_points=[(200.0, 200.0)])

    result = engine.tick(
        RuntimeInput(
            pet_position=(100.0, 100.0),
            mouse_position=(500.0, 100.0),
            drag_active=False,
            snap_enabled=False,
            foreground_window=None,
            dt=0.016,
            movement_bounds=(0.0, 0.0, 1440.0, 900.0),
            pet_size=(220.0, 220.0),
            follow_mouse_enabled=False,
        )
    )

    assert result.state == "wander"
