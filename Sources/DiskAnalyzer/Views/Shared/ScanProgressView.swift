import SwiftUI

struct ScanProgressView: View {
    let progress: ScanProgress

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .controlSize(.large)

            Text("Scanning...")
                .font(.title2)
                .fontWeight(.medium)

            VStack(spacing: 6) {
                HStack {
                    Label("\(progress.filesScanned) files", systemImage: "doc.fill")
                    Spacer()
                    Label("\(progress.directoriesScanned) folders", systemImage: "folder.fill")
                }
                .font(.body)
                .monospacedDigit()

                HStack {
                    Text("Size: \(ByteFormatter.format(progress.totalSize))")
                    Spacer()
                }
                .font(.body)
                .monospacedDigit()

                if !progress.currentPath.isEmpty {
                    Text(progress.currentPath)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .frame(width: 300)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
