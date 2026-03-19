from __future__ import annotations

from PySide6.QtGui import QAction, QIcon
from PySide6.QtWidgets import QMenu, QSystemTrayIcon


class TrayController:
    def __init__(self, icon_path: str | None = None):
        self.last_config = None
        self._tray = QSystemTrayIcon(QIcon(icon_path) if icon_path else QIcon())
        self._menu = QMenu()
        self._tray.setContextMenu(self._menu)

    def icon(self):
        return self._tray.icon()

    def set_handlers(
        self,
        *,
        on_toggle_follow,
        on_toggle_click_through,
        on_toggle_snap,
        on_show_settings,
        on_quit,
    ):
        self._menu.clear()
        self._menu.addAction(QAction("Toggle Follow", self._menu, triggered=on_toggle_follow))
        self._menu.addAction(
            QAction("Toggle Click Through", self._menu, triggered=on_toggle_click_through)
        )
        self._menu.addAction(QAction("Toggle Snap", self._menu, triggered=on_toggle_snap))
        self._menu.addAction(QAction("Settings", self._menu, triggered=on_show_settings))
        self._menu.addSeparator()
        self._menu.addAction(QAction("Quit", self._menu, triggered=on_quit))

    def refresh(self, config):
        self.last_config = dict(config)

    def show(self):
        self._tray.show()

    def actions(self):
        return self._menu.actions()
