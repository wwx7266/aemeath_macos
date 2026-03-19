from __future__ import annotations


class WindowBridge:
    def __init__(self):
        self.click_through_enabled = False
        self._native_window = None
        self._widget = None

    def attach_widget(self, widget) -> None:
        self._widget = widget
        self._native_window = self._resolve_native_window(widget)
        if self._native_window is not None:
            self.set_click_through(self.click_through_enabled)
        else:
            self._apply_widget_fallback(bool(self.click_through_enabled))

    def set_click_through(self, enabled: bool) -> None:
        self.click_through_enabled = enabled
        self._apply_widget_fallback(bool(enabled))
        if self._native_window is None:
            return
        try:
            self._native_window.setIgnoresMouseEvents_(bool(enabled))
        except Exception:
            pass

    def _resolve_native_window(self, widget):
        direct_window = getattr(widget, "native_window", None)
        if direct_window is not None:
            return direct_window

        win_id = getattr(widget, "winId", lambda: None)()
        if win_id is None:
            return None
        try:
            from AppKit import NSApp

            return NSApp.windowWithWindowNumber_(int(win_id))
        except Exception:
            return None

    def _apply_widget_fallback(self, enabled: bool) -> None:
        if self._widget is None:
            return
        try:
            from PySide6.QtCore import Qt

            self._widget.setAttribute(
                Qt.WidgetAttribute.WA_TransparentForMouseEvents,
                enabled,
            )
        except Exception:
            pass

    def apply_topmost(self) -> None:
        if self._native_window is None:
            return
        try:
            from Quartz import kCGMaximumWindowLevel

            self._native_window.setLevel_(kCGMaximumWindowLevel)
        except Exception:
            try:
                self._native_window.setLevel_(3)
            except Exception:
                pass
