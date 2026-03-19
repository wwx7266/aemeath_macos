from pathlib import Path

from setuptools import setup


ROOT = Path(__file__).parent.resolve()
RESOURCES_DIR = ROOT / "resources"

APP = ["app_launcher.py"]
DATA_FILES = [
    (
        "resources",
        [str(path.relative_to(ROOT)) for path in RESOURCES_DIR.rglob("*") if path.is_file()],
    )
]
OPTIONS = {
    "argv_emulation": False,
    "site_packages": True,
    "packages": [
        "ameath_app",
        "ameath_core",
        "ameath_platform_macos",
        "ameath_ui",
        "PySide6",
        "PIL",
    ],
    "includes": [
        "AppKit",
        "Quartz",
        "PySide6.QtCore",
        "PySide6.QtGui",
        "PySide6.QtWidgets",
    ],
    "plist": {
        "CFBundleName": "Ameath",
        "CFBundleDisplayName": "Ameath",
        "CFBundleIdentifier": "local.wwx.ameath",
        "CFBundleShortVersionString": "0.1.0",
        "CFBundleVersion": "0.1.0",
        "LSUIElement": True,
        "NSHighResolutionCapable": True,
    },
}


setup(
    name="Ameath",
    app=APP,
    data_files=DATA_FILES,
    options={"py2app": OPTIONS},
)
