import XCTest
@testable import DiskAnalyzer

@MainActor
final class DuplicateDetectorTests: XCTestCase {

    func testNoDuplicates() async throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("dup_test_\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        for i in 0..<3 {
            let file = tempDir.appendingPathComponent("unique\(i).txt")
            let content = String(repeating: "content\(i) ", count: 200)
            try Data(content.utf8).write(to: file)
        }

        let root = FileNode(url: tempDir, isDirectory: true)
        for i in 0..<3 {
            let file = tempDir.appendingPathComponent("unique\(i).txt")
            let size = try FileManager.default.attributesOfItem(atPath: file.path)[.size] as! UInt64
            root.addChild(FileNode(url: file, isDirectory: false, fileSize: size))
        }

        let detector = DuplicateDetector()
        let groups = await detector.findDuplicates(in: root)
        XCTAssertTrue(groups.isEmpty)
    }

    func testFindsDuplicates() async throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("dup_test_\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let content = String(repeating: "duplicate content ", count: 100)
        let contentData = Data(content.utf8)

        for i in 0..<3 {
            try contentData.write(to: tempDir.appendingPathComponent("dup\(i).txt"))
        }

        let uniqueContent = String(repeating: "unique content ", count: 100)
        try Data(uniqueContent.utf8).write(to: tempDir.appendingPathComponent("unique.txt"))

        let root = FileNode(url: tempDir, isDirectory: true)
        let files = try FileManager.default.contentsOfDirectory(at: tempDir, includingPropertiesForKeys: [.fileSizeKey])
        for file in files {
            let values = try file.resourceValues(forKeys: [.fileSizeKey])
            let size = UInt64(values.fileSize ?? 0)
            root.addChild(FileNode(url: file, isDirectory: false, fileSize: size))
        }

        let detector = DuplicateDetector()
        let groups = await detector.findDuplicates(in: root)
        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(groups[0].count, 3)
    }

    func testSkipsSmallFiles() async throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("dup_test_\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let smallContent = Data("tiny".utf8)
        for i in 0..<3 {
            try smallContent.write(to: tempDir.appendingPathComponent("small\(i).txt"))
        }

        let root = FileNode(url: tempDir, isDirectory: true)
        for i in 0..<3 {
            let file = tempDir.appendingPathComponent("small\(i).txt")
            root.addChild(FileNode(url: file, isDirectory: false, fileSize: UInt64(smallContent.count)))
        }

        let detector = DuplicateDetector()
        let groups = await detector.findDuplicates(in: root)
        XCTAssertTrue(groups.isEmpty)
    }
}
