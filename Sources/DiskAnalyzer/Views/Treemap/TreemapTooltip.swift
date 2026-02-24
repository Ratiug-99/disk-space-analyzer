import SwiftUI

struct TreemapTooltip: View {
    let node: FileNode

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: FileTypeIcon.sfSymbol(for: node.url, isDirectory: node.isDirectory))
                    .foregroundStyle(node.isDirectory ? .blue : node.category.color)
                Text(node.name)
                    .fontWeight(.medium)
                    .lineLimit(1)
            }

            Text(ByteFormatter.format(node.totalSize))
                .monospacedDigit()

            if node.isDirectory {
                Text("\(node.fileCount) files, \(node.directoryCount) folders")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text(node.category.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(8)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
        .shadow(radius: 4)
    }
}
