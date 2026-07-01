import XCTest
@testable import PicUploaderCore

final class ObjectKeyGeneratorTests: XCTestCase {
    func testGeneratedObjectKeyUsesSafeNameAndPrefix() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let date = calendar.date(from: DateComponents(
            timeZone: TimeZone(secondsFromGMT: 0),
            year: 2026,
            month: 7,
            day: 1,
            hour: 9,
            minute: 35,
            second: 30
        ))!
        let generator = ObjectKeyGenerator(
            calendar: calendar,
            dateProvider: { date },
            idProvider: { "ABC-123_def" }
        )

        let key = generator.makeObjectKey(
            for: URL(fileURLWithPath: "/tmp/中文 文件.PNG"),
            prefix: "/uploads/"
        )

        XCTAssertEqual(key, "uploads/2026/07/01/093530-abc123de.png")
    }

    func testGeneratedObjectKeyDefaultsMissingExtensionToBin() {
        let generator = ObjectKeyGenerator(
            dateProvider: { Date(timeIntervalSince1970: 0) },
            idProvider: { "abcdef12" }
        )

        let key = generator.makeObjectKey(for: URL(fileURLWithPath: "/tmp/file"), prefix: "")

        XCTAssertTrue(key.hasSuffix("-abcdef12.bin"))
    }
}
