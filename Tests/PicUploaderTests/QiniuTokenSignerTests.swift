import XCTest
@testable import PicUploaderCore

final class QiniuTokenSignerTests: XCTestCase {
    func testUploadTokenShapeAndPolicy() throws {
        let token = try QiniuTokenSigner().makeUploadToken(
            accessKey: "access",
            secretKey: "secret",
            bucket: "bucket",
            objectKey: "uploads/test.png",
            deadline: Date(timeIntervalSince1970: 1_800_000_000)
        )
        let parts = token.split(separator: ":")

        XCTAssertEqual(parts.count, 3)
        XCTAssertEqual(parts[0], "access")
        XCTAssertFalse(parts[1].isEmpty)
        XCTAssertFalse(parts[2].isEmpty)
    }
}
