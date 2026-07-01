import XCTest
@testable import PicUploaderCore

final class ConfigTests: XCTestCase {
    func testConfigNormalization() {
        let config = QiniuConfig(
            accessKey: " ak ",
            bucket: " bucket ",
            uploadHost: "up.qiniup.com/",
            cdnBaseURL: "https://cdn.example.com///",
            objectPrefix: "/uploads/images/"
        ).normalized

        XCTAssertEqual(config.accessKey, "ak")
        XCTAssertEqual(config.bucket, "bucket")
        XCTAssertEqual(config.uploadHost, "https://up.qiniup.com")
        XCTAssertEqual(config.cdnBaseURL, "https://cdn.example.com")
        XCTAssertEqual(config.objectPrefix, "uploads/images")
    }
}
