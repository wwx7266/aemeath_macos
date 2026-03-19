from PySide6.QtWidgets import QApplication

from ameath_ui.tray_controller import TrayController


def test_tray_controller_includes_settings_action():
    app = QApplication.instance() or QApplication([])
    tray = TrayController()

    tray.set_handlers(
        on_toggle_follow=lambda: None,
        on_toggle_click_through=lambda: None,
        on_toggle_snap=lambda: None,
        on_show_settings=lambda: None,
        on_quit=lambda: None,
    )

    labels = [action.text() for action in tray.actions()]

    assert "Settings" in labels
    assert app is not None
