import XCTest
@testable import FrnlSW

final class FrnlSWTests: XCTestCase {
    func testEnvelopeSpecValidation() {
        let valid = EnvelopeSpec(attackMs: 100, sustainMs: 200, releaseMs: 150)
        if case .err = valid.validate() {
            XCTFail("Expected valid envelope")
        }
        XCTAssertEqual(valid.totalDurationMs(), 450)

        let invalid = EnvelopeSpec(attackMs: -1, sustainMs: 200, releaseMs: 150)
        if case .ok = invalid.validate() {
            XCTFail("Expected negative envelope to fail")
        }
    }

    func testFrnlRuntimeScopes() {
        let runtime = FrnlRuntime()
        if case .ok = runtime.openScope(FrnlScope(id: " ")) {
            XCTFail("Expected blank scope id to fail")
        }
        let scope = FrnlScope(id: "main", tokens: .defaultLight)
        guard case .ok = runtime.openScope(scope) else {
            return XCTFail("Expected valid scope to open")
        }
        XCTAssertEqual(runtime.getScope(id: "main"), scope)
        XCTAssertEqual(runtime.listScopes().count, 1)
        XCTAssertTrue(runtime.closeScope(id: "main"))
    }
}
