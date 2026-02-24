import AppKit
import Foundation

final class TrashService: @unchecked Sendable {

    enum TrashError: LocalizedError {
        case fileNotFound(URL)
        case trashFailed(URL, underlying: Error)
        case restoreFailed(CleanupAction, underlying: Error)

        var errorDescription: String? {
            switch self {
            case .fileNotFound(let url):
                return "File not found: \(url.path)"
            case .trashFailed(let url, let error):
                return "Failed to trash \(url.lastPathComponent): \(error.localizedDescription)"
            case .restoreFailed(let action, let error):
                return "Failed to restore \(action.originalURL.lastPathComponent): \(error.localizedDescription)"
            }
        }
    }

    func trashItem(at url: URL) async throws -> CleanupAction {
        let fileManager = FileManager.default

        guard fileManager.fileExists(atPath: url.path) else {
            throw TrashError.fileNotFound(url)
        }

        let fileSize = (try? fileManager.attributesOfItem(atPath: url.path)[.size] as? UInt64) ?? 0

        var trashedURL: NSURL?
        do {
            try fileManager.trashItem(at: url, resultingItemURL: &trashedURL)
        } catch {
            throw TrashError.trashFailed(url, underlying: error)
        }

        let resultURL = (trashedURL as URL?) ?? url
        return CleanupAction(originalURL: url, trashedURL: resultURL, fileSize: fileSize)
    }

    func trashItems(at urls: [URL]) async throws -> [CleanupAction] {
        var actions: [CleanupAction] = []
        for url in urls {
            let action = try await trashItem(at: url)
            actions.append(action)
        }
        return actions
    }

    func restoreItem(_ action: CleanupAction) throws {
        let fileManager = FileManager.default

        let destinationDir = action.originalURL.deletingLastPathComponent()
        if !fileManager.fileExists(atPath: destinationDir.path) {
            try fileManager.createDirectory(at: destinationDir, withIntermediateDirectories: true)
        }

        do {
            try fileManager.moveItem(at: action.trashedURL, to: action.originalURL)
        } catch {
            throw TrashError.restoreFailed(action, underlying: error)
        }
    }
}
