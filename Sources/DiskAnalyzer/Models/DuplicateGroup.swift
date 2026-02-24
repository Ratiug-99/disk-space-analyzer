import Foundation

struct DuplicateGroup: Identifiable, Sendable {
    let id = UUID()
    let hash: String
    let fileSize: UInt64
    let urls: [URL]

    var totalWastedSpace: UInt64 {
        fileSize * UInt64(urls.count - 1)
    }

    var count: Int { urls.count }
}
