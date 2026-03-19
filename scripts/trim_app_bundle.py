from __future__ import annotations

from pathlib import Path
import shutil
import sys


REMOVE_PATTERNS = [
    "Contents/Resources/lib/python3.13/PySide6/Assistant.app",
    "Contents/Resources/lib/python3.13/PySide6/Designer.app",
    "Contents/Resources/lib/python3.13/PySide6/Linguist.app",
    "Contents/Resources/lib/python3.13/PySide6/include",
    "Contents/Resources/lib/python3.13/PySide6/Qt/qml",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtWebEngine*.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtQuick*.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtQml*.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/Qt3D*.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtCharts*.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtDesigner*.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtUiTools.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtVirtualKeyboard*.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtLabs*.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtHttpServer.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtPdf*.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtWebChannelQuick.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtWebViewQuick.framework",
    "Contents/Resources/lib/python3.13/PySide6/Qt/lib/QtSvgWidgets.framework",
    "Contents/Resources/lib/python3.13/PySide6/*qml*",
    "Contents/Resources/lib/python3.13/PySide6/lrelease",
    "Contents/Resources/lib/python3.13/PySide6/lupdate",
    "Contents/Resources/lib/python3.13/PySide6/uic",
    "Contents/Resources/lib/python3.13/PySide6/rcc",
    "Contents/Resources/lib/python3.13/PySide6/qsb",
    "Contents/Resources/lib/python3.13/PySide6/qmllint",
    "Contents/Resources/lib/python3.13/PySide6/qmlls",
    "Contents/Resources/lib/python3.13/PySide6/qmlformat",
    "Contents/Resources/lib/python3.13/PySide6/balsam",
    "Contents/Resources/lib/python3.13/PySide6/balsamui",
    "Contents/Resources/lib/python3.13/PySide6/*.pyi",
    "Contents/Resources/lib/python3.13/PySide6/QtWebEngine*.abi3.so",
    "Contents/Resources/lib/python3.13/PySide6/QtQuick*.abi3.so",
    "Contents/Resources/lib/python3.13/PySide6/QtQml*.abi3.so",
    "Contents/Resources/lib/python3.13/PySide6/Qt3D*.abi3.so",
    "Contents/Resources/lib/python3.13/PySide6/QtCharts*.abi3.so",
    "Contents/Resources/lib/python3.13/PySide6/QtDesigner*.abi3.so",
    "Contents/Resources/lib/python3.13/PySide6/QtUiTools.abi3.so",
    "Contents/Resources/lib/python3.13/PySide6/QtHttpServer.abi3.so",
    "Contents/Resources/lib/python3.13/PySide6/QtPdf*.abi3.so",
    "Contents/Resources/lib/python3.13/PySide6/QtVirtualKeyboard*.abi3.so",
    "Contents/Resources/lib/python3.13/PySide6/QtLabs*.abi3.so",
]


def remove_path(path: Path) -> None:
    if not path.exists():
        return
    if path.is_dir() and not path.is_symlink():
        shutil.rmtree(path)
    else:
        path.unlink()


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: trim_app_bundle.py /path/to/Ameath.app", file=sys.stderr)
        return 1

    app_path = Path(sys.argv[1]).resolve()
    removed = 0
    for pattern in REMOVE_PATTERNS:
        for path in app_path.glob(pattern):
            remove_path(path)
            removed += 1
    print(f"trimmed {removed} paths from {app_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
