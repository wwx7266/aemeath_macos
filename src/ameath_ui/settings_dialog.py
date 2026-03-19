from __future__ import annotations

from PySide6.QtCore import Qt
from PySide6.QtWidgets import QCheckBox, QComboBox, QDialog, QFormLayout, QLabel, QVBoxLayout

from ameath_core.constants import SCALE_OPTIONS, TRANSPARENCY_OPTIONS


class SettingsDialog(QDialog):
    def __init__(self, config: dict):
        super().__init__()
        self.config = config
        self.setWindowTitle("Ameath Settings")
        self.setModal(False)
        layout = QVBoxLayout(self)
        form = QFormLayout()
        self.follow_checkbox = QCheckBox()
        self.follow_checkbox.setChecked(config.get("follow_mouse", False))
        self.click_through_checkbox = QCheckBox()
        self.click_through_checkbox.setChecked(config.get("click_through", False))
        self.snap_checkbox = QCheckBox()
        self.snap_checkbox.setChecked(config.get("window_snap", True))
        self.scale_combo = QComboBox()
        for scale in SCALE_OPTIONS:
            self.scale_combo.addItem(f"{scale:.1f}x")
        self.scale_combo.setCurrentIndex(config.get("scale_index", 2))
        self.transparency_combo = QComboBox()
        for opacity in TRANSPARENCY_OPTIONS:
            self.transparency_combo.addItem(f"{int(opacity * 100)}%")
        self.transparency_combo.setCurrentIndex(config.get("transparency_index", 3))
        form.addRow("Follow Mouse", self.follow_checkbox)
        form.addRow("Click Through", self.click_through_checkbox)
        form.addRow("Window Snap", self.snap_checkbox)
        form.addRow("Scale", self.scale_combo)
        form.addRow("Opacity", self.transparency_combo)
        layout.addLayout(form)
        layout.addWidget(
            QLabel(
                "Window snap may require macOS Accessibility permission.",
                self,
                alignment=Qt.AlignmentFlag.AlignLeft,
            )
        )

    def bind_controller(self, controller) -> None:
        self.follow_checkbox.clicked.connect(lambda: controller.toggle_follow_mouse())
        self.click_through_checkbox.clicked.connect(
            lambda: controller.toggle_click_through()
        )
        self.snap_checkbox.clicked.connect(lambda: controller.toggle_window_snap())
        self.scale_combo.currentIndexChanged.connect(controller.set_scale_index)
        self.transparency_combo.currentIndexChanged.connect(
            controller.set_transparency_index
        )
