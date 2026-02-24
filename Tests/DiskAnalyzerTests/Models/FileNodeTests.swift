import XCTest
@testable import DiskAnalyzer

@MainActor
final class FileNodeTests: XCTestCase {

    func testFileNodeCreation() {
        let url = URL(fileURLWithPath: "/tmp/test.txt")
        let node = FileNode(url: url, isDirectory: false, fileSize: 1024)

        XCTAssertEqual(node.name, "test.txt")
        XCTAssertFalse(node.isDirectory)
        XCTAssertEqual(node.fileSize, 1024)
        XCTAssertEqual(node.totalSize, 1024)
        XCTAssertEqual(node.category, .documents)
        XCTAssertTrue(node.children.isEmpty)
        XCTAssertNil(node.parent)
    }

    func testDirectoryNodeCreation() {
        let url = URL(fileURLWithPath: "/tmp/testdir")
        let node = FileNode(url: url, isDirectory: true)

        XCTAssertEqual(node.name, "testdir")
        XCTAssertTrue(node.isDirectory)
        XCTAssertEqual(node.fileSize, 0)
        XCTAssertEqual(node.totalSize, 0)
    }

    func testAddRemoveChild() {
        let parent = FileNode(url: URL(fileURLWithPath: "/tmp/parent"), isDirectory: true)
        let child = FileNode(url: URL(fileURLWithPath: "/tmp/parent/child.txt"), isDirectory: false, fileSize: 512)

        parent.addChild(child)
        XCTAssertEqual(parent.children.count, 1)
        XCTAssertTrue(child.parent === parent)

        parent.removeChild(child)
        XCTAssertTrue(parent.children.isEmpty)
        XCTAssertNil(child.parent)
    }

    func testRecursiveSize() {
        let root = FileNode(url: URL(fileURLWithPath: "/tmp/root"), isDirectory: true)
        let file1 = FileNode(url: URL(fileURLWithPath: "/tmp/root/a.txt"), isDirectory: false, fileSize: 100)
        let file2 = FileNode(url: URL(fileURLWithPath: "/tmp/root/b.txt"), isDirectory: false, fileSize: 200)
        let subdir = FileNode(url: URL(fileURLWithPath: "/tmp/root/sub"), isDirectory: true)
        let file3 = FileNode(url: URL(fileURLWithPath: "/tmp/root/sub/c.txt"), isDirectory: false, fileSize: 300)

        root.addChild(file1)
        root.addChild(file2)
        root.addChild(subdir)
        subdir.addChild(file3)

        root.recalculateSizeRecursive()

        XCTAssertEqual(subdir.totalSize, 300)
        XCTAssertEqual(root.totalSize, 600)
    }

    func testCounts() {
        let root = FileNode(url: URL(fileURLWithPath: "/tmp/root"), isDirectory: true)
        let file1 = FileNode(url: URL(fileURLWithPath: "/tmp/root/a.txt"), isDirectory: false, fileSize: 100)
        let subdir = FileNode(url: URL(fileURLWithPath: "/tmp/root/sub"), isDirectory: true)
        let file2 = FileNode(url: URL(fileURLWithPath: "/tmp/root/sub/b.txt"), isDirectory: false, fileSize: 200)

        root.addChild(file1)
        root.addChild(subdir)
        subdir.addChild(file2)

        XCTAssertEqual(root.fileCount, 2)
        XCTAssertEqual(root.directoryCount, 2)
    }

    func testFlatFiles() {
        let root = FileNode(url: URL(fileURLWithPath: "/tmp/root"), isDirectory: true)
        let file1 = FileNode(url: URL(fileURLWithPath: "/tmp/root/a.txt"), isDirectory: false, fileSize: 100)
        let subdir = FileNode(url: URL(fileURLWithPath: "/tmp/root/sub"), isDirectory: true)
        let file2 = FileNode(url: URL(fileURLWithPath: "/tmp/root/sub/b.txt"), isDirectory: false, fileSize: 200)

        root.addChild(file1)
        root.addChild(subdir)
        subdir.addChild(file2)

        let files = root.flatFiles()
        XCTAssertEqual(files.count, 2)
        XCTAssertTrue(files.allSatisfy { !$0.isDirectory })
    }

    func testPathFromRoot() {
        let root = FileNode(url: URL(fileURLWithPath: "/tmp/root"), isDirectory: true)
        let subdir = FileNode(url: URL(fileURLWithPath: "/tmp/root/sub"), isDirectory: true)
        let file = FileNode(url: URL(fileURLWithPath: "/tmp/root/sub/file.txt"), isDirectory: false, fileSize: 100)

        root.addChild(subdir)
        subdir.addChild(file)

        let path = file.path
        XCTAssertEqual(path.count, 3)
        XCTAssertTrue(path[0] === root)
        XCTAssertTrue(path[1] === subdir)
        XCTAssertTrue(path[2] === file)
    }

    func testDepth() {
        let root = FileNode(url: URL(fileURLWithPath: "/tmp/root"), isDirectory: true)
        let subdir = FileNode(url: URL(fileURLWithPath: "/tmp/root/sub"), isDirectory: true)
        let file = FileNode(url: URL(fileURLWithPath: "/tmp/root/sub/file.txt"), isDirectory: false, fileSize: 100)

        root.addChild(subdir)
        subdir.addChild(file)

        XCTAssertEqual(root.depth, 0)
        XCTAssertEqual(subdir.depth, 1)
        XCTAssertEqual(file.depth, 2)
    }

    func testSortedChildren() {
        let root = FileNode(url: URL(fileURLWithPath: "/tmp/root"), isDirectory: true)
        let small = FileNode(url: URL(fileURLWithPath: "/tmp/root/small.txt"), isDirectory: false, fileSize: 10)
        let large = FileNode(url: URL(fileURLWithPath: "/tmp/root/large.txt"), isDirectory: false, fileSize: 1000)
        let medium = FileNode(url: URL(fileURLWithPath: "/tmp/root/medium.txt"), isDirectory: false, fileSize: 100)

        root.addChild(small)
        root.addChild(large)
        root.addChild(medium)

        let sorted = root.sortedChildren
        XCTAssertEqual(sorted[0].fileSize, 1000)
        XCTAssertEqual(sorted[1].fileSize, 100)
        XCTAssertEqual(sorted[2].fileSize, 10)
    }

    func testHashableEquatable() {
        let node1 = FileNode(url: URL(fileURLWithPath: "/tmp/a.txt"), isDirectory: false, fileSize: 100)
        let node2 = FileNode(url: URL(fileURLWithPath: "/tmp/a.txt"), isDirectory: false, fileSize: 100)

        XCTAssertNotEqual(node1, node2)
        XCTAssertEqual(node1, node1)
    }
}
