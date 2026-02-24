import XCTest
@testable import DiskAnalyzer

final class ByteFormatterTests: XCTestCase {

    func testZeroBytes() {
        XCTAssertEqual(ByteFormatter.format(0), "0 B")
    }

    func testBytes() {
        XCTAssertEqual(ByteFormatter.format(1), "1 B")
        XCTAssertEqual(ByteFormatter.format(512), "512 B")
        XCTAssertEqual(ByteFormatter.format(1023), "1023 B")
    }

    func testKilobytes() {
        XCTAssertEqual(ByteFormatter.format(1024), "1.00 KB")
        XCTAssertEqual(ByteFormatter.format(1536), "1.50 KB")
        XCTAssertEqual(ByteFormatter.format(10240), "10.0 KB")
        XCTAssertEqual(ByteFormatter.format(102400), "100 KB")
    }

    func testMegabytes() {
        XCTAssertEqual(ByteFormatter.format(1_048_576), "1.00 MB")
        XCTAssertEqual(ByteFormatter.format(5_242_880), "5.00 MB")
    }

    func testGigabytes() {
        XCTAssertEqual(ByteFormatter.format(1_073_741_824), "1.00 GB")
        XCTAssertEqual(ByteFormatter.format(10_737_418_240), "10.0 GB")
    }

    func testTerabytes() {
        XCTAssertEqual(ByteFormatter.format(1_099_511_627_776), "1.00 TB")
    }

    func testDetailedFormat() {
        let result = ByteFormatter.formatDetailed(1_048_576)
        XCTAssertTrue(result.contains("1.00 MB"))
        XCTAssertTrue(result.contains("bytes"))
    }

    func testDetailedSmall() {
        XCTAssertEqual(ByteFormatter.formatDetailed(512), "512 B")
    }
}
