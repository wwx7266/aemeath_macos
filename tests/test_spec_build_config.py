from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def test_spec_excludes_webengine_modules():
    spec = (ROOT / "ameath_macos.spec").read_text(encoding="utf-8")

    assert "PySide6.QtWebEngineCore" in spec
    assert "PySide6.QtWebEngineWidgets" in spec
    assert "excludes=[" in spec


def test_py2app_build_excludes_large_unused_qt_content():
    setup_py2app = (ROOT / "setup_py2app.py").read_text(encoding="utf-8")

    expected_excludes = [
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
    ]

    for item in expected_excludes:
        assert item in setup_py2app


def test_trim_script_targets_large_qt_runtime_content():
    trim_script = (ROOT / "scripts" / "trim_app_bundle.py").read_text(encoding="utf-8")

    expected_patterns = [
        "Assistant.app",
        "Designer.app",
        "Linguist.app",
        "PySide6/Qt/qml",
        "QtWebEngine*.framework",
        "QtQuick*.framework",
        "QtQml*.framework",
        "QtWebEngine*.abi3.so",
        "QtQuick*.abi3.so",
        "*.pyi",
    ]

    for item in expected_patterns:
        assert item in trim_script
