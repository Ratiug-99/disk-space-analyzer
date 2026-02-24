import XCTest
@testable import DiskAnalyzer

@MainActor
final class SquarifyLayoutTests: XCTestCase {

    func testEmptyNodes() {
        let rects = SquarifyLayout.layout(nodes: [], in: CGRect(x: 0, y: 0, width: 100, height: 100))
        XCTAssertTrue(rects.isEmpty)
    }

    func testSingleNodeFillsRect() {
        let node = FileNode(url: URL(fileURLWithPath: "/tmp/a.txt"), isDirectory: false, fileSize: 100)
        let rects = SquarifyLayout.layout(nodes: [node], in: CGRect(x: 0, y: 0, width: 200, height: 100))

        XCTAssertEqual(rects.count, 1)
        XCTAssertEqual(rects[0].width, 200, accuracy: 0.01)
        XCTAssertEqual(rects[0].height, 100, accuracy: 0.01)
    }

    func testTwoEqualNodes() {
        let node1 = FileNode(url: URL(fileURLWithPath: "/tmp/a.txt"), isDirectory: false, fileSize: 100)
        let node2 = FileNode(url: URL(fileURLWithPath: "/tmp/b.txt"), isDirectory: false, fileSize: 100)
        let rect = CGRect(x: 0, y: 0, width: 200, height: 100)

        let rects = SquarifyLayout.layout(nodes: [node1, node2], in: rect)

        XCTAssertEqual(rects.count, 2)

        let totalArea = rects.reduce(0.0) { $0 + Double($1.width * $1.height) }
        let expectedArea = Double(rect.width * rect.height)
        XCTAssertEqual(totalArea, expectedArea, accuracy: 1.0)
    }

    func testTotalAreaPreserved() {
        let nodes = (0..<5).map { i in
            FileNode(
                url: URL(fileURLWithPath: "/tmp/file\(i).txt"),
                isDirectory: false,
                fileSize: UInt64((i + 1) * 100)
            )
        }
        let rect = CGRect(x: 0, y: 0, width: 400, height: 300)

        let rects = SquarifyLayout.layout(nodes: nodes, in: rect)

        XCTAssertFalse(rects.isEmpty)

        let totalArea = rects.reduce(0.0) { $0 + Double($1.width * $1.height) }
        let expectedArea = Double(rect.width * rect.height)
        XCTAssertEqual(totalArea, expectedArea, accuracy: 10.0)
    }

    func testRectsWithinBounds() {
        let nodes = (0..<10).map { i in
            FileNode(
                url: URL(fileURLWithPath: "/tmp/file\(i).txt"),
                isDirectory: false,
                fileSize: UInt64(100 * (i + 1))
            )
        }
        let bounds = CGRect(x: 10, y: 20, width: 300, height: 200)

        let rects = SquarifyLayout.layout(nodes: nodes, in: bounds)

        for rect in rects {
            XCTAssertGreaterThanOrEqual(rect.x, bounds.minX - 0.01)
            XCTAssertGreaterThanOrEqual(rect.y, bounds.minY - 0.01)
            XCTAssertLessThanOrEqual(rect.x + rect.width, bounds.maxX + 0.01)
            XCTAssertLessThanOrEqual(rect.y + rect.height, bounds.maxY + 0.01)
        }
    }

    func testZeroSizeNodes() {
        let node = FileNode(url: URL(fileURLWithPath: "/tmp/empty.txt"), isDirectory: false, fileSize: 0)
        let rects = SquarifyLayout.layout(nodes: [node], in: CGRect(x: 0, y: 0, width: 100, height: 100))
        XCTAssertTrue(rects.isEmpty)
    }

    func testReasonableAspectRatios() {
        let nodes = (0..<8).map { i in
            FileNode(
                url: URL(fileURLWithPath: "/tmp/file\(i).txt"),
                isDirectory: false,
                fileSize: UInt64((i + 1) * 500)
            )
        }
        let rects = SquarifyLayout.layout(nodes: nodes, in: CGRect(x: 0, y: 0, width: 400, height: 400))

        for rect in rects {
            let aspectRatio = max(rect.width / rect.height, rect.height / rect.width)
            XCTAssertLessThan(aspectRatio, 20.0)
        }
    }
}
