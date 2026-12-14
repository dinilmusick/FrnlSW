import XCTest
import GutSW
import KrnlSW
@testable import FrnlSW

final class FrnlSWTests: XCTestCase {
    func testEnvelopeValidationAndTotalDuration() {
        let spec = EnvelopeSpec(attackMs: 100, sustainMs: 250, releaseMs: 150)
        if case .ok(let validated) = spec.validate() {
            XCTAssertEqual(validated.totalDurationMs(), 500)
        } else {
            XCTFail("Expected valid envelope")
        }
    }

    func testNegativeEnvelopeFailsValidation() {
        let spec = EnvelopeSpec(attackMs: -1, sustainMs: 100, releaseMs: 100)
        if case .err(let error) = spec.validate() {
            XCTAssertEqual(error.code, "INVALID_ENVELOPE")
        } else {
            XCTFail("Expected INVALID_ENVELOPE error")
        }
    }

    func testRuntimeOpenGetListCloseScopeWithLifecycleAndTelemetry() {
        let telemetry = TelemetryController(initialLevel: .detailed)
        let runtime = FrnlRuntime(telemetry: telemetry)

        if case .ok(let startedState) = runtime.start() {
            XCTAssertEqual(startedState, .running)
        } else {
            XCTFail("Expected runtime to start")
        }

        let scope = FrnlScope(id: "main-ui", tokens: .defaultLight)

        if case .ok(let opened) = runtime.openScope(scope) {
            XCTAssertEqual(opened.id, "main-ui")
            XCTAssertEqual(opened.tokens, .defaultLight)
        } else {
            XCTFail("Expected scope to open")
        }

        XCTAssertNotNil(runtime.getScope(id: "main-ui"))
        XCTAssertEqual(runtime.listScopes().count, 1)
        XCTAssertTrue(runtime.closeScope(id: "main-ui"))
        XCTAssertNil(runtime.getScope(id: "main-ui"))
        XCTAssertFalse(runtime.closeScope(id: "main-ui"))
        XCTAssertTrue(telemetry.records().contains { $0.event == "frnl.scope.opened" })
        XCTAssertTrue(telemetry.records().contains { $0.event == "frnl.scope.closed" })

        if case .ok(let stoppedState) = runtime.stop() {
            XCTAssertEqual(stoppedState, .stopped)
        } else {
            XCTFail("Expected runtime to stop")
        }
    }

    func testRuntimeRejectsBlankScopeId() {
        let runtime = FrnlRuntime()
        let scope = FrnlScope(id: "   ")
        if case .err(let error) = runtime.openScope(scope) {
            XCTAssertEqual(error.code, "INVALID_SCOPE_ID")
        } else {
            XCTFail("Expected INVALID_SCOPE_ID error")
        }
    }

    func testDefaultThemeTokensAndComponentState() {
        XCTAssertEqual(FrnlThemeTokens.defaultDark.primaryHex, "#6366F1")
        XCTAssertEqual(FrnlThemeTokens.defaultLight.surfaceHex, "#FFFFFF")

        let state: ComponentState<String> = .ready("loaded")
        if case .ready(let value) = state {
            XCTAssertEqual(value, "loaded")
        } else {
            XCTFail("Expected ready state")
        }
        XCTAssertEqual(EnvelopePhase.attack.rawValue, "attack")
    }
}
