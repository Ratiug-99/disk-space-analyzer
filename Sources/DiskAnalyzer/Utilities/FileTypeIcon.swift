import Foundation

enum FileTypeIcon {
    static func sfSymbol(for url: URL, isDirectory: Bool) -> String {
        if isDirectory { return "folder.fill" }
        return FileCategoryMapping.category(for: url).sfSymbol
    }

    static func sfSymbol(forExtension ext: String) -> String {
        FileCategoryMapping.category(forExtension: ext).sfSymbol
    }
}
