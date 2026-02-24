import SwiftUI

struct WelcomeView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "internaldrive.fill")
                .font(.system(size: 64))
                .foregroundStyle(.blue)

            Text("DiskAnalyzer")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Analyze disk usage and find large files")
                .font(.title3)
                .foregroundStyle(.secondary)

            Button(action: openFolderPicker) {
                Label("Choose Folder...", systemImage: "folder.badge.plus")
                    .font(.title3)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut("o", modifiers: .command)

            if !appState.recentDirectories.isEmpty {
                Divider()
                    .frame(width: 300)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Recent")
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    ForEach(appState.recentDirectories, id: \.self) { url in
                        Button {
                            appState.startScan(url: url)
                        } label: {
                            HStack {
                                Image(systemName: "folder.fill")
                                    .foregroundStyle(.blue)
                                VStack(alignment: .leading) {
                                    Text(url.lastPathComponent)
                                        .fontWeight(.medium)
                                    Text(url.path(percentEncoded: false))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                }
                                Spacer()
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(width: 300)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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
