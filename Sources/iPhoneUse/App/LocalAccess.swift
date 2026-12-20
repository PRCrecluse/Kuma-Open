import Foundation

/// A desktop launch should never expose a control socket implicitly.
enum LocalAccess {
    static func requested(arguments: [String]) -> Bool {
        arguments.contains("--local-api") && !arguments.contains("--workbench-preview") && !arguments.contains("--offline")
    }

    static let enabled = requested(arguments: Array(CommandLine.arguments.dropFirst()))
    static let port: UInt16 = {
        if let raw = ProcessInfo.processInfo.environment["KUMA_OPEN_PORT"] ?? ProcessInfo.processInfo.environment["TAPLINE_OPEN_PORT"],
            let value = UInt16(raw), value > 0 { return value }
        return 17494
    }()
}
