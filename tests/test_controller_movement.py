from ameath_app.app_controller import AppController
from ameath_core.models import RuntimeOutput


class FakeEngine:
    def tick(self, runtime):
        return RuntimeOutput(
            state="follow",
            target_position=(320.0, 220.0),
            animation_action="move",
        )


class FakeWindow:
    def __init__(self):
        self.position = (100.0, 100.0)
        self.drag_active = False
        self.last_action = None
        self.last_target = None
        self.moved_to = None

    def get_position(self):
        return self.position

    def get_size(self):
        return (220.0, 220.0)

    def is_drag_active(self):
        return self.drag_active

    def apply_behavior(self, action, target_position):
        self.last_action = action
        self.last_target = target_position

    def move_to(self, position):
        self.moved_to = position
        self.position = position


class FakeTray:
    def refresh(self, config):
        self.config = config


class FakePlatform:
    def get_mouse_position(self):
        return (400.0, 100.0)

    def get_movement_bounds(self):
        return (0.0, 0.0, 1440.0, 900.0)

    def get_foreground_window(self):
        return None

    def set_click_through(self, enabled):
        self.click_through = enabled


def test_tick_moves_pet_toward_target_instead_of_teleporting():
    window = FakeWindow()
    controller = AppController(
        engine=FakeEngine(),
        window=window,
        tray=FakeTray(),
        platform=FakePlatform(),
        config={"follow_mouse": True, "click_through": False, "window_snap": True},
    )

    controller.tick()

    assert window.moved_to is not None
    assert window.moved_to[0] > 100.0
    assert window.moved_to[0] < 320.0
