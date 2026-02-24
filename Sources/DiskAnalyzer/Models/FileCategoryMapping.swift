import Foundation

enum FileCategoryMapping {
    private static let extensionMap: [String: FileCategory] = {
        var map = [String: FileCategory]()

        // Documents
        for ext in ["pdf", "doc", "docx", "txt", "rtf", "odt", "pages", "xls", "xlsx",
                     "csv", "ppt", "pptx", "key", "numbers", "epub", "md", "markdown"] {
            map[ext] = .documents
        }

        // Images
        for ext in ["jpg", "jpeg", "png", "gif", "bmp", "tiff", "tif", "svg", "webp",
                     "ico", "heic", "heif", "raw", "cr2", "nef", "psd", "ai", "sketch"] {
            map[ext] = .images
        }

        // Videos
        for ext in ["mp4", "mov", "avi", "mkv", "wmv", "flv", "webm", "m4v", "mpg",
                     "mpeg", "3gp", "ogv"] {
            map[ext] = .videos
        }

        // Audio
        for ext in ["mp3", "wav", "aac", "flac", "ogg", "wma", "m4a", "aiff", "alac",
                     "opus", "mid", "midi"] {
            map[ext] = .audio
        }

        // Archives
        for ext in ["zip", "tar", "gz", "bz2", "xz", "7z", "rar", "dmg", "iso",
                     "pkg", "deb", "rpm", "jar", "war"] {
            map[ext] = .archives
        }

        // Code
        for ext in ["swift", "py", "js", "ts", "jsx", "tsx", "java", "kt", "c", "cpp",
                     "h", "hpp", "cs", "go", "rs", "rb", "php", "html", "css", "scss",
                     "less", "json", "xml", "yaml", "yml", "toml", "sql", "sh", "bash",
                     "zsh", "r", "m", "mm", "pl", "lua", "dart", "ex", "exs", "hs",
                     "elm", "vue", "svelte", "astro"] {
            map[ext] = .code
        }

        // Applications
        for ext in ["app", "exe", "msi", "apk", "ipa", "dylib", "so", "dll",
                     "framework", "bundle"] {
            map[ext] = .applications
        }

        // System
        for ext in ["plist", "log", "conf", "cfg", "ini", "sys", "tmp", "cache",
                     "lock", "bak", "swp", "ds_store"] {
            map[ext] = .system
        }

        return map
    }()

    static func category(for url: URL) -> FileCategory {
        let ext = url.pathExtension.lowercased()
        if ext.isEmpty { return .other }
        return extensionMap[ext] ?? .other
    }

    static func category(forExtension ext: String) -> FileCategory {
        let normalized = ext.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: "."))
        if normalized.isEmpty { return .other }
        return extensionMap[normalized] ?? .other
    }
}
