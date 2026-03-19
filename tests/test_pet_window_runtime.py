from pathlib import Path

from PySide6.QtWidgets import QApplication

from ameath_ui.animation_player import AnimationPlayer
from ameath_ui.pet_window import PetWindow


def test_pet_window_move_to_updates_position(tmp_path: Path):
    app = QApplication.instance() or QApplication([])
    resources = tmp_path / "gifs"
    resources.mkdir()
    (resources / "idle1.gif").write_bytes(b"GIF89a")

    window = PetWindow(AnimationPlayer(resources))
    window.move_to((150.0, 175.0))

    assert window.get_position() == (150.0, 175.0)
    assert app is not None
