import Foundation
import GutSW
import KrnlSW

public typealias FrnlError = GutError
public typealias FrnlResult<T: Sendable> = GutResult<T>

public enum EnvelopePhase: String, Equatable, Sendable {
    case attack
    case sustain
    case release
}

public struct EnvelopeSpec: Equatable, Sendable {
    public let attackMs: Int64
    public let sustainMs: Int64
    public let releaseMs: Int64

    public init(attackMs: Int64 = 120, sustainMs: Int64 = 240, releaseMs: Int64 = 160) {
        self.attackMs = attackMs
        self.sustainMs = sustainMs
        self.releaseMs = releaseMs
    }

    public func validate() -> GutResult<EnvelopeSpec> {
        if attackMs < 0 || sustainMs < 0 || releaseMs < 0 {
            return .err(GutError(code: "INVALID_ENVELOPE", message: "Envelope durations must be non-negative"))
        }
        return .ok(self)
    }

    public func totalDurationMs() -> Int64 {
        attackMs + sustainMs + releaseMs
    }
}

public struct FrnlThemeTokens: Equatable, Sendable {
    public let primaryHex: String
    public let surfaceHex: String
    public let textHex: String
    public let accentHex: String
    public let cornerRadiusDp: Int
    public let spacingDp: Int

    public init(
        primaryHex: String,
        surfaceHex: String,
        textHex: String,
        accentHex: String,
        cornerRadiusDp: Int,
        spacingDp: Int
    ) {
        self.primaryHex = primaryHex
        self.surfaceHex = surfaceHex
        self.textHex = textHex
        self.accentHex = accentHex
        self.cornerRadiusDp = cornerRadiusDp
        self.spacingDp = spacingDp
    }

    public static let defaultDark = FrnlThemeTokens(
        primaryHex: "#6366F1",
        surfaceHex: "#0F172A",
        textHex: "#F8FAFC",
        accentHex: "#22D3EE",
        cornerRadiusDp: 12,
        spacingDp: 16
    )

    public static let defaultLight = FrnlThemeTokens(
        primaryHex: "#4F46E5",
        surfaceHex: "#FFFFFF",
        textHex: "#0F172A",
        accentHex: "#0891B2",
        cornerRadiusDp: 12,
        spacingDp: 16
    )
}

public enum ComponentState<T: Sendable>: Sendable {
    case idle
    case loading
    case ready(T)
    case failed(code: String, message: String)
}

public struct FrnlScope: Equatable, Sendable {
    public let id: String
    public let tokens: FrnlThemeTokens
    public let envelope: EnvelopeSpec

    public init(
        id: String,
        tokens: FrnlThemeTokens = .defaultDark,
        envelope: EnvelopeSpec = EnvelopeSpec()
    ) {
        self.id = id
        self.tokens = tokens
        self.envelope = envelope
    }
}

public final class FrnlRuntime {
    private var scopes: [String: FrnlScope] = [:]
    private let telemetry: TelemetryController?
    public let lifecycle: ServiceLifecycle

    public init(telemetry: TelemetryController? = nil) {
        self.telemetry = telemetry
        self.lifecycle = ServiceLifecycle(telemetry: telemetry)
    }

    public func start() -> GutResult<ServiceState> {
        if lifecycle.state == .uninitialized {
            let initRes = lifecycle.initialize()
            if case .err = initRes { return initRes }
            let readyRes = lifecycle.markReady()
            if case .err = readyRes { return readyRes }
        }
        return lifecycle.start()
    }

    public func stop() -> GutResult<ServiceState> {
        lifecycle.stop()
    }

    public func openScope(_ scope: FrnlScope) -> GutResult<FrnlScope> {
        guard !GutStrings.isBlankOrEmpty(scope.id) else {
            return .err(GutError(code: "INVALID_SCOPE_ID", message: "Scope ID must not be blank"))
        }
        if case .err(let error) = scope.envelope.validate() {
            return .err(error)
        }
        scopes[scope.id] = scope
        telemetry?.record(
            event: "frnl.scope.opened",
            requiredLevel: .standard,
            attributes: ["scopeId": scope.id]
        )
        return .ok(scope)
    }

    public func getScope(id: String) -> FrnlScope? { scopes[id] }

    @discardableResult
    public func closeScope(id: String) -> Bool {
        let removed = scopes.removeValue(forKey: id) != nil
        if removed {
            telemetry?.record(
                event: "frnl.scope.closed",
                requiredLevel: .standard,
                attributes: ["scopeId": id]
            )
        }
        return removed
    }

    public func listScopes() -> [FrnlScope] { Array(scopes.values) }
}
