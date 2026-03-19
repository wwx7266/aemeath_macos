from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

from PySide6.QtCore import QTimer
from PySide6.QtGui import QCursor, QGuiApplication
from PySide6.QtWidgets import QApplication

from ameath_app.app_controller import AppController
from ameath_core.behavior import BehaviorEngine
from ameath_core.config import load_config, save_config
from ameath_core.constants import DEFAULT_CONFIG
from ameath_core.paths import runtime_asset_root
from ameath_platform_macos.foreground_window import ForegroundWindowProvider
from ameath_platform_macos.login_items import LoginItemsController
from ameath_platform_macos.window_bridge import WindowBridge
from ameath_ui.animation_player import AnimationPlayer
from ameath_ui.pet_window import PetWindow
from ameath_ui.settings_dialog import SettingsDialog
from ameath_ui.tray_controller import TrayController


class MacOSPlatform:
    def __init__(self, window_bridge: WindowBridge, foreground_provider: ForegroundWindowProvider):
        self.window_bridge = window_bridge
        self.foreground_provider = foreground_provider

    def get_mouse_position(self):
        pos = QCursor.pos()
        return (float(pos.x()), float(pos.y()))

    def get_movement_bounds(self):
        screen = QGuiApplication.primaryScreen()
        if screen is None:
            return None
        geometry = screen.availableGeometry()
        return (
            float(geometry.x()),
            float(geometry.y()),
            float(geometry.x() + geometry.width()),
            float(geometry.y() + geometry.height()),
        )

    def get_foreground_window(self):
        return self.foreground_provider.get_foreground_window()

    def set_click_through(self, enabled: bool) -> None:
        self.window_bridge.set_click_through(enabled)


@dataclass
class ApplicationBundle:
    app: QApplication | None
    controller: AppController
    window: PetWindow
    tray: TrayController
    platform: MacOSPlatform
    animation_player: AnimationPlayer
    settings_dialog: SettingsDialog
    timer: QTimer | None


def build_application(test_mode: bool = False) -> ApplicationBundle:
    app = QApplication.instance()
    if app is None:
        app = QApplication([])
    config = DEFAULT_CONFIG.copy()
    config.update(load_config())
    resources_dir = runtime_asset_root()
    tray_icon_path = resources_dir / "tray_icon.png"
    animation_player = AnimationPlayer(resources_dir)
    window = PetWindow(animation_player)
    window_bridge = WindowBridge()
    window_bridge.attach_widget(window)
    window_bridge.apply_topmost()
    window_bridge.set_click_through(config.get("click_through", False))
    tray = TrayController(str(tray_icon_path) if tray_icon_path.exists() else None)
    platform = MacOSPlatform(window_bridge, ForegroundWindowProvider())
    controller = AppController(
        engine=BehaviorEngine(),
        window=window,
        tray=tray,
        platform=platform,
        config=config,
        save_config=save_config,
    )
    controller.set_scale_index(config.get("scale_index", 2), persist=False)
    controller.set_transparency_index(config.get("transparency_index", 3), persist=False)
    settings_dialog = SettingsDialog(config)
    settings_dialog.bind_controller(controller)
    LoginItemsController().set_enabled(config.get("launch_at_login", False))
    timer = None
    if not test_mode:
        timer = QTimer()
        timer.timeout.connect(controller.tick)
        timer.start(16)
        tray.set_handlers(
            on_toggle_follow=controller.toggle_follow_mouse,
            on_toggle_click_through=controller.toggle_click_through,
            on_toggle_snap=controller.toggle_window_snap,
            on_show_settings=settings_dialog.show,
            on_quit=app.quit,
        )
        tray.show()
        window.show()
        app.processEvents()
        window_bridge.attach_widget(window)
        window_bridge.apply_topmost()
        window_bridge.set_click_through(config.get("click_through", False))
    return ApplicationBundle(
        app=app,
        controller=controller,
        window=window,
        tray=tray,
        platform=platform,
        animation_player=animation_player,
        settings_dialog=settings_dialog,
        timer=timer,
    )


def main() -> int:
    bundle = build_application(test_mode=False)
    return bundle.app.exec()


if __name__ == "__main__":
    raise SystemExit(main())
