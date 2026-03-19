from ameath_app.app_controller import AppController
from ameath_core.models import RuntimeOutput


class FakeEngine:
    def tick(self, runtime):
        return RuntimeOutput(
            state="wander",
            target_position=(100.0, 100.0),
            animation_action="idle",
        )


class FakeWindow:
    def get_position(self):
        return (100.0, 100.0)

    def is_drag_active(self):
        return False

    def apply_behavior(self, action, target_position):
        self.last_action = action


class FakeTray:
    def refresh(self, config):
        self.last_config = dict(config)


class FakePlatform:
    def get_mouse_position(self):
        return (100.0, 100.0)

    def get_foreground_window(self):
        return None

    def set_click_through(self, enabled):
        self.click_through = enabled


def test_toggle_click_through_updates_config_and_persists():
    saved = []
    controller = AppController(
        engine=FakeEngine(),
        window=FakeWindow(),
        tray=FakeTray(),
        platform=FakePlatform(),
        config={"click_through": False, "window_snap": True, "follow_mouse": True},
        save_config=saved.append,
    )

    controller.toggle_click_through()

    assert controller.config["click_through"] is True
    assert saved[-1]["click_through"] is True


def test_toggle_follow_mouse_updates_config_and_persists():
    saved = []
    controller = AppController(
        engine=FakeEngine(),
        window=FakeWindow(),
        tray=FakeTray(),
        platform=FakePlatform(),
        config={"click_through": False, "window_snap": True, "follow_mouse": False},
        save_config=saved.append,
    )

    controller.toggle_follow_mouse()

    assert controller.config["follow_mouse"] is True
    assert saved[-1]["follow_mouse"] is True
