import SwiftUI

struct FileDetailView: View {
    let node: FileNode
    @Environment(AppState.self) private var appState
    @Environment(\.undoManager) private var undoManager
    @State private var showTrashConfirmation = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                HStack(spacing: 12) {
                    Image(systemName: FileTypeIcon.sfSymbol(for: node.url, isDirectory: node.isDirectory))
                        .font(.system(size: 32))
                        .foregroundStyle(node.isDirectory ? .blue : node.category.color)

                    VStack(alignment: .leading) {
                        Text(node.name)
                            .font(.title2)
                            .fontWeight(.bold)
                            .lineLimit(2)
                        Text(node.url.path(percentEncoded: false))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                            .truncationMode(.middle)
                    }
                }

                Divider()

                // Info grid
                Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 8) {
                    GridRow {
                        Text("Size:")
                            .foregroundStyle(.secondary)
                        Text(ByteFormatter.formatDetailed(node.totalSize))
                            .monospacedDigit()
                    }

                    if node.isDirectory {
                        GridRow {
                            Text("Files:")
                                .foregroundStyle(.secondary)
                            Text("\(node.fileCount)")
                                .monospacedDigit()
                        }
                        GridRow {
                            Text("Folders:")
                                .foregroundStyle(.secondary)
                            Text("\(node.directoryCount)")
                                .monospacedDigit()
                        }
                    } else {
                        GridRow {
                            Text("Type:")
                                .foregroundStyle(.secondary)
                            Label(node.category.displayName, systemImage: node.category.sfSymbol)
                        }
                    }

                    if let date = node.modificationDate {
                        GridRow {
                            Text("Modified:")
                                .foregroundStyle(.secondary)
                            Text(date, format: .dateTime)
                        }
                    }

                    if let date = node.creationDate {
                        GridRow {
                            Text("Created:")
                                .foregroundStyle(.secondary)
                            Text(date, format: .dateTime)
                        }
                    }
                }

                Divider()

                // Actions
                HStack(spacing: 12) {
                    Button {
                        NSWorkspace.shared.activateFileViewerSelecting([node.url])
                    } label: {
                        Label("Reveal in Finder", systemImage: "arrow.right.circle")
                    }

                    if node.isDirectory {
                        Button {
                            appState.drillDown(into: node)
                        } label: {
                            Label("View in Treemap", systemImage: "square.grid.2x2")
                        }
                    }

                    Spacer()

                    Button(role: .destructive) {
                        showTrashConfirmation = true
                    } label: {
                        Label("Move to Trash", systemImage: "trash")
                    }
                }

                // Preview for non-directory files
                if !node.isDirectory {
                    Divider()
                    QuickLookPreview(url: node.url)
                        .frame(maxWidth: .infinity, minHeight: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding()
        }
        .trashConfirmation(
            isPresented: $showTrashConfirmation,
            fileCount: 1,
            totalSize: node.totalSize,
            onConfirm: {
                Task {
                    await appState.trashFile(at: node.url, undoManager: undoManager)
                }
            }
        )
    }
}
