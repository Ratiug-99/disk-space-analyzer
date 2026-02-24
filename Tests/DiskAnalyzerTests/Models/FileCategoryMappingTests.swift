import XCTest
@testable import DiskAnalyzer

final class FileCategoryMappingTests: XCTestCase {

    func testDocumentsMapping() {
        for ext in ["pdf", "doc", "docx", "txt", "xlsx", "pptx", "md"] {
            XCTAssertEqual(FileCategoryMapping.category(forExtension: ext), .documents, "Failed for \(ext)")
        }
    }

    func testImagesMapping() {
        for ext in ["jpg", "jpeg", "png", "gif", "svg", "webp", "heic"] {
            XCTAssertEqual(FileCategoryMapping.category(forExtension: ext), .images, "Failed for \(ext)")
        }
    }

    func testVideosMapping() {
        for ext in ["mp4", "mov", "avi", "mkv", "webm"] {
            XCTAssertEqual(FileCategoryMapping.category(forExtension: ext), .videos, "Failed for \(ext)")
        }
    }

    func testAudioMapping() {
        for ext in ["mp3", "wav", "aac", "flac", "m4a"] {
            XCTAssertEqual(FileCategoryMapping.category(forExtension: ext), .audio, "Failed for \(ext)")
        }
    }

    func testArchivesMapping() {
        for ext in ["zip", "tar", "gz", "7z", "rar", "dmg"] {
            XCTAssertEqual(FileCategoryMapping.category(forExtension: ext), .archives, "Failed for \(ext)")
        }
    }

    func testCodeMapping() {
        for ext in ["swift", "py", "js", "ts", "java", "go", "rs", "html", "css"] {
            XCTAssertEqual(FileCategoryMapping.category(forExtension: ext), .code, "Failed for \(ext)")
        }
    }

    func testApplicationsMapping() {
        for ext in ["app", "exe", "dylib", "framework"] {
            XCTAssertEqual(FileCategoryMapping.category(forExtension: ext), .applications, "Failed for \(ext)")
        }
    }

    func testSystemMapping() {
        for ext in ["plist", "log", "conf", "cache", "tmp"] {
            XCTAssertEqual(FileCategoryMapping.category(forExtension: ext), .system, "Failed for \(ext)")
        }
    }

    func testUnknownExtension() {
        XCTAssertEqual(FileCategoryMapping.category(forExtension: "xyz123"), .other)
    }

    func testEmptyExtension() {
        XCTAssertEqual(FileCategoryMapping.category(forExtension: ""), .other)
    }

    func testCaseInsensitive() {
        XCTAssertEqual(FileCategoryMapping.category(forExtension: "PDF"), .documents)
        XCTAssertEqual(FileCategoryMapping.category(forExtension: "JPG"), .images)
        XCTAssertEqual(FileCategoryMapping.category(forExtension: "Swift"), .code)
    }

    func testDotPrefix() {
        XCTAssertEqual(FileCategoryMapping.category(forExtension: ".pdf"), .documents)
        XCTAssertEqual(FileCategoryMapping.category(forExtension: ".mp4"), .videos)
    }

    func testURLCategory() {
        let pdfURL = URL(fileURLWithPath: "/tmp/document.pdf")
        let imgURL = URL(fileURLWithPath: "/tmp/photo.jpg")
        let noExtURL = URL(fileURLWithPath: "/tmp/noext")

        XCTAssertEqual(FileCategoryMapping.category(for: pdfURL), .documents)
        XCTAssertEqual(FileCategoryMapping.category(for: imgURL), .images)
        XCTAssertEqual(FileCategoryMapping.category(for: noExtURL), .other)
    }
}
