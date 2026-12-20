import AppKit

/// Synthetic content for offline previews only. Never substitutes for a live frame.
enum PreviewScreens {
    static func image(_ index: Int, language: AppLanguage) -> NSImage {
        NSImage(size: NSSize(width: 390, height: 844), flipped: true) { box in
            let zh = language == .zh
            let colors: [[UInt32]] = [
                [0x81CBCD, 0xFDF3CF, 0x7FC6B6, 0x45938B, 0x256661, 0x113D41],
                [0x6D81CC, 0xFCCAB6, 0xEDAFB7, 0xBA779C, 0x785687, 0x3A315A],
                [0x4C91AC, 0xF6EBC0, 0xF9BC75, 0xD8835F, 0x954E45, 0x582F3A],
            ]
            let style = index % 3
            let palette = colors[style].map { WorkbenchTheme.color($0, $0) }
            NSGradient(starting: palette[0], ending: palette[1])?.draw(in: box, angle: 90)
            let sun = NSRect(x: [240,53,202][style], y: [313,340,278][style], width: 103, height: 103)
            NSColor.white.withAlphaComponent(0.20).setFill()
            NSBezierPath(ovalIn: sun.insetBy(dx: -20, dy: -20)).fill()
            NSColor.white.withAlphaComponent(0.86).setFill()
            NSBezierPath(ovalIn: sun).fill()
            for i in 0..<4 {
                let y = CGFloat(414 + i * 75)
                let rise = CGFloat((i + style).isMultiple(of: 2) ? 1 : -1)
                let wave = NSBezierPath()
                wave.move(to: NSPoint(x: 0, y: y - 45 * rise))
                wave.curve(to: NSPoint(x: 390, y: y + 44 * rise),
                           controlPoint1: NSPoint(x: 165, y: y - 150 * rise),
                           controlPoint2: NSPoint(x: 200, y: y + 100 * rise))
                wave.line(to: NSPoint(x: 390, y: box.height))
                wave.line(to: NSPoint(x: 0, y: box.height))
                wave.close()
                NSGraphicsContext.saveGraphicsState()
                wave.addClip()
                NSGradient(starting: palette[2+i], ending: palette[min(5, 3+i)])?.draw(
                    in: NSRect(x: 0, y: y-170, width: 390, height: 410), angle: 90)
                NSGraphicsContext.restoreGraphicsState()
            }
            let date = zh ? "12 月 17 日   星期四" : "Thursday, December 17"
            WorkbenchTheme.text(date, in: NSRect(x: 0, y: 98, width: 390, height: 30),
                                size: 19, weight: .medium, color: .white, alignment: .center)
            WorkbenchTheme.text(["09:41","13:20","17:36"][style],
                                in: NSRect(x: 0, y: 117, width: 390, height: 117),
                                size: 87, weight: .semibold, color: .white, alignment: .center)
            WorkbenchTheme.text(zh ? "离线示例  ·  \(index + 1)" : "Offline sample  ·  \(index + 1)",
                                in: NSRect(x: 0, y: 753, width: 390, height: 28),
                                size: 16, weight: .medium, color: .white, alignment: .center)
            NSColor.white.setFill()
            NSBezierPath(roundedRect: NSRect(x: 134, y: 821, width: 122, height: 5), xRadius: 3, yRadius: 3).fill()
            return true
        }
    }
}
