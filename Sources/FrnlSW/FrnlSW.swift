import Foundation

public struct FrnlError: Error, Equatable, Sendable {
    public let code: String
    public let message: String

    public init(code: String, message: String) {
        self.code = code
        self.message = message
    }
}

public enum FrnlResult<T: Sendable>: Sendable {
    case ok(T)
    case err(FrnlError)
}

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

    public func validate() -> FrnlResult<EnvelopeSpec> {
        if attackMs < 0 || sustainMs < 0 || releaseMs < 0 {
            return .err(FrnlError(code: "INVALID_ENVELOPE", message: "Envelope durations must be non-negative"))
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

    public init() {}

    public func openScope(_ scope: FrnlScope) -> FrnlResult<FrnlScope> {
        guard !scope.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return .err(FrnlError(code: "INVALID_SCOPE_ID", message: "Scope ID must not be blank"))
        }
        if case .err(let error) = scope.envelope.validate() {
            return .err(error)
        }
        scopes[scope.id] = scope
        return .ok(scope)
    }

    public func getScope(id: String) -> FrnlScope? { scopes[id] }

    @discardableResult
    public func closeScope(id: String) -> Bool { scopes.removeValue(forKey: id) != nil }

    public func listScopes() -> [FrnlScope] { Array(scopes.values) }
}
