from ameath_platform_macos.window_bridge import WindowBridge


def test_window_bridge_tracks_click_through_state_without_native_window():
    bridge = WindowBridge()

    bridge.set_click_through(True)
    assert bridge.click_through_enabled is True

    bridge.set_click_through(False)
    assert bridge.click_through_enabled is False


class FakeNativeWindow:
    def __init__(self):
        self.ignores = None

    def setIgnoresMouseEvents_(self, enabled):
        self.ignores = enabled


class FakeWidget:
    def __init__(self, native_window):
        self.native_window = native_window


def test_window_bridge_applies_pending_state_after_attach():
    native_window = FakeNativeWindow()
    bridge = WindowBridge()

    bridge.set_click_through(True)
    bridge.attach_widget(FakeWidget(native_window))

    assert native_window.ignores is True
