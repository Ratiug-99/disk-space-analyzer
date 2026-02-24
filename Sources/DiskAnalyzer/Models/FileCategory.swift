import SwiftUI

enum FileCategory: String, CaseIterable, Sendable, Identifiable {
    case documents
    case images
    case videos
    case audio
    case archives
    case code
    case applications
    case system
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .documents: "Documents"
        case .images: "Images"
        case .videos: "Videos"
        case .audio: "Audio"
        case .archives: "Archives"
        case .code: "Code"
        case .applications: "Applications"
        case .system: "System"
        case .other: "Other"
        }
    }

    var color: Color {
        switch self {
        case .documents: .blue
        case .images: .green
        case .videos: .purple
        case .audio: .orange
        case .archives: .yellow
        case .code: .cyan
        case .applications: .red
        case .system: .gray
        case .other: .secondary
        }
    }

    var sfSymbol: String {
        switch self {
        case .documents: "doc.fill"
        case .images: "photo.fill"
        case .videos: "film.fill"
        case .audio: "music.note"
        case .archives: "archivebox.fill"
        case .code: "chevron.left.forwardslash.chevron.right"
        case .applications: "app.fill"
        case .system: "gearshape.fill"
        case .other: "doc.questionmark.fill"
        }
    }
}
