import Foundation

struct FilterCriteria: Equatable {
    var selectedCategories: Set<FileCategory> = []
    var minimumSize: UInt64? = nil
    var modifiedAfter: Date? = nil
    var modifiedBefore: Date? = nil
    var searchText: String = ""

    var isActive: Bool {
        !selectedCategories.isEmpty || minimumSize != nil ||
        modifiedAfter != nil || modifiedBefore != nil || !searchText.isEmpty
    }

    @MainActor
    func matches(_ node: FileNode) -> Bool {
        if !selectedCategories.isEmpty && !selectedCategories.contains(node.category) {
            return false
        }
        if let minSize = minimumSize, node.totalSize < minSize {
            return false
        }
        if let after = modifiedAfter, let date = node.modificationDate, date < after {
            return false
        }
        if let before = modifiedBefore, let date = node.modificationDate, date > before {
            return false
        }
        if !searchText.isEmpty {
            return node.name.localizedCaseInsensitiveContains(searchText)
        }
        return true
    }
}
