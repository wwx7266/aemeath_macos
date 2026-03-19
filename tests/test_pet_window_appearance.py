from pathlib import Path

from PySide6.QtWidgets import QApplication

from ameath_core.constants import SCALE_OPTIONS, TRANSPARENCY_OPTIONS
from ameath_ui.animation_player import AnimationPlayer
from ameath_ui.pet_window import PetWindow


def test_pet_window_applies_scale_and_transparency(tmp_path: Path):
    app = QApplication.instance() or QApplication([])
    resources = tmp_path / "gifs"
    resources.mkdir()
    (resources / "idle1.gif").write_bytes(b"GIF89a")

    window = PetWindow(AnimationPlayer(resources))
    window.set_scale(0)
    window.set_transparency(1)

    assert window.get_size()[0] == 220.0 * SCALE_OPTIONS[0]
    assert window.windowOpacity() == TRANSPARENCY_OPTIONS[1]
    assert window.movie.scaledSize().width() == int(220.0 * SCALE_OPTIONS[0])
    assert window.movie.scaledSize().height() == int(220.0 * SCALE_OPTIONS[0])
    assert app is not None
