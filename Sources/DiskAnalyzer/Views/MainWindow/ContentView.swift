import SwiftUI

struct ContentView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        NavigationSplitView {
            sidebar
        } content: {
            mainContent
        } detail: {
            detailPanel
        }
        .toolbar {
            ToolbarView()
        }
        .navigationTitle(appState.rootNode?.name ?? AppConstants.appName)
    }

    @ViewBuilder
    private var sidebar: some View {
        if let rootNode = appState.rootNode {
            DirectoryTreeView(rootNode: rootNode)
        } else {
            EmptyStateView(
                title: "No Folder",
                subtitle: "Open a folder to see its contents",
                sfSymbol: "folder"
            )
        }
    }

    @ViewBuilder
    private var mainContent: some View {
        if appState.isScanning {
            ScanProgressView(progress: appState.scanProgress)
        } else if appState.scanResult != nil {
            switch appState.viewMode {
            case .treemap:
                TreemapView()
            case .fileList:
                FileListView()
            case .duplicates:
                DuplicatesView()
            }
        } else {
            WelcomeView()
        }
    }

    @ViewBuilder
    private var detailPanel: some View {
        if let selectedNode = appState.selectedNode {
            FileDetailView(node: selectedNode)
        } else {
            EmptyStateView(
                title: "No Selection",
                subtitle: "Select a file or folder to see details",
                sfSymbol: "sidebar.right"
            )
        }
    }
}
