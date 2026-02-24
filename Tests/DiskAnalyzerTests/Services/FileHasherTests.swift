import XCTest
@testable import DiskAnalyzer

final class FileHasherTests: XCTestCase {

    private let hasher = FileHasher()

    func testPartialHashSmallFile() async throws {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("test_partial_\(UUID().uuidString).txt")
        let data = Data("Hello, World!".utf8)
        try data.write(to: fileURL)
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let hash = await hasher.partialHash(url: fileURL)
        XCTAssertNotNil(hash)
        XCTAssertEqual(hash?.count, 64) // SHA256 = 64 hex chars
    }

    func testFullHashSmallFile() async throws {
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("test_full_\(UUID().uuidString).txt")
        let data = Data("Hello, World!".utf8)
        try data.write(to: fileURL)
        defer { try? FileManager.default.removeItem(at: fileURL) }

        let hash = await hasher.fullHash(url: fileURL)
        XCTAssertNotNil(hash)
        XCTAssertEqual(hash?.count, 64)
    }

    func testIdenticalFiles() async throws {
        let tempDir = FileManager.default.temporaryDirectory
        let content = Data("Duplicate content test".utf8)

        let file1 = tempDir.appendingPathComponent("dup1_\(UUID().uuidString).txt")
        let file2 = tempDir.appendingPathComponent("dup2_\(UUID().uuidString).txt")
        try content.write(to: file1)
        try content.write(to: file2)
        defer {
            try? FileManager.default.removeItem(at: file1)
            try? FileManager.default.removeItem(at: file2)
        }

        let hash1 = await hasher.fullHash(url: file1)
        let hash2 = await hasher.fullHash(url: file2)
        XCTAssertEqual(hash1, hash2)
    }

    func testDifferentFiles() async throws {
        let tempDir = FileManager.default.temporaryDirectory
        let file1 = tempDir.appendingPathComponent("diff1_\(UUID().uuidString).txt")
        let file2 = tempDir.appendingPathComponent("diff2_\(UUID().uuidString).txt")
        try Data("Content A".utf8).write(to: file1)
        try Data("Content B".utf8).write(to: file2)
        defer {
            try? FileManager.default.removeItem(at: file1)
            try? FileManager.default.removeItem(at: file2)
        }

        let hash1 = await hasher.fullHash(url: file1)
        let hash2 = await hasher.fullHash(url: file2)
        XCTAssertNotEqual(hash1, hash2)
    }

    func testNonexistentFile() async {
        let url = URL(fileURLWithPath: "/tmp/nonexistent_\(UUID().uuidString).txt")
        let partial = await hasher.partialHash(url: url)
        let full = await hasher.fullHash(url: url)
        XCTAssertNil(partial)
        XCTAssertNil(full)
    }
}
