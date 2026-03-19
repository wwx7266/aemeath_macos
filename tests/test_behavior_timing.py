from ameath_core.behavior import BehaviorEngine
from ameath_core.models import RuntimeInput


def test_engine_enters_rest_after_reaching_wander_target():
    engine = BehaviorEngine(
        random_values=[0.1, 0.0],
        target_points=[(110.0, 100.0), (200.0, 200.0)],
    )

    first = engine.tick(
        RuntimeInput(
            pet_position=(100.0, 100.0),
            mouse_position=(100.0, 200.0),
            drag_active=False,
            snap_enabled=False,
            foreground_window=None,
            dt=0.016,
            movement_bounds=(0.0, 0.0, 1440.0, 900.0),
            pet_size=(160.0, 160.0),
        )
    )
    second = engine.tick(
        RuntimeInput(
            pet_position=first.target_position,
            mouse_position=(100.0, 200.0),
            drag_active=False,
            snap_enabled=False,
            foreground_window=None,
            dt=0.016,
            movement_bounds=(0.0, 0.0, 1440.0, 900.0),
            pet_size=(160.0, 160.0),
        )
    )

    assert second.state == "rest"


def test_engine_leaves_rest_after_timer_expires():
    engine = BehaviorEngine(
        random_values=[0.1, 0.0],
        target_points=[(110.0, 100.0), (200.0, 200.0)],
        rest_duration=0.01,
    )

    engine.tick(
        RuntimeInput(
            pet_position=(100.0, 100.0),
            mouse_position=(100.0, 200.0),
            drag_active=False,
            snap_enabled=False,
            foreground_window=None,
            dt=0.016,
            movement_bounds=(0.0, 0.0, 1440.0, 900.0),
            pet_size=(160.0, 160.0),
        )
    )
    engine.tick(
        RuntimeInput(
            pet_position=(110.0, 100.0),
            mouse_position=(100.0, 200.0),
            drag_active=False,
            snap_enabled=False,
            foreground_window=None,
            dt=0.016,
            movement_bounds=(0.0, 0.0, 1440.0, 900.0),
            pet_size=(160.0, 160.0),
        )
    )
    result = engine.tick(
        RuntimeInput(
            pet_position=(110.0, 100.0),
            mouse_position=(100.0, 200.0),
            drag_active=False,
            snap_enabled=False,
            foreground_window=None,
            dt=0.02,
            movement_bounds=(0.0, 0.0, 1440.0, 900.0),
            pet_size=(160.0, 160.0),
        )
    )

    assert result.state == "wander"


def test_engine_uses_curious_state_when_mouse_is_near():
    engine = BehaviorEngine(target_points=[(200.0, 200.0)])

    result = engine.tick(
        RuntimeInput(
            pet_position=(100.0, 100.0),
            mouse_position=(130.0, 120.0),
            drag_active=False,
            snap_enabled=False,
            foreground_window=None,
            dt=0.016,
            movement_bounds=(0.0, 0.0, 1440.0, 900.0),
            pet_size=(160.0, 160.0),
        )
    )

    assert result.state == "curious"
