import Foundation

@MainActor
final class FileNode: Identifiable, @preconcurrency Hashable {
    nonisolated let id = UUID()
    let url: URL
    let name: String
    let isDirectory: Bool
    private(set) var fileSize: UInt64
    private(set) var totalSize: UInt64
    let category: FileCategory
    let modificationDate: Date?
    let creationDate: Date?

    weak var parent: FileNode?
    private(set) var children: [FileNode]

    var isExpanded: Bool = false

    init(
        url: URL,
        isDirectory: Bool,
        fileSize: UInt64 = 0,
        modificationDate: Date? = nil,
        creationDate: Date? = nil,
        children: [FileNode] = []
    ) {
        self.url = url
        self.name = url.lastPathComponent
        self.isDirectory = isDirectory
        self.fileSize = fileSize
        self.totalSize = fileSize
        self.category = isDirectory ? .other : FileCategoryMapping.category(for: url)
        self.modificationDate = modificationDate
        self.creationDate = creationDate
        self.children = children

        for child in children {
            child.parent = self
        }
    }

    func addChild(_ child: FileNode) {
        children.append(child)
        child.parent = self
    }

    func removeChild(_ child: FileNode) {
        children.removeAll { $0 === child }
        child.parent = nil
    }

    func recalculateSize() {
        if isDirectory {
            totalSize = children.reduce(0) { $0 + $1.totalSize }
        } else {
            totalSize = fileSize
        }
    }

    func recalculateSizeRecursive() {
        for child in children {
            child.recalculateSizeRecursive()
        }
        recalculateSize()
    }

    var sortedChildren: [FileNode] {
        children.sorted { $0.totalSize > $1.totalSize }
    }

    var depth: Int {
        var d = 0
        var current = parent
        while current != nil {
            d += 1
            current = current?.parent
        }
        return d
    }

    var path: [FileNode] {
        var result = [self]
        var current = parent
        while let p = current {
            result.insert(p, at: 0)
            current = p.parent
        }
        return result
    }

    var fileCount: Int {
        if !isDirectory { return 1 }
        return children.reduce(0) { $0 + $1.fileCount }
    }

    var directoryCount: Int {
        if !isDirectory { return 0 }
        return children.reduce(1) { $0 + $1.directoryCount }
    }

    func flatFiles() -> [FileNode] {
        if !isDirectory { return [self] }
        return children.flatMap { $0.flatFiles() }
    }

    // MARK: - Hashable

    nonisolated func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    nonisolated static func == (lhs: FileNode, rhs: FileNode) -> Bool {
        lhs.id == rhs.id
    }
}
