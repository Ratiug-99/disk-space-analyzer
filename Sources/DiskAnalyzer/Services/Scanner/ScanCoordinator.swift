import Foundation

@MainActor
final class ScanCoordinator {
    private(set) var progress = ScanProgress()
    private var scanTask: Task<ScanResult, Error>?

    var isScanning: Bool { scanTask != nil }

    func scan(rootURL: URL) async throws -> ScanResult {
        cancel()

        let task = Task<ScanResult, Error> { @MainActor in
            let startTime = ContinuousClock.now

            let rootNode = FileNode(url: rootURL, isDirectory: true)
            var nodeLookup: [URL: FileNode] = [rootURL: rootNode]
            var lastUpdateTime = ContinuousClock.now
            let throttleInterval = Duration.milliseconds(50)

            progress = ScanProgress()

            let scanner = FileScanner(rootURL: rootURL)
            let events = await scanner.scan()

            for await event in events {
                if Task.isCancelled { throw CancellationError() }

                switch event {
                case let .fileFound(url, size, isDirectory, modDate, createDate):
                    let node = FileNode(
                        url: url,
                        isDirectory: isDirectory,
                        fileSize: size,
                        modificationDate: modDate,
                        creationDate: createDate
                    )

                    let parentURL = url.deletingLastPathComponent()
                    if let parentNode = nodeLookup[parentURL] {
                        parentNode.addChild(node)
                    } else {
                        rootNode.addChild(node)
                    }

                    if isDirectory {
                        nodeLookup[url] = node
                        progress.directoriesScanned += 1
                    } else {
                        progress.filesScanned += 1
                        progress.totalSize += size
                    }

                    let now = ContinuousClock.now
                    if now - lastUpdateTime >= throttleInterval {
                        progress.currentPath = url.path
                        lastUpdateTime = now
                    }

                case .directoryEntered:
                    break

                case let .error(path, message):
                    progress.error = "\(path): \(message)"

                case .completed:
                    progress.isComplete = true
                }
            }

            rootNode.recalculateSizeRecursive()

            var categorySizes = [FileCategory: UInt64]()
            for file in rootNode.flatFiles() {
                categorySizes[file.category, default: 0] += file.fileSize
            }

            let elapsed = ContinuousClock.now - startTime
            let duration = Double(elapsed.components.seconds)
                + Double(elapsed.components.attoseconds) * 1e-18

            return ScanResult(
                rootNode: rootNode,
                totalSize: rootNode.totalSize,
                fileCount: rootNode.fileCount,
                directoryCount: rootNode.directoryCount,
                scanDuration: duration,
                categorySizes: categorySizes
            )
        }

        scanTask = task

        do {
            let result = try await task.value
            scanTask = nil
            return result
        } catch {
            scanTask = nil
            throw error
        }
    }

    func cancel() {
        scanTask?.cancel()
        scanTask = nil
    }
}
