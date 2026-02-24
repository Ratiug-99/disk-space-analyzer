import SwiftUI

struct DuplicatesView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.undoManager) private var undoManager
    @State private var showTrashConfirmation = false
    @State private var urlToTrash: URL?

    var body: some View {
        VStack(spacing: 0) {
            if appState.isDuplicateScanning {
                DuplicateScanProgressView(progress: appState.duplicateScanProgress)
            } else if appState.duplicateGroups.isEmpty {
                if appState.scanResult != nil {
                    VStack(spacing: 16) {
                        EmptyStateView(
                            title: "Find Duplicate Files",
                            subtitle: "Scan for files that have identical content",
                            sfSymbol: "doc.on.doc"
                        )

                        Button("Start Duplicate Scan") {
                            appState.startDuplicateScan()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    EmptyStateView(
                        title: "No Scan Results",
                        subtitle: "Scan a folder first to find duplicates",
                        sfSymbol: "doc.on.doc"
                    )
                }
            } else {
                duplicatesList
            }
        }
        .trashConfirmation(
            isPresented: $showTrashConfirmation,
            fileCount: 1,
            totalSize: 0,
            onConfirm: {
                if let url = urlToTrash {
                    Task {
                        await appState.trashFile(at: url, undoManager: undoManager)
                    }
                }
            }
        )
    }

    private var duplicatesList: some View {
        VStack(spacing: 0) {
            HStack {
                Text("\(appState.duplicateGroups.count) duplicate groups found")
                    .font(.headline)

                Spacer()

                let totalWasted = appState.duplicateGroups.reduce(UInt64(0)) { $0 + $1.totalWastedSpace }
                Text("Total wasted: \(ByteFormatter.format(totalWasted))")
                    .foregroundStyle(.red)
                    .monospacedDigit()
            }
            .padding()

            Divider()

            List {
                ForEach(appState.duplicateGroups) { group in
                    DuplicateGroupView(group: group) { url in
                        urlToTrash = url
                        showTrashConfirmation = true
                    }
                }
            }
            .listStyle(.inset)
        }
    }
}
