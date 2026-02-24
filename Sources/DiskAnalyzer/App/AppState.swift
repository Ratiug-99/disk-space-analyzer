import SwiftUI

@MainActor
@Observable
final class AppState {
    // MARK: - Scan State
    var scanResult: ScanResult?
    var scanProgress = ScanProgress()
    var isScanning = false
    var scanError: String?

    // MARK: - Navigation
    var selectedNode: FileNode?
    var treemapRootNode: FileNode?
    var hoveredNode: FileNode?

    // MARK: - Duplicates
    var duplicateGroups: [DuplicateGroup] = []
    var isDuplicateScanning = false
    var duplicateScanProgress = DuplicateScanProgress()

    // MARK: - Filter
    var filterCriteria = FilterCriteria()

    // MARK: - Cleanup
    var cleanupActions: [CleanupAction] = []

    // MARK: - View State
    enum ViewMode: String, CaseIterable {
        case treemap = "Treemap"
        case fileList = "File List"
        case duplicates = "Duplicates"
    }
    var viewMode: ViewMode = .treemap

    // MARK: - Services
    private var scanCoordinator: ScanCoordinator?
    private var duplicateDetector: DuplicateDetector?
    let trashService = TrashService()
    let bookmarkService = BookmarkService()

    // MARK: - Tasks
    private var scanTask: Task<Void, Never>?
    private var duplicateTask: Task<Void, Never>?

    // MARK: - Computed Properties

    var rootNode: FileNode? {
        scanResult?.rootNode
    }

    var currentTreemapNode: FileNode {
        treemapRootNode ?? rootNode ?? FileNode(url: URL(fileURLWithPath: "/"), isDirectory: true)
    }

    var filteredFiles: [FileNode] {
        guard let root = rootNode else { return [] }
        let allFiles = root.flatFiles()
        if filterCriteria.isActive {
            return allFiles
                .filter { filterCriteria.matches($0) }
                .sorted { $0.totalSize > $1.totalSize }
        }
        return allFiles.sorted { $0.totalSize > $1.totalSize }
    }

    var recentDirectories: [URL] {
        bookmarkService.recentDirectories()
    }

    // MARK: - Scanning

    func startScan(url: URL) {
        cancelScan()

        isScanning = true
        scanError = nil
        scanResult = nil
        selectedNode = nil
        treemapRootNode = nil
        duplicateGroups = []
        scanProgress = ScanProgress()

        let coordinator = ScanCoordinator()
        self.scanCoordinator = coordinator

        scanTask = Task {
            do {
                let result = try await coordinator.scan(rootURL: url)
                self.scanProgress = coordinator.progress
                self.scanResult = result
                self.treemapRootNode = result.rootNode
                self.isScanning = false

                try? bookmarkService.saveBookmark(for: url)
                bookmarkService.addRecentDirectory(url)
            } catch is CancellationError {
                self.isScanning = false
            } catch {
                self.scanError = error.localizedDescription
                self.isScanning = false
            }
        }

        // Periodically update progress from coordinator
        Task {
            while isScanning {
                try? await Task.sleep(for: .milliseconds(50))
                if let coordinator = scanCoordinator {
                    scanProgress = coordinator.progress
                }
            }
        }
    }

    func cancelScan() {
        scanTask?.cancel()
        scanTask = nil
        isScanning = false
    }

    // MARK: - Navigation

    func selectNode(_ node: FileNode) {
        selectedNode = node
    }

    func drillDown(into node: FileNode) {
        if node.isDirectory {
            treemapRootNode = node
        }
    }

    func drillUp() {
        if let parent = treemapRootNode?.parent {
            treemapRootNode = parent
        }
    }

    func navigateToBreadcrumb(_ node: FileNode) {
        treemapRootNode = node
    }

    // MARK: - Duplicate Detection

    func startDuplicateScan() {
        guard let root = rootNode else { return }
        cancelDuplicateScan()

        isDuplicateScanning = true
        duplicateGroups = []
        duplicateScanProgress = DuplicateScanProgress()

        let detector = DuplicateDetector()
        self.duplicateDetector = detector

        duplicateTask = Task {
            let groups = await detector.findDuplicates(in: root) { [weak self] progress in
                Task { @MainActor in
                    self?.duplicateScanProgress = progress
                }
            }
            self.duplicateGroups = groups
            self.isDuplicateScanning = false
        }
    }

    func cancelDuplicateScan() {
        duplicateTask?.cancel()
        duplicateTask = nil
        isDuplicateScanning = false
    }

    // MARK: - Cleanup

    func trashFiles(at urls: [URL], undoManager: UndoManager?) async {
        do {
            let actions = try await trashService.trashItems(at: urls)
            cleanupActions.append(contentsOf: actions)

            if let undoManager {
                undoManager.registerCleanup(actions: actions, trashService: trashService)
            }

            removeNodesForURLs(Set(urls))
        } catch {
            scanError = "Failed to trash files: \(error.localizedDescription)"
        }
    }

    func trashFile(at url: URL, undoManager: UndoManager?) async {
        await trashFiles(at: [url], undoManager: undoManager)
    }

    private func removeNodesForURLs(_ urls: Set<URL>) {
        guard let root = rootNode else { return }
        removeNodesRecursive(from: root, urls: urls)
        root.recalculateSizeRecursive()

        if let result = scanResult {
            scanResult = ScanResult(
                rootNode: result.rootNode,
                totalSize: root.totalSize,
                fileCount: root.fileCount,
                directoryCount: root.directoryCount,
                scanDuration: result.scanDuration,
                categorySizes: computeCategorySizes(root)
            )
        }
    }

    private func removeNodesRecursive(from node: FileNode, urls: Set<URL>) {
        let toRemove = node.children.filter { urls.contains($0.url) }
        for child in toRemove {
            node.removeChild(child)
        }
        for child in node.children {
            removeNodesRecursive(from: child, urls: urls)
        }
    }

    private func computeCategorySizes(_ root: FileNode) -> [FileCategory: UInt64] {
        var sizes = [FileCategory: UInt64]()
        for file in root.flatFiles() {
            sizes[file.category, default: 0] += file.totalSize
        }
        return sizes
    }
}
