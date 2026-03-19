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
        self.last_action = None
        self.last_target = None
        self.drag_active = False
        self.position = (100.0, 100.0)

    def get_position(self):
        return self.position

    def is_drag_active(self):
        return self.drag_active

    def apply_behavior(self, action, target_position):
        self.last_action = action
        self.last_target = target_position


class FakeTray:
    def refresh(self, config):
        self.config = config


class FakePlatform:
    def get_mouse_position(self):
        return (400.0, 100.0)

    def get_foreground_window(self):
        return None

    def set_click_through(self, enabled):
        self.click_through = enabled


def test_tick_maps_runtime_state_to_ui_commands():
    window = FakeWindow()
    tray = FakeTray()
    platform = FakePlatform()
    controller = AppController(
        engine=FakeEngine(),
        window=window,
        tray=tray,
        platform=platform,
        config={
            "follow_mouse": True,
            "click_through": False,
            "window_snap": True,
        },
    )

    controller.tick()

    assert window.last_action == "move"
    assert window.last_target == (320.0, 220.0)
