import Foundation

@MainActor
struct ScanResult {
    let rootNode: FileNode
    let totalSize: UInt64
    let fileCount: Int
    let directoryCount: Int
    let scanDuration: TimeInterval
    let categorySizes: [FileCategory: UInt64]
}
