import SwiftUI

struct FileListView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.undoManager) private var undoManager
    @State private var showTrashConfirmation = false
    @State private var filesToTrash: [URL] = []

    var body: some View {
        @Bindable var state = appState

        VStack(spacing: 0) {
            FilterBarView(criteria: $state.filterCriteria)

            Divider()

            if appState.filteredFiles.isEmpty {
                EmptyStateView(
                    title: "No Files Found",
                    subtitle: appState.filterCriteria.isActive
                        ? "Try adjusting your filters"
                        : "Scan a folder to see files",
                    sfSymbol: "doc.questionmark"
                )
            } else {
                List(selection: Binding(
                    get: { appState.selectedNode },
                    set: { (node: FileNode?) in
                        if let node {
                            appState.selectNode(node)
                        }
                    }
                )) {
                    ForEach(appState.filteredFiles) { node in
                        FileListRow(node: node, rootURL: appState.rootNode?.url)
                            .tag(node)
                            .contextMenu {
                                Button("Reveal in Finder") {
                                    NSWorkspace.shared.activateFileViewerSelecting([node.url])
                                }
                                Divider()
                                Button("Move to Trash", role: .destructive) {
                                    filesToTrash = [node.url]
                                    showTrashConfirmation = true
                                }
                            }
                    }
                }
                .listStyle(.inset)
            }
        }
        .trashConfirmation(
            isPresented: $showTrashConfirmation,
            fileCount: filesToTrash.count,
            totalSize: 0,
            onConfirm: {
                Task {
                    await appState.trashFiles(at: filesToTrash, undoManager: undoManager)
                }
            }
        )
    }
}
