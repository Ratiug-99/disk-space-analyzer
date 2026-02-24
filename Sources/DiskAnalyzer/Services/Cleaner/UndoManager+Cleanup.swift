import AppKit
import Foundation

extension UndoManager {

    private final class UndoTarget: NSObject, @unchecked Sendable {
        static let shared = UndoTarget()
    }

    func registerCleanup(actions: [CleanupAction], trashService: TrashService) {
        let target = UndoTarget.shared

        registerUndo(withTarget: target) { [weak self] _ in
            guard let self else { return }

            for action in actions {
                try? trashService.restoreItem(action)
            }

            self.registerRedo(actions: actions, trashService: trashService)
        }

        setActionName("Move to Trash")
    }

    private func registerRedo(actions: [CleanupAction], trashService: TrashService) {
        let target = UndoTarget.shared

        registerUndo(withTarget: target) { [weak self] _ in
            guard let self else { return }

            var redoneActions: [CleanupAction] = []
            let fileManager = FileManager.default

            for action in actions {
                let url = action.originalURL
                guard fileManager.fileExists(atPath: url.path) else { continue }

                let size = (try? fileManager.attributesOfItem(atPath: url.path)[.size] as? UInt64) ?? 0
                var trashedURL: NSURL?
                do {
                    try fileManager.trashItem(at: url, resultingItemURL: &trashedURL)
                    let resultURL = (trashedURL as URL?) ?? url
                    redoneActions.append(CleanupAction(originalURL: url, trashedURL: resultURL, fileSize: size))
                } catch {
                    continue
                }
            }

            let actionsForUndo = redoneActions.isEmpty ? actions : redoneActions
            self.registerCleanup(actions: actionsForUndo, trashService: trashService)
        }

        setActionName("Restore from Trash")
    }
}
