from ameath_app.app_controller import AppController
from ameath_core.models import ForegroundWindow, RuntimeOutput


class FakeEngine:
    def tick(self, runtime):
        return RuntimeOutput(
            state="snap",
            target_position=(500.0, 200.0),
            animation_action="screen",
        )


class FakeWindow:
    def __init__(self):
        self.position = (100.0, 100.0)
        self.moved_to = None

    def get_position(self):
        return self.position

    def get_size(self):
        return (220.0, 220.0)

    def is_drag_active(self):
        return False

    def move_to(self, position):
        self.moved_to = position
        self.position = position

    def apply_behavior(self, action, target_position):
        self.action = action


class FakeTray:
    def refresh(self, config):
        self.config = config


class FakePlatform:
    def get_mouse_position(self):
        return (100.0, 100.0)

    def get_movement_bounds(self):
        return (0.0, 0.0, 1440.0, 900.0)

    def get_foreground_window(self):
        return ForegroundWindow(frame=(600.0, 320.0, 400.0, 300.0), owner_name="Preview")

    def set_click_through(self, enabled):
        self.enabled = enabled


def test_snap_moves_directly_to_target_without_smoothing():
    window = FakeWindow()
    controller = AppController(
        engine=FakeEngine(),
        window=window,
        tray=FakeTray(),
        platform=FakePlatform(),
        config={"follow_mouse": True, "click_through": False, "window_snap": True},
    )

    controller.tick()

    assert window.moved_to == (500.0, 200.0)
