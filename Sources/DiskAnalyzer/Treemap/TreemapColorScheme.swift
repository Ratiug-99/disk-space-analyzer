import SwiftUI

@MainActor
enum TreemapColorScheme {

    static func color(for node: FileNode, isHovered: Bool = false, isSelected: Bool = false) -> Color {
        let base = baseColor(for: node)

        if isSelected {
            return base.opacity(0.9)
        }
        if isHovered {
            return base.opacity(0.75)
        }
        return base
    }

    static func borderColor(for node: FileNode, isSelected: Bool) -> Color {
        isSelected ? .white : .black.opacity(0.3)
    }

    // MARK: - Private

    private static func baseColor(for node: FileNode) -> Color {
        if !node.isDirectory {
            return node.category.color
        }
        return directoryColor(for: node)
    }

    /// Directories use a desaturated/lighter version of their dominant child category color.
    private static func directoryColor(for node: FileNode) -> Color {
        var categorySizes: [FileCategory: UInt64] = [:]
        for child in node.children {
            let cat = child.isDirectory ? dominantCategory(of: child) : child.category
            categorySizes[cat, default: 0] += child.totalSize
        }

        guard let dominant = categorySizes.max(by: { $0.value < $1.value })?.key else {
            return FileCategory.other.color.opacity(0.6)
        }

        return dominant.color.opacity(0.6)
    }

    private static func dominantCategory(of node: FileNode) -> FileCategory {
        if !node.isDirectory { return node.category }

        var categorySizes: [FileCategory: UInt64] = [:]
        for file in node.flatFiles() {
            categorySizes[file.category, default: 0] += file.totalSize
        }
        return categorySizes.max(by: { $0.value < $1.value })?.key ?? .other
    }
}
