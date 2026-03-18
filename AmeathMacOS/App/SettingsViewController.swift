import AppKit

final class SettingsViewController: NSViewController {
    private var settings: PetSettings
    private let onSave: (PetSettings) -> Void

    private lazy var scaleSlider = NSSlider(value: settings.scale, minValue: 0.5, maxValue: 2.0, target: self, action: #selector(scaleChanged))
    private lazy var opacitySlider = NSSlider(value: settings.opacity, minValue: 0.3, maxValue: 1.0, target: self, action: #selector(opacityChanged))
    private lazy var displayPriorityButton: NSPopUpButton = {
        let button = NSPopUpButton()
        button.addItems(withTitles: ["桌面", "悬浮", "屏保层"])
        button.target = self
        button.action = #selector(displayPriorityChanged)
        return button
    }()
    private lazy var followMouseButton = NSButton(checkboxWithTitle: "跟随鼠标", target: self, action: #selector(followMouseChanged))
    private lazy var clickThroughButton = NSButton(checkboxWithTitle: "鼠标穿透", target: self, action: #selector(clickThroughChanged))
    private lazy var screenSnapButton = NSButton(checkboxWithTitle: "窗口贴靠动画", target: self, action: #selector(screenSnapChanged))

    init(settings: PetSettings, onSave: @escaping (PetSettings) -> Void) {
        self.settings = settings
        self.onSave = onSave
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func loadView() {
        let stackView = NSStackView()
        stackView.orientation = .vertical
        stackView.spacing = 12
        stackView.edgeInsets = NSEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)

        stackView.addArrangedSubview(Self.row(label: "缩放", control: scaleSlider))
        stackView.addArrangedSubview(Self.row(label: "透明度", control: opacitySlider))
        stackView.addArrangedSubview(Self.row(label: "显示层级", control: displayPriorityButton))
        stackView.addArrangedSubview(followMouseButton)
        stackView.addArrangedSubview(clickThroughButton)
        stackView.addArrangedSubview(screenSnapButton)

        let container = NSView()
        container.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            stackView.topAnchor.constraint(equalTo: container.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])

        followMouseButton.state = settings.followMouse ? .on : .off
        clickThroughButton.state = settings.clickThrough ? .on : .off
        screenSnapButton.state = settings.screenSnapEnabled ? .on : .off

        switch settings.displayPriority {
        case .desktop:
            displayPriorityButton.selectItem(at: 0)
        case .floating:
            displayPriorityButton.selectItem(at: 1)
        case .screenSaver:
            displayPriorityButton.selectItem(at: 2)
        }

        view = container
    }

    private static func row(label: String, control: NSView) -> NSView {
        let title = NSTextField(labelWithString: label)
        let stack = NSStackView(views: [title, control])
        stack.orientation = .horizontal
        stack.distribution = .fillProportionally
        stack.spacing = 12
        return stack
    }

    @objc
    private func scaleChanged() {
        settings.scale = scaleSlider.doubleValue
        onSave(settings)
    }

    @objc
    private func opacityChanged() {
        settings.opacity = opacitySlider.doubleValue
        onSave(settings)
    }

    @objc
    private func displayPriorityChanged() {
        settings.displayPriority = switch displayPriorityButton.indexOfSelectedItem {
        case 0: .desktop
        case 2: .screenSaver
        default: .floating
        }
        onSave(settings)
    }

    @objc
    private func followMouseChanged() {
        settings.followMouse = followMouseButton.state == .on
        onSave(settings)
    }

    @objc
    private func clickThroughChanged() {
        settings.clickThrough = clickThroughButton.state == .on
        onSave(settings)
    }

    @objc
    private func screenSnapChanged() {
        settings.screenSnapEnabled = screenSnapButton.state == .on
        onSave(settings)
    }
}
