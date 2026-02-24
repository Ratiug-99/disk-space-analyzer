import SwiftUI

struct DuplicateScanProgressView: View {
    let progress: DuplicateScanProgress

    var body: some View {
        VStack(spacing: 12) {
            ProgressView()

            Text(progress.phase.rawValue)
                .font(.headline)

            if progress.totalFiles > 0 {
                ProgressView(
                    value: Double(progress.filesProcessed),
                    total: Double(progress.totalFiles)
                )
                .frame(width: 200)

                Text("\(progress.filesProcessed) / \(progress.totalFiles) files")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
