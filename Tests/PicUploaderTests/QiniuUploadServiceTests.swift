import XCTest
@testable import PicUploaderCore

final class QiniuUploadServiceTests: XCTestCase {
    func testCDNURLConstructionEncodesPathSegments() {
        let url = QiniuUploadService.makeCDNURL(
            baseURL: "cdn.example.com/",
            objectKey: "uploads/中文 文件.png"
        )

        XCTAssertEqual(url, "https://cdn.example.com/uploads/%E4%B8%AD%E6%96%87%20%E6%96%87%E4%BB%B6.png")
    }
}
