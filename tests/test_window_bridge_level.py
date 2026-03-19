from ameath_platform_macos.window_bridge import WindowBridge


class FakeNativeWindow:
    def __init__(self):
        self.level = None

    def setLevel_(self, level):
        self.level = level

    def setIgnoresMouseEvents_(self, enabled):
        self.ignores = enabled


def test_window_bridge_can_apply_topmost_level():
    native = FakeNativeWindow()
    bridge = WindowBridge()
    bridge._native_window = native  # noqa: SLF001

    bridge.apply_topmost()

    assert native.level is not None
