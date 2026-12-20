import XCTest
@testable import iPhoneUse

final class LocalAccessTests: XCTestCase {
    func testLocalAPIRequiresExplicitOptIn() {
        XCTAssertFalse(LocalAccess.requested(arguments: []))
        XCTAssertFalse(LocalAccess.requested(arguments: ["--resident-quiet"]))
        XCTAssertFalse(LocalAccess.requested(arguments: ["--local-api=false"]))
        XCTAssertFalse(LocalAccess.requested(arguments: ["--workbench-preview", "test.png", "--local-api"]))
        XCTAssertFalse(LocalAccess.requested(arguments: ["--offline", "--local-api"]))
        XCTAssertTrue(LocalAccess.requested(arguments: ["--desktop", "--local-api"]))
    }
}
