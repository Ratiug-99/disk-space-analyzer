import Foundation

struct DuplicateScanProgress: Sendable {
    enum Phase: String, Sendable {
        case groupingBySize = "Grouping by size"
        case partialHashing = "Computing partial hashes"
        case fullHashing = "Computing full hashes"
        case complete = "Complete"
    }
    var phase: Phase = .groupingBySize
    var filesProcessed: Int = 0
    var totalFiles: Int = 0
}

actor DuplicateDetector {

    private let hasher = FileHasher()

    func findDuplicates(
        in root: FileNode,
        progressHandler: (@Sendable (DuplicateScanProgress) -> Void)? = nil
    ) async -> [DuplicateGroup] {
        // Collect all flat files from the tree (must be on MainActor since FileNode is @MainActor)
        let allFiles = await MainActor.run { root.flatFiles() }

        // --- Pass 1: Group files by size ---
        var progress = DuplicateScanProgress(phase: .groupingBySize, filesProcessed: 0, totalFiles: allFiles.count)
        progressHandler?(progress)

        var sizeGroups: [UInt64: [(url: URL, size: UInt64)]] = [:]
        for file in allFiles {
            let (url, size) = await MainActor.run { (file.url, file.fileSize) }
            if size < AppConstants.minimumDuplicateSize { continue }
            sizeGroups[size, default: []].append((url: url, size: size))
            progress.filesProcessed += 1
            if progress.filesProcessed.isMultiple(of: 500) {
                progressHandler?(progress)
            }
        }
        progressHandler?(progress)

        // Keep only sizes with more than one file
        let candidateSizeGroups = sizeGroups.filter { $0.value.count > 1 }

        if Task.isCancelled { return [] }

        // --- Pass 2: Partial hash within each size group ---
        let partialCandidates = candidateSizeGroups.values.flatMap { $0 }
        progress = DuplicateScanProgress(phase: .partialHashing, filesProcessed: 0, totalFiles: partialCandidates.count)
        progressHandler?(progress)

        var partialHashGroups: [String: [(url: URL, size: UInt64)]] = [:]
        for candidate in partialCandidates {
            if Task.isCancelled { return [] }
            let key: String
            if let hash = await hasher.partialHash(url: candidate.url) {
                key = "\(candidate.size)-\(hash)"
            } else {
                continue
            }
            partialHashGroups[key, default: []].append(candidate)
            progress.filesProcessed += 1
            if progress.filesProcessed.isMultiple(of: 100) {
                progressHandler?(progress)
            }
        }
        progressHandler?(progress)

        // Keep only groups with more than one file
        let candidatePartialGroups = partialHashGroups.filter { $0.value.count > 1 }

        if Task.isCancelled { return [] }

        // --- Pass 3: Full hash within each partial-hash group ---
        let fullCandidates = candidatePartialGroups.values.flatMap { $0 }
        progress = DuplicateScanProgress(phase: .fullHashing, filesProcessed: 0, totalFiles: fullCandidates.count)
        progressHandler?(progress)

        var fullHashGroups: [String: [(url: URL, size: UInt64)]] = [:]
        for candidate in fullCandidates {
            if Task.isCancelled { return [] }
            guard let hash = await hasher.fullHash(url: candidate.url) else { continue }
            fullHashGroups[hash, default: []].append(candidate)
            progress.filesProcessed += 1
            if progress.filesProcessed.isMultiple(of: 50) {
                progressHandler?(progress)
            }
        }
        progressHandler?(progress)

        // Build DuplicateGroup results from groups with 2+ files
        var results: [DuplicateGroup] = []
        for (hash, files) in fullHashGroups where files.count > 1 {
            let group = DuplicateGroup(
                hash: hash,
                fileSize: files[0].size,
                urls: files.map { $0.url }
            )
            results.append(group)
        }

        results.sort { $0.totalWastedSpace > $1.totalWastedSpace }

        var completeProgress = DuplicateScanProgress(phase: .complete, filesProcessed: progress.totalFiles, totalFiles: progress.totalFiles)
        completeProgress.filesProcessed = completeProgress.totalFiles
        progressHandler?(completeProgress)

        return results
    }
}
