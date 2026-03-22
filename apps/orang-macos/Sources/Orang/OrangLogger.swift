import Foundation
import OSLog

enum OrangLogger {
    private static let log = Logger(subsystem: "local.orang.desktop", category: "app")

    static func info(_ message: String) {
        log.info("\(message, privacy: .public)")
    }

    static func error(_ message: String) {
        log.error("\(message, privacy: .public)")
    }

    static func debug(_ message: String) {
        log.debug("\(message, privacy: .public)")
    }
}
