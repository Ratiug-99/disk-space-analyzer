import SwiftUI

struct DirectoryTreeRow: View {
    let node: FileNode
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: node.isDirectory ? "folder.fill" : FileTypeIcon.sfSymbol(for: node.url, isDirectory: false))
                .foregroundStyle(node.isDirectory ? .blue : node.category.color)
                .frame(width: 16)

            Text(node.name)
                .lineLimit(1)
                .truncationMode(.middle)

            Spacer()

            Text(ByteFormatter.format(node.totalSize))
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .padding(.vertical, 1)
    }
}
