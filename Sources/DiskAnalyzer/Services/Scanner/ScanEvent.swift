import Foundation

enum ScanEvent: Sendable {
    case fileFound(url: URL, size: UInt64, isDirectory: Bool, modDate: Date?, createDate: Date?)
    case directoryEntered(url: URL)
    case error(path: String, message: String)
    case completed
}
