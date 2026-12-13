# FrnlSW

Frontend Semantic UI Runtime (`Frnl`) for Swift / iOS in the **ULTRST Armada** ecosystem.

## Responsibilities
- Attaches `ComponentState`, state-resolved events, and theme tokens directly to SwiftUI components
- Attack/Sustain/Release (`EnvelopeSpec`) visual parameter contracts
- Runtime boundary validation via `FrnlRuntime`

## Layering
`GutSW` -> `KrnlSW` -> `FrnlSW` -> `KloksSW` -> `FloksSW` -> `SkipoSW`.

## Build & Test
```bash
swift test
```
