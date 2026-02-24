import SwiftUI

struct ToolbarView: ToolbarContent {
    @Environment(AppState.self) private var appState

    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button {
                openFolderPicker()
            } label: {
                Label("Open Folder", systemImage: "folder.badge.plus")
            }
            .keyboardShortcut("o", modifiers: .command)
            .help("Open a folder to analyze")
        }

        ToolbarItemGroup(placement: .principal) {
            if appState.scanResult != nil {
                Picker("View Mode", selection: Binding(
                    get: { appState.viewMode },
                    set: { appState.viewMode = $0 }
                )) {
                    ForEach(AppState.ViewMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 280)
            }
        }

        ToolbarItemGroup(placement: .automatic) {
            if appState.isScanning {
                Button {
                    appState.cancelScan()
                } label: {
                    Label("Cancel", systemImage: "xmark.circle")
                }
                .help("Cancel scan")
            }

            if appState.scanResult != nil && appState.viewMode == .treemap {
                if appState.treemapRootNode?.parent != nil {
                    Button {
                        appState.drillUp()
                    } label: {
                        Label("Up", systemImage: "arrow.up")
                    }
                    .keyboardShortcut(.delete, modifiers: [])
                    .help("Go to parent folder")
                }
            }
        }
    }

    private func openFolderPicker() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.message = "Choose a folder to analyze"
        panel.prompt = "Analyze"

        if panel.runModal() == .OK, let url = panel.url {
            appState.startScan(url: url)
        }
    }
}
