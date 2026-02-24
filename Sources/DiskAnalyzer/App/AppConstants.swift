import Foundation

enum AppConstants {
    static let appName = "DiskAnalyzer"
    static let scanThrottleInterval: TimeInterval = 0.05 // 50ms
    static let partialHashSize = 4096 // 4KB for partial hash
    static let fullHashChunkSize = 1_048_576 // 1MB chunks for full hash
    static let minimumDuplicateSize: UInt64 = 1024 // Skip files < 1KB for duplicates
    static let treemapMinRectSize: CGFloat = 2.0
    static let recentDirectoriesKey = "recentDirectories"
    static let maxRecentDirectories = 10
    static let bookmarksKey = "securityScopedBookmarks"
}
