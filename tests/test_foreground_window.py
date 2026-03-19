from ameath_platform_macos.foreground_window import ForegroundWindowProvider


class FakeApp:
    def __init__(self, pid, name):
        self._pid = pid
        self._name = name

    def processIdentifier(self):
        return self._pid

    def localizedName(self):
        return self._name


class FakeWorkspace:
    def __init__(self, app):
        self._app = app

    def frontmostApplication(self):
        return self._app


class FakeQuartz:
    kCGWindowOwnerPID = "kCGWindowOwnerPID"
    kCGWindowBounds = "kCGWindowBounds"
    kCGWindowName = "kCGWindowName"
    kCGWindowLayer = "kCGWindowLayer"


def test_provider_returns_matching_frontmost_window():
    provider = ForegroundWindowProvider(
        workspace=FakeWorkspace(FakeApp(42, "Preview")),
        quartz=FakeQuartz(),
    )

    provider._copy_window_info = lambda: [  # noqa: SLF001
        {
            "kCGWindowOwnerPID": 42,
            "kCGWindowBounds": {"X": 10, "Y": 20, "Width": 300, "Height": 200},
            "kCGWindowName": "Document",
        }
    ]

    result = provider.get_foreground_window()

    assert result is not None
    assert result.owner_name == "Preview"
    assert result.frame == (10.0, 20.0, 300.0, 200.0)


def test_provider_returns_none_when_no_matching_window():
    provider = ForegroundWindowProvider(
        workspace=FakeWorkspace(FakeApp(42, "Preview")),
        quartz=FakeQuartz(),
    )

    provider._copy_window_info = lambda: []  # noqa: SLF001

    assert provider.get_foreground_window() is None


def test_provider_ignores_input_method_windows():
    provider = ForegroundWindowProvider(
        workspace=FakeWorkspace(FakeApp(42, "PinyinIM")),
        quartz=FakeQuartz(),
    )

    provider._copy_window_info = lambda: [  # noqa: SLF001
        {
            "kCGWindowOwnerPID": 42,
            "kCGWindowBounds": {"X": 10, "Y": 20, "Width": 300, "Height": 200},
            "kCGWindowName": "CandidateWindow",
        }
    ]

    assert provider.get_foreground_window() is None


def test_provider_ignores_chinese_input_method_names():
    provider = ForegroundWindowProvider(
        workspace=FakeWorkspace(FakeApp(42, "搜狗输入法")),
        quartz=FakeQuartz(),
    )

    provider._copy_window_info = lambda: [  # noqa: SLF001
        {
            "kCGWindowOwnerPID": 42,
            "kCGWindowBounds": {"X": 10, "Y": 20, "Width": 300, "Height": 200},
            "kCGWindowName": "候选词窗口",
            "kCGWindowLayer": 0,
        }
    ]

    assert provider.get_foreground_window() is None


def test_provider_ignores_nonzero_layer_candidate_windows():
    provider = ForegroundWindowProvider(
        workspace=FakeWorkspace(FakeApp(42, "Preview")),
        quartz=FakeQuartz(),
    )

    provider._copy_window_info = lambda: [  # noqa: SLF001
        {
            "kCGWindowOwnerPID": 42,
            "kCGWindowBounds": {"X": 10, "Y": 20, "Width": 300, "Height": 200},
            "kCGWindowName": "输入法候选",
            "kCGWindowLayer": 27,
        }
    ]

    assert provider.get_foreground_window() is None
