import Foundation

extension URL {
    var fileSize: UInt64? {
        let values = try? resourceValues(forKeys: [.fileSizeKey])
        return values?.fileSize.map(UInt64.init)
    }

    var isDirectoryURL: Bool {
        let values = try? resourceValues(forKeys: [.isDirectoryKey])
        return values?.isDirectory ?? false
    }

    var fileModificationDate: Date? {
        let values = try? resourceValues(forKeys: [.contentModificationDateKey])
        return values?.contentModificationDate
    }

    var fileCreationDate: Date? {
        let values = try? resourceValues(forKeys: [.creationDateKey])
        return values?.creationDate
    }

    var isHidden: Bool {
        let values = try? resourceValues(forKeys: [.isHiddenKey])
        return values?.isHidden ?? false
    }

    func relativePath(from base: URL) -> String {
        let basePath = base.standardizedFileURL.path(percentEncoded: false)
        let fullPath = self.standardizedFileURL.path(percentEncoded: false)
        if fullPath.hasPrefix(basePath) {
            let relative = String(fullPath.dropFirst(basePath.count))
            return relative.hasPrefix("/") ? String(relative.dropFirst()) : relative
        }
        return fullPath
    }
}
