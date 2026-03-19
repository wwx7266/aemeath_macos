from __future__ import annotations

try:
    from AppKit import NSWorkspace
except Exception:  # pragma: no cover - native import availability varies
    NSWorkspace = None
try:
    import Quartz
except Exception:  # pragma: no cover - native import availability varies
    Quartz = None

from ameath_core.models import ForegroundWindow


class ForegroundWindowProvider:
    IGNORED_OWNER_KEYWORDS = (
        "input",
        "ime",
        "pinyin",
        "candidate",
        "输入法",
        "拼音",
        "搜狗",
        "候选",
    )
    IGNORED_WINDOW_KEYWORDS = (
        "candidate",
        "input",
        "ime",
        "keyboard",
        "输入法",
        "候选",
        "拼音",
        "联想",
    )

    def __init__(self, workspace=None, quartz=None):
        self.workspace = workspace
        self.quartz = quartz

    def get_foreground_window(self):
        workspace_api = self.workspace
        if workspace_api is None:
            if NSWorkspace is None:
                return None
            workspace_api = NSWorkspace.sharedWorkspace()

        app = workspace_api.frontmostApplication()
        if app is None:
            return None
        try:
            pid = int(app.processIdentifier())
            owner_name = str(app.localizedName() or "Unknown")
            if self._should_ignore_owner(owner_name):
                return None
            window_info = self._copy_window_info()
            if not window_info:
                return None
            for window in window_info:
                if int(window.get(self._quartz_attr("kCGWindowOwnerPID"), -1)) != pid:
                    continue
                layer = int(window.get(self._quartz_attr("kCGWindowLayer"), 0) or 0)
                if layer != 0:
                    continue
                window_name = str(window.get(self._quartz_attr("kCGWindowName"), "") or "")
                if self._should_ignore_window(window_name):
                    continue
                bounds = window.get(self._quartz_attr("kCGWindowBounds")) or {}
                width = float(bounds.get("Width", 0.0))
                height = float(bounds.get("Height", 0.0))
                if width <= 0.0 or height <= 0.0:
                    continue
                return ForegroundWindow(
                    frame=(
                        float(bounds.get("X", 0.0)),
                        float(bounds.get("Y", 0.0)),
                        width,
                        height,
                    ),
                    owner_name=owner_name,
                )
            return None
        except Exception:
            return None

    def _copy_window_info(self):
        quartz_api = self.quartz or Quartz
        if quartz_api is None:
            return []
        return quartz_api.CGWindowListCopyWindowInfo(
            quartz_api.kCGWindowListOptionOnScreenOnly,
            quartz_api.kCGNullWindowID,
        )

    def _quartz_attr(self, name: str):
        quartz_api = self.quartz or Quartz
        return getattr(quartz_api, name)

    def _should_ignore_owner(self, owner_name: str) -> bool:
        lowered = owner_name.lower()
        return any(keyword in lowered for keyword in self.IGNORED_OWNER_KEYWORDS)

    def _should_ignore_window(self, window_name: str) -> bool:
        lowered = window_name.lower()
        return any(keyword in lowered for keyword in self.IGNORED_WINDOW_KEYWORDS)
