import AppKit

/// Visible only until the first USB device is detected.
final class ConnectionSteps: NSView {
    override var isFlipped: Bool { true }
    let guide = WorkbenchActionButton()
    private let title = WorkbenchStyle.label(size: 19, weight: .semibold)
    private let steps = (0..<3).map { _ in WorkbenchStyle.label(size: 13) }

    override init(frame: NSRect) {
        super.init(frame: frame)
        guide.appearanceStyle = .outline
        guide.symbolName = "book"
        guide.setAccessibilityIdentifier("connection-steps-guide")
        title.alignment = .center
        addSubview(title)
        for label in steps { addSubview(label) }
        addSubview(guide)
        localize()
    }
    required init?(coder: NSCoder) { fatalError() }

    func localize() {
        let zh = AppLanguageStore.shared.language == .zh
        title.stringValue = StringsWorkbench.current.noDevice
        guide.title = zh ? "查看连接指南" : "Connection guide"
        let lines = zh
            ? ["用数据线连接 Mac 和 iPhone。", "解锁 iPhone，在手机上确认信任此 Mac。", "允许 Mac 使用相机，等画面出现后设置输入。"]
            : ["Use a USB data cable to connect your iPhone.", "Unlock the phone and trust this Mac.", "Allow camera access, then set up input."]
        for (step, line) in zip(steps, lines) { step.stringValue = line }
    }
    override func layout() {
        super.layout()
        title.frame = NSRect(x: 8, y: 97, width: bounds.width - 16, height: 26)
        for (i, label) in steps.enumerated() {
            label.frame = NSRect(x: 73, y: 149 + i * 36, width: Int(bounds.width) - 93, height: 21)
        }
        guide.frame = NSRect(x: bounds.midX - 88, y: 272, width: 176, height: 35)
    }
    override func draw(_ dirtyRect: NSRect) {
        let panel = NSBezierPath(roundedRect: bounds.insetBy(dx: 12, dy: 9), xRadius: 20, yRadius: 20)
        NSGraphicsContext.saveGraphicsState()
        let shadow = NSShadow()
        shadow.shadowBlurRadius = 10
        shadow.shadowOffset = NSSize(width: 0, height: -3)
        shadow.shadowColor = NSColor.black.withAlphaComponent(0.065)
        shadow.set()
        WorkbenchTheme.paper.setFill()
        panel.fill()
        NSGraphicsContext.restoreGraphicsState()
        WorkbenchTheme.line.setStroke()
        panel.stroke()
        let badge = NSRect(x: bounds.midX - 26, y: 31, width: 52, height: 52)
        WorkbenchTheme.accentFill.setFill()
        NSBezierPath(roundedRect: badge, xRadius: 15, yRadius: 15).fill()
        WorkbenchTheme.symbol("iphone", in: badge.insetBy(dx: 11, dy: 11), color: WorkbenchTheme.accent)
        for (i, label) in steps.enumerated() {
            let number = NSRect(x: 41, y: label.frame.minY - 2, width: 22, height: 22)
            WorkbenchTheme.accentFill.setFill()
            NSBezierPath(ovalIn: number).fill()
            WorkbenchTheme.text("\(i+1)", in: number.offsetBy(dx: 0, dy: 3), size: 12, weight: .semibold,
                                color: WorkbenchTheme.accent, alignment: .center)
        }
    }
}
