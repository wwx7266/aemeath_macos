# -*- mode: python ; coding: utf-8 -*-

from pathlib import Path

from PyInstaller.utils.hooks import collect_data_files


project_dir = Path(SPECPATH).resolve()
resources_dir = project_dir / "resources"

datas = collect_data_files("PySide6")
for path in resources_dir.rglob("*"):
    if path.is_file():
        relative_parent = path.relative_to(project_dir).parent
        datas.append((str(path), str(relative_parent)))

hiddenimports = [
    "AppKit",
    "Quartz",
    "PySide6.QtCore",
    "PySide6.QtGui",
    "PySide6.QtWidgets",
]

a = Analysis(
    ["app_launcher.py"],
    pathex=[str(project_dir / "src"), str(project_dir)],
    binaries=[],
    datas=datas,
    hiddenimports=hiddenimports,
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[
        "PySide6.QtWebEngineCore",
        "PySide6.QtWebEngineWidgets",
        "PySide6.QtWebEngineQuick",
        "PySide6.QtQuick",
        "PySide6.QtQuickControls2",
        "PySide6.QtQml",
    ],
    noarchive=False,
    optimize=0,
)
pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    [],
    [],
    [],
    name="Ameath",
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=False,
    exclude_binaries=True,
)

coll = COLLECT(
    exe,
    a.binaries,
    a.datas,
    strip=False,
    upx=False,
    name="Ameath",
)

app = BUNDLE(
    coll,
    name="Ameath.app",
    icon=str(resources_dir / "icons" / "Ameath.icns"),
    bundle_identifier="local.wwx.ameath",
    info_plist={
        "CFBundleName": "Ameath",
        "CFBundleDisplayName": "Ameath",
        "CFBundleShortVersionString": "0.1.0",
        "CFBundleVersion": "0.1.0",
        "LSUIElement": True,
        "NSHighResolutionCapable": True,
    },
)
