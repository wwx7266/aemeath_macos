from ameath_app.main import build_application


def test_build_application_applies_initial_click_through(monkeypatch):
    applied = []

    monkeypatch.setattr(
        "ameath_app.main.load_config",
        lambda: {
            "follow_mouse": True,
            "click_through": True,
            "window_snap": True,
            "launch_at_login": False,
            "scale_index": 2,
            "transparency_index": 3,
            "display_priority": 1,
        },
    )

    original_set = None

    def capture(self, enabled):
        applied.append(enabled)
        if original_set is not None:
            original_set(self, enabled)

    from ameath_platform_macos.window_bridge import WindowBridge

    original_set = WindowBridge.set_click_through
    monkeypatch.setattr(WindowBridge, "set_click_through", capture)

    build_application(test_mode=True)

    assert applied[-1] is True


def test_build_application_applies_initial_scale_and_transparency(monkeypatch):
    monkeypatch.setattr(
        "ameath_app.main.load_config",
        lambda: {
            "follow_mouse": True,
            "click_through": False,
            "window_snap": True,
            "launch_at_login": False,
            "scale_index": 1,
            "transparency_index": 0,
            "display_priority": 1,
        },
    )

    bundle = build_application(test_mode=True)

    assert bundle.window.scale_index == 1
    assert bundle.window.transparency_index == 0
