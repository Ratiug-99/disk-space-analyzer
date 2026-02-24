# DiskAnalyzer

A native macOS app for analyzing disk usage and cleaning up unnecessary files. Built with SwiftUI and Swift — zero external dependencies.

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-blue) ![Swift 6](https://img.shields.io/badge/Swift-6-orange) ![License](https://img.shields.io/badge/license-MIT-green)

## Features

- **Interactive Treemap** — visualize disk usage with a squarified treemap. Click to drill down into folders, hover for details.
- **Directory Tree** — browse the full folder hierarchy in a sidebar with sizes at every level.
- **File List** — all files sorted by size, filterable by type, minimum size, and search.
- **Duplicate Detection** — 3-pass strategy (size → partial SHA-256 → full SHA-256) finds identical files efficiently.
- **Safe Deletion** — move files to Trash with full Cmd+Z undo support.
- **QuickLook Preview** — preview files directly in the detail panel.
- **Security-Scoped Bookmarks** — remembers recent directories across app launches (sandbox-safe).

## Screenshots

> Open the app → pick a folder → explore with treemap, file list, or duplicate scanner.

## Architecture

```
Views (SwiftUI) → AppState (@Observable) → Services (actors/classes) → System APIs
```

| Layer | Description |
|-------|-------------|
| **App** | `@main` entry, `AppState` as the single `@Observable` root |
| **Models** | `FileNode` (class-based tree), `FileCategory`, `FilterCriteria`, etc. |
| **Services** | Scanner (`FileManager.enumerator` + `AsyncStream`), DuplicateFinder (CryptoKit SHA-256), TrashService, BookmarkService |
| **Treemap** | Squarified layout algorithm, SwiftUI `Canvas` renderer, hit-testing |
| **Views** | 3-column `NavigationSplitView` — sidebar, main content, detail inspector |
| **Utilities** | `ByteFormatter`, file type icons, URL extensions |

### Key Design Decisions

- **`FileNode` is a class** (not struct) — millions of nodes without copy-on-write overhead; `weak var parent` for tree navigation.
- **`@Observable` macro** — pull-based state tracking (macOS 14+), no `@Published` boilerplate.
- **`AsyncStream` + actors** — decoupled producer/consumer scanning with cancellation support.
- **3-pass duplicate detection** — eliminates 95%+ candidates before expensive full-hash I/O.
- **Trash (not rm)** — safe, reversible deletion; returns Trash URL for undo.
- **SwiftUI `Canvas`** — immediate-mode drawing handles thousands of treemap rectangles efficiently.

## Requirements

- macOS 14 (Sonoma) or later
- Swift 6 / Xcode 16+

## Build & Run

```bash
# Build
swift build

# Run
swift run

# Test (requires Xcode.app)
swift test
```

Or open `Package.swift` in Xcode and hit Run.

## Project Structure

```
Sources/DiskAnalyzer/
├── App/                    # App entry, AppState, constants
├── Models/                 # FileNode, FileCategory, FilterCriteria, etc.
├── Services/
│   ├── Scanner/            # FileScanner (async), ScanCoordinator (tree builder)
│   ├── DuplicateFinder/    # FileHasher (SHA-256), DuplicateDetector (3-pass)
│   ├── Cleaner/            # TrashService, UndoManager integration
│   └── Bookmarks/          # Security-scoped bookmark persistence
├── Treemap/                # Squarify layout, Canvas renderer, hit-testing
├── Views/                  # All SwiftUI views (Welcome, Sidebar, FileList, Treemap, Duplicates, Detail)
└── Utilities/              # ByteFormatter, FileTypeIcon, extensions

Tests/DiskAnalyzerTests/    # Unit tests for models, services, layout, utilities
```

## How It Works

1. **Scan** — `FileScanner` walks the directory tree using `FileManager.enumerator` with prefetched resource keys. Events stream via `AsyncStream` to `ScanCoordinator`, which builds the `FileNode` tree with 50ms-throttled UI updates.

2. **Visualize** — The squarified treemap algorithm lays out children as near-square rectangles proportional to their size. SwiftUI `Canvas` draws thousands of rects in a single pass. Click to drill down; breadcrumbs to navigate back.

3. **Find Duplicates** — Files are grouped by size first (instant). Groups with 2+ files get a 4KB partial hash (fast). Remaining groups get a full incremental SHA-256 hash (thorough). Only true duplicates survive all three passes.

4. **Clean Up** — Files are moved to Trash via `FileManager.trashItem`. The trashed URL is captured so `UndoManager` can restore files with Cmd+Z. The file tree updates automatically after deletion.

## License

MIT
