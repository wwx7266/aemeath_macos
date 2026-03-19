from pathlib import Path

from setuptools import find_packages, setup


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
    "site_packages": False,
    "packages": [
        *find_packages(where="src"),
        "PySide6",
    ],
    "includes": [
        "AppKit",
        "Quartz",
        "PySide6.QtCore",
        "PySide6.QtGui",
        "PySide6.QtWidgets",
    ],
    "excludes": [
        "tkinter",
        "_tkinter",
        "PIL.ImageTk",
        "PIL._tkinter_finder",
        "PySide6.QtWebEngineCore",
        "PySide6.QtWebEngineWidgets",
        "PySide6.QtWebEngineQuick",
        "PySide6.QtQuick",
        "PySide6.QtQuickWidgets",
        "PySide6.QtQuickControls2",
        "PySide6.QtQml",
        "PySide6.QtQuick3D",
        "PySide6.QtCharts",
        "PySide6.QtDesigner",
        "PySide6.QtUiTools",
    ],
    "frameworks": [
        "/opt/miniconda3/lib/libffi.8.dylib",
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
    "iconfile": str(RESOURCES_DIR / "icons" / "Ameath.icns"),
}


setup(
    name="Ameath",
    app=APP,
    data_files=DATA_FILES,
    options={"py2app": OPTIONS},
    package_dir={"": "src"},
    packages=find_packages(where="src"),
    install_requires=[],
)
