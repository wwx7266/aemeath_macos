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
    def __init__(self):
        self.scale_index = None
        self.transparency_index = None

    def get_position(self):
        return (100.0, 100.0)

    def get_size(self):
        return (220.0, 220.0)

    def is_drag_active(self):
        return False

    def apply_behavior(self, action, target_position):
        self.action = action

    def set_scale(self, index):
        self.scale_index = index

    def set_transparency(self, index):
        self.transparency_index = index


class FakeTray:
    def refresh(self, config):
        self.config = dict(config)


class FakePlatform:
    def get_mouse_position(self):
        return (100.0, 100.0)

    def get_foreground_window(self):
        return None

    def get_movement_bounds(self):
        return (0.0, 0.0, 1440.0, 900.0)

    def set_click_through(self, enabled):
        self.enabled = enabled


def test_set_scale_updates_window_and_persists():
    saved = []
    window = FakeWindow()
    controller = AppController(
        engine=FakeEngine(),
        window=window,
        tray=FakeTray(),
        platform=FakePlatform(),
        config={"scale_index": 2, "transparency_index": 3},
        save_config=saved.append,
    )

    controller.set_scale_index(1)

    assert controller.config["scale_index"] == 1
    assert window.scale_index == 1
    assert saved[-1]["scale_index"] == 1


def test_set_transparency_updates_window_and_persists():
    saved = []
    window = FakeWindow()
    controller = AppController(
        engine=FakeEngine(),
        window=window,
        tray=FakeTray(),
        platform=FakePlatform(),
        config={"scale_index": 2, "transparency_index": 3},
        save_config=saved.append,
    )

    controller.set_transparency_index(1)

    assert controller.config["transparency_index"] == 1
    assert window.transparency_index == 1
    assert saved[-1]["transparency_index"] == 1
