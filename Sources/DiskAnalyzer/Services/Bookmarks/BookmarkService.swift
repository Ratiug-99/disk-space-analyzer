import Foundation

final class BookmarkService {

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Security-Scoped Bookmarks

    func saveBookmark(for url: URL) throws {
        var bookmarks = loadBookmarkDataDictionary()

        let data = try url.bookmarkData(
            options: .withSecurityScope,
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        )

        bookmarks[url.path] = data
        defaults.set(bookmarks, forKey: AppConstants.bookmarksKey)
    }

    func loadBookmarks() -> [URL] {
        let bookmarks = loadBookmarkDataDictionary()
        var resolved: [URL] = []
        var validBookmarks = bookmarks

        for (path, data) in bookmarks {
            var isStale = false
            guard let url = try? URL(
                resolvingBookmarkData: data,
                options: .withSecurityScope,
                relativeTo: nil,
                bookmarkDataIsStale: &isStale
            ) else {
                validBookmarks.removeValue(forKey: path)
                continue
            }

            if isStale {
                if let refreshed = try? url.bookmarkData(
                    options: .withSecurityScope,
                    includingResourceValuesForKeys: nil,
                    relativeTo: nil
                ) {
                    validBookmarks[path] = refreshed
                } else {
                    validBookmarks.removeValue(forKey: path)
                    continue
                }
            }

            resolved.append(url)
        }

        if validBookmarks.count != bookmarks.count {
            defaults.set(validBookmarks, forKey: AppConstants.bookmarksKey)
        }

        return resolved
    }

    // MARK: - Recent Directories

    func addRecentDirectory(_ url: URL) {
        var recents = recentDirectoryPaths()

        recents.removeAll { $0 == url.path }
        recents.insert(url.path, at: 0)

        if recents.count > AppConstants.maxRecentDirectories {
            recents = Array(recents.prefix(AppConstants.maxRecentDirectories))
        }

        defaults.set(recents, forKey: AppConstants.recentDirectoriesKey)
    }

    func recentDirectories() -> [URL] {
        recentDirectoryPaths().map { URL(fileURLWithPath: $0) }
    }

    // MARK: - Private

    private func loadBookmarkDataDictionary() -> [String: Data] {
        (defaults.dictionary(forKey: AppConstants.bookmarksKey) as? [String: Data]) ?? [:]
    }

    private func recentDirectoryPaths() -> [String] {
        defaults.stringArray(forKey: AppConstants.recentDirectoriesKey) ?? []
    }
}
