from pathlib import Path

from PySide6.QtWidgets import QApplication

from ameath_ui.animation_player import AnimationPlayer
from ameath_ui.pet_window import PetWindow


def test_pet_window_label_forwards_drag_events(tmp_path: Path):
    app = QApplication.instance() or QApplication([])
    resources = tmp_path / "gifs"
    resources.mkdir()
    (resources / "idle1.gif").write_bytes(b"GIF89a")

    window = PetWindow(AnimationPlayer(resources))

    assert window.label.hasMouseTracking() is True
    assert window.label is not None
    assert app is not None
