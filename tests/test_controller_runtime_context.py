from ameath_app.app_controller import AppController
from ameath_core.models import RuntimeOutput


class CapturingEngine:
    def __init__(self):
        self.runtime = None

    def tick(self, runtime):
        self.runtime = runtime
        return RuntimeOutput(
            state="wander",
            target_position=(120.0, 140.0),
            animation_action="move",
        )


class FakeWindow:
    def get_position(self):
        return (100.0, 100.0)

    def get_size(self):
        return (220.0, 220.0)

    def is_drag_active(self):
        return False

    def apply_behavior(self, action, target_position):
        self.action = action


class FakeTray:
    def refresh(self, config):
        self.config = config


class FakePlatform:
    def get_mouse_position(self):
        return (200.0, 240.0)

    def get_movement_bounds(self):
        return (0.0, 0.0, 1440.0, 900.0)

    def get_foreground_window(self):
        return None

    def set_click_through(self, enabled):
        self.enabled = enabled


def test_tick_passes_bounds_and_size_to_engine():
    engine = CapturingEngine()
    controller = AppController(
        engine=engine,
        window=FakeWindow(),
        tray=FakeTray(),
        platform=FakePlatform(),
        config={"click_through": False, "window_snap": True, "follow_mouse": True},
    )

    controller.tick()

    assert engine.runtime.movement_bounds == (0.0, 0.0, 1440.0, 900.0)
    assert engine.runtime.pet_size == (220.0, 220.0)
