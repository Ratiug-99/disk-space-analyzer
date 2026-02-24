import SwiftUI

struct TrashConfirmationDialog: ViewModifier {
    @Binding var isPresented: Bool
    let fileCount: Int
    let totalSize: UInt64
    let onConfirm: () -> Void

    func body(content: Content) -> some View {
        content.alert(
            "Move to Trash",
            isPresented: $isPresented
        ) {
            Button("Cancel", role: .cancel) {}
            Button("Move to Trash", role: .destructive) {
                onConfirm()
            }
        } message: {
            if fileCount == 1 {
                Text("Move this file (\(ByteFormatter.format(totalSize))) to the Trash?")
            } else {
                Text("Move \(fileCount) files (\(ByteFormatter.format(totalSize))) to the Trash?")
            }
        }
    }
}

extension View {
    func trashConfirmation(
        isPresented: Binding<Bool>,
        fileCount: Int,
        totalSize: UInt64,
        onConfirm: @escaping () -> Void
    ) -> some View {
        modifier(TrashConfirmationDialog(
            isPresented: isPresented,
            fileCount: fileCount,
            totalSize: totalSize,
            onConfirm: onConfirm
        ))
    }
}
