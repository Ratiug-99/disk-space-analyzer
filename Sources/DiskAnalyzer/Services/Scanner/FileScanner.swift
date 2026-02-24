import Foundation

actor FileScanner {
    private let rootURL: URL
    private let resourceKeys: Set<URLResourceKey> = [
        .fileSizeKey,
        .isDirectoryKey,
        .contentModificationDateKey,
        .creationDateKey,
    ]

    init(rootURL: URL) {
        self.rootURL = rootURL
    }

    func scan() -> AsyncStream<ScanEvent> {
        let rootURL = self.rootURL
        let resourceKeys = self.resourceKeys

        return AsyncStream { continuation in
            let enumerator = FileManager.default.enumerator(
                at: rootURL,
                includingPropertiesForKeys: Array(resourceKeys),
                options: [.skipsHiddenFiles],
                errorHandler: { url, error in
                    continuation.yield(
                        .error(
                            path: url.path,
                            message: error.localizedDescription
                        )
                    )
                    return true
                }
            )

            guard let enumerator else {
                continuation.yield(
                    .error(
                        path: rootURL.path,
                        message: "Failed to create directory enumerator"
                    )
                )
                continuation.yield(.completed)
                continuation.finish()
                return
            }

            for case let fileURL as URL in enumerator {
                if Task.isCancelled {
                    continuation.finish()
                    return
                }

                do {
                    let values = try fileURL.resourceValues(forKeys: resourceKeys)
                    let isDirectory = values.isDirectory ?? false
                    let fileSize = UInt64(values.fileSize ?? 0)
                    let modDate = values.contentModificationDate
                    let createDate = values.creationDate

                    if isDirectory {
                        continuation.yield(.directoryEntered(url: fileURL))
                    }

                    continuation.yield(
                        .fileFound(
                            url: fileURL,
                            size: fileSize,
                            isDirectory: isDirectory,
                            modDate: modDate,
                            createDate: createDate
                        )
                    )
                } catch {
                    continuation.yield(
                        .error(
                            path: fileURL.path,
                            message: error.localizedDescription
                        )
                    )
                }
            }

            continuation.yield(.completed)
            continuation.finish()
        }
    }
}
