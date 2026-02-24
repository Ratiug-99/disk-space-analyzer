import SwiftUI

struct FileListRow: View {
    let node: FileNode
    let rootURL: URL?

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: FileTypeIcon.sfSymbol(for: node.url, isDirectory: node.isDirectory))
                .foregroundStyle(node.isDirectory ? .blue : node.category.color)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(node.name)
                    .lineLimit(1)
                    .truncationMode(.middle)

                if let rootURL {
                    Text(node.url.relativePath(from: rootURL))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(ByteFormatter.format(node.totalSize))
                    .monospacedDigit()
                    .fontWeight(.medium)

                if let date = node.modificationDate {
                    Text(date, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}
