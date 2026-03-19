from PySide6.QtWidgets import QApplication

from ameath_ui.settings_dialog import SettingsDialog


class FakeController:
    def __init__(self):
        self.show_calls = 0
        self.follow_calls = 0
        self.click_calls = 0
        self.snap_calls = 0
        self.scale_calls = []
        self.transparency_calls = []

    def show_settings(self):
        self.show_calls += 1

    def toggle_follow_mouse(self):
        self.follow_calls += 1

    def toggle_click_through(self):
        self.click_calls += 1

    def toggle_window_snap(self):
        self.snap_calls += 1

    def set_scale_index(self, index):
        self.scale_calls.append(index)

    def set_transparency_index(self, index):
        self.transparency_calls.append(index)


def test_settings_dialog_toggle_bindings_call_controller():
    app = QApplication.instance() or QApplication([])
    controller = FakeController()
    dialog = SettingsDialog(
        {"follow_mouse": False, "click_through": False, "window_snap": True}
    )

    dialog.bind_controller(controller)
    dialog.follow_checkbox.click()
    dialog.click_through_checkbox.click()
    dialog.snap_checkbox.click()

    assert controller.follow_calls == 1
    assert controller.click_calls == 1
    assert controller.snap_calls == 1
    assert app is not None


def test_settings_dialog_scale_and_transparency_bindings_call_controller():
    app = QApplication.instance() or QApplication([])
    controller = FakeController()
    dialog = SettingsDialog(
        {"follow_mouse": False, "click_through": False, "window_snap": True}
    )

    dialog.bind_controller(controller)
    dialog.scale_combo.setCurrentIndex(1)
    dialog.transparency_combo.setCurrentIndex(0)

    assert controller.scale_calls[-1] == 1
    assert controller.transparency_calls[-1] == 0
    assert app is not None
