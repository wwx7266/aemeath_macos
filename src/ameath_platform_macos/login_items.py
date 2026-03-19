from __future__ import annotations


class LoginItemsController:
    def __init__(self):
        self.enabled = False

    def set_enabled(self, enabled: bool) -> None:
        self.enabled = enabled
