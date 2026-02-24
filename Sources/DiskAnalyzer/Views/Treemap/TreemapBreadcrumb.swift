import SwiftUI

struct TreemapBreadcrumb: View {
    @Environment(AppState.self) private var appState
    let currentNode: FileNode

    var body: some View {
        let pathNodes = currentNode.path

        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                breadcrumbContent(pathNodes: pathNodes)

                Spacer()

                Text(ByteFormatter.format(currentNode.totalSize))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    @ViewBuilder
    private func breadcrumbContent(pathNodes: [FileNode]) -> some View {
        let count = pathNodes.count
        if count > 0 {
            breadcrumbButton(for: pathNodes[0], isCurrent: count == 1)
        }
        if count > 1 {
            chevron
            breadcrumbButton(for: pathNodes[1], isCurrent: count == 2)
        }
        if count > 2 {
            chevron
            breadcrumbButton(for: pathNodes[2], isCurrent: count == 3)
        }
        if count > 3 {
            chevron
            breadcrumbButton(for: pathNodes[3], isCurrent: count == 4)
        }
        if count > 4 {
            chevron
            breadcrumbButton(for: pathNodes[4], isCurrent: count == 5)
        }
        if count > 5 {
            chevron
            Text("...")
                .font(.caption)
                .foregroundStyle(.tertiary)
            chevron
            breadcrumbButton(for: pathNodes[count - 1], isCurrent: true)
        }
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.caption2)
            .foregroundStyle(.tertiary)
    }

    private func breadcrumbButton(for node: FileNode, isCurrent: Bool) -> some View {
        Button {
            appState.navigateToBreadcrumb(node)
        } label: {
            Text(node.name)
                .font(.caption)
                .lineLimit(1)
        }
        .buttonStyle(.plain)
        .foregroundStyle(isCurrent ? Color.primary : Color.blue)
    }
}
