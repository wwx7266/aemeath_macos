from pathlib import Path

from PySide6.QtWidgets import QApplication

from ameath_ui.tray_controller import TrayController


def test_tray_controller_uses_icon_when_path_exists(tmp_path: Path):
    app = QApplication.instance() or QApplication([])
    icon_path = tmp_path / "tray.png"
    icon_path.write_bytes(
        bytes.fromhex(
            "89504E470D0A1A0A0000000D49484452000000010000000108060000001F15C489"
            "0000000D49444154789C6360606060000000050001A5F645400000000049454E44AE426082"
        )
    )

    tray = TrayController(str(icon_path))

    assert not tray.icon().isNull()
    assert app is not None
