from __future__ import annotations

from pathlib import Path

from PySide6.QtCore import QPoint, QSize, Qt
from PySide6.QtGui import QMovie
from PySide6.QtWidgets import QLabel, QWidget

from ameath_core.constants import SCALE_OPTIONS, TRANSPARENCY_OPTIONS

from .animation_player import AnimationPlayer


class PetWindow(QWidget):
    BASE_SIZE = 220.0

    def __init__(self, animation_player: AnimationPlayer):
        super().__init__()
        self.animation_player = animation_player
        self._position = (100.0, 100.0)
        self._drag_active = False
        self.last_action = "idle"
        self.last_target = self._position
        self._drag_offset = QPoint()
        self.scale_index = 2
        self.transparency_index = 3

        self.setWindowFlags(
            Qt.WindowType.FramelessWindowHint
            | Qt.WindowType.WindowStaysOnTopHint
            | Qt.WindowType.Window
        )
        self.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground, True)

        self.label = QLabel(self)
        self.label.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground, True)
        self.label.setMouseTracking(True)
        self.label.setAttribute(Qt.WidgetAttribute.WA_TransparentForMouseEvents, True)

        self.movie = QMovie(str(self.animation_player.resolve_action_path("idle")))
        self.movie.setScaledSize(QSize(int(self.BASE_SIZE), int(self.BASE_SIZE)))
        self.label.setMovie(self.movie)
        self.movie.start()
        self.resize(int(self.BASE_SIZE), int(self.BASE_SIZE))
        self.label.resize(int(self.BASE_SIZE), int(self.BASE_SIZE))
        self.move(100, 100)

    def get_position(self):
        return self._position

    def get_size(self):
        return (float(self.width()), float(self.height()))

    def is_drag_active(self) -> bool:
        return self._drag_active

    def apply_behavior(self, action: str, target_position):
        self.last_action = action
        self.last_target = target_position
        self._set_animation(self.animation_player.set_action(action))

    def move_to(self, position):
        self._position = (float(position[0]), float(position[1]))
        self.move(int(self._position[0]), int(self._position[1]))

    def set_scale(self, index: int):
        self.scale_index = int(index)
        scale = SCALE_OPTIONS[self.scale_index]
        size = int(self.BASE_SIZE * scale)
        self.resize(size, size)
        self.label.resize(size, size)
        self.movie.setScaledSize(QSize(size, size))

    def set_transparency(self, index: int):
        self.transparency_index = int(index)
        self.setWindowOpacity(TRANSPARENCY_OPTIONS[self.transparency_index])

    def _set_animation(self, path: Path) -> None:
        if self.movie.fileName() == str(path):
            return
        current_size = self.label.size()
        self.movie.stop()
        self.movie = QMovie(str(path))
        self.movie.setScaledSize(current_size)
        self.label.setMovie(self.movie)
        self.movie.start()

    def mousePressEvent(self, event):  # noqa: N802
        if event.button() == Qt.MouseButton.LeftButton:
            self._drag_active = True
            self._drag_offset = event.globalPosition().toPoint() - self.frameGeometry().topLeft()

    def mouseMoveEvent(self, event):  # noqa: N802
        if self._drag_active:
            next_pos = event.globalPosition().toPoint() - self._drag_offset
            self.move(next_pos)
            self._position = (float(next_pos.x()), float(next_pos.y()))

    def mouseReleaseEvent(self, event):  # noqa: N802
        if event.button() == Qt.MouseButton.LeftButton:
            self._drag_active = False

    def showEvent(self, event):  # noqa: N802
        super().showEvent(event)
        self.raise_()
