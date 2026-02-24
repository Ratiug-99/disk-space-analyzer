import Foundation

struct CleanupAction: Sendable {
    let originalURL: URL
    let trashedURL: URL
    let fileSize: UInt64
    let timestamp: Date

    init(originalURL: URL, trashedURL: URL, fileSize: UInt64) {
        self.originalURL = originalURL
        self.trashedURL = trashedURL
        self.fileSize = fileSize
        self.timestamp = Date()
    }
}
