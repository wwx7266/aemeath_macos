import sys
from pathlib import Path

from ameath_core.paths import resource_root, runtime_asset_root


def test_resource_root_prefers_explicit_base_dir(tmp_path: Path):
    base_dir = tmp_path / "bundle-resources"
    base_dir.mkdir()

    resolved = resource_root(base_dir)

    assert resolved == base_dir


def test_resource_root_prefers_pyinstaller_meipass(monkeypatch, tmp_path: Path):
    meipass = tmp_path / "bundle-root"
    resources = meipass / "resources"
    resources.mkdir(parents=True)

    monkeypatch.setattr(sys, "_MEIPASS", str(meipass), raising=False)
    resolved = resource_root()

    assert resolved == resources


def test_resource_root_prefers_project_resources_before_nsbundle(tmp_path: Path, monkeypatch):
    project_root = tmp_path / "project"
    source_file = project_root / "src" / "ameath_core" / "paths.py"
    source_file.parent.mkdir(parents=True)
    source_file.write_text("", encoding="utf-8")
    (project_root / "resources").mkdir()

    monkeypatch.setattr("ameath_core.paths.__file__", str(source_file))
    resolved = resource_root()

    assert resolved == project_root / "resources"


def test_runtime_asset_root_prefers_py2app_nested_resources(tmp_path: Path, monkeypatch):
    bundle_root = tmp_path / "Ameath.app" / "Contents" / "Resources"
    nested_resources = bundle_root / "resources"
    nested_resources.mkdir(parents=True)
    (nested_resources / "tray_icon.png").write_text("", encoding="utf-8")
    (nested_resources / "idle1.gif").write_text("", encoding="utf-8")

    source_file = bundle_root / "lib" / "python3.13" / "ameath_core" / "paths.py"
    source_file.parent.mkdir(parents=True)
    source_file.write_text("", encoding="utf-8")
    monkeypatch.setattr("ameath_core.paths.__file__", str(source_file))

    class FakeBundle:
        def resourcePath(self):
            return str(bundle_root)

    class FakeNSBundle:
        @staticmethod
        def mainBundle():
            return FakeBundle()

    monkeypatch.setitem(sys.modules, "AppKit", type("FakeAppKit", (), {"NSBundle": FakeNSBundle}))

    assert runtime_asset_root() == nested_resources
