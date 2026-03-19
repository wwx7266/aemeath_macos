from pathlib import Path

from PySide6.QtCore import Qt
from PySide6.QtWidgets import QApplication

from ameath_ui.animation_player import AnimationPlayer
from ameath_ui.pet_window import PetWindow


def test_pet_window_is_not_tool_window(tmp_path: Path):
    app = QApplication.instance() or QApplication([])
    resources = tmp_path / "gifs"
    resources.mkdir()
    (resources / "idle1.gif").write_bytes(b"GIF89a")

    window = PetWindow(AnimationPlayer(resources))
    flags = window.windowFlags()

    assert bool(flags & Qt.WindowType.FramelessWindowHint)
    assert bool(flags & Qt.WindowType.WindowStaysOnTopHint)
    assert window.windowType() == Qt.WindowType.Window
    assert app is not None
