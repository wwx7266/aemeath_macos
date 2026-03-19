from ameath_app.main import build_application


def test_main_builds_application_objects():
    bundle = build_application(test_mode=True)

    assert bundle.controller is not None
    assert bundle.window is not None
    assert bundle.platform is not None


def test_main_uses_loaded_config(monkeypatch):
    monkeypatch.setattr(
        "ameath_app.main.load_config",
        lambda: {
            "follow_mouse": True,
            "click_through": True,
            "window_snap": False,
            "launch_at_login": False,
            "scale_index": 2,
            "transparency_index": 3,
            "display_priority": 1,
        },
    )

    bundle = build_application(test_mode=True)

    assert bundle.controller.config["follow_mouse"] is True
    assert bundle.controller.config["click_through"] is True
    assert bundle.controller.config["window_snap"] is False
