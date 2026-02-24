import SwiftUI

struct DuplicateGroupView: View {
    let group: DuplicateGroup
    let onTrash: (URL) -> Void

    var body: some View {
        DisclosureGroup {
            ForEach(group.urls, id: \.self) { url in
                HStack {
                    Image(systemName: "doc.fill")
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading) {
                        Text(url.lastPathComponent)
                            .lineLimit(1)
                        Text(url.deletingLastPathComponent().path(percentEncoded: false))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }

                    Spacer()

                    Button {
                        NSWorkspace.shared.activateFileViewerSelecting([url])
                    } label: {
                        Image(systemName: "arrow.right.circle")
                    }
                    .buttonStyle(.borderless)
                    .help("Reveal in Finder")

                    Button(role: .destructive) {
                        onTrash(url)
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.borderless)
                    .help("Move to Trash")
                }
                .padding(.vertical, 2)
            }
        } label: {
            HStack {
                Text(group.urls.first?.lastPathComponent ?? "Unknown")
                    .fontWeight(.medium)

                Spacer()

                Text("\(group.count) copies")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(.orange.opacity(0.2), in: Capsule())

                Text(ByteFormatter.format(group.fileSize))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)

                Text("Wasted: \(ByteFormatter.format(group.totalWastedSpace))")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .monospacedDigit()
            }
        }
    }
}
