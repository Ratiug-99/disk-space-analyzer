import Foundation

struct ScanProgress: Sendable {
    var filesScanned: Int = 0
    var directoriesScanned: Int = 0
    var totalSize: UInt64 = 0
    var currentPath: String = ""
    var isComplete: Bool = false
    var error: String?

    var totalItems: Int { filesScanned + directoriesScanned }
}
