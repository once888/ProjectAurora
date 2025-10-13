# Project Aurora · Copilot Instructions

> **Note**: This project uses a generic "ProjectAurora" namespace. You can rename it to your actual app name using `./scripts/rename_project.sh` — see `RENAME_GUIDE.md` for details.

## Big-Picture Architecture

- SwiftUI + Combine app structured around MVVM. Views live in `ProjectAurora/Sources/Modules/**`, each paired with a `ViewModel` sitting beside it.
- Services conform to protocols declared in `Sources/Core/Protocols/` and are injected from `ProjectAuroraApp.swift` down into the module view models.
- App start-up flow: `AppViewModel` decides between onboarding (`Modules/Onboarding`), "What's New" (`Modules/WhatsNew`), or the root tab scaffold (`Modules/Root`).

## Key Conventions

- Theme system centralized in `Sources/Theme/Theme.swift`; prefer `Theme.Colors`, `Theme.Fonts`, and `Theme.Spacing` helpers over raw values.
- Persisted onboarding and "what's new" state via `UserDefaults` services; check `Sources/Modules/Onboarding/UserDefaultsOnboardingStatusService.swift` and `Sources/Services/WhatsNew/UserDefaultsWhatsNewService.swift` for patterns.
- Protocol-first services: prefer adding new protocol requirements and mock implementations under `Sources/Services`. Keep production wrappers (Firebase, Supabase, etc.) co-located.
- ViewModels are `@MainActor` and expose `@Published` state. They subscribe to services with Combine and store cancellables locally.

## Build & Test Workflow

- Open locally with `open ProjectAurora/ProjectAurora.xcodeproj`.
- CLI build: `xcodebuild -project ProjectAurora/ProjectAurora.xcodeproj -scheme ProjectAurora build`.
- CLI tests (iOS 17 sim): `xcodebuild -project ProjectAurora/ProjectAurora.xcodeproj -scheme ProjectAurora -destination 'platform=iOS Simulator,name=iPhone 15' test`.

## Working with Services

- Authentication: `AuthenticationService` protocol with Firebase and mock implementations. Inject through initializers instead of accessing singletons.
- Monetization: `MonetizationService` exposes async product lifecycle; mocks simulate purchases for previews/tests.
- Backend targeting configured via `Core/BackendConfiguration.swift`; extend this when adding new environments.

## UI Patterns

- Root navigation is a `TabView`; cross-module paths (e.g., showing the paywall) are triggered via bindings exposed by `RootViewModel`.
- Use SwiftUI materials (`.ultraThinMaterial`) and theming helpers for premium visual polish (see `Modules/Paywall/PaywallView.swift`).
- Previews pull in mock services—reuse existing mock types when adding new previews to keep things lightweight.

## When Adding Features

- Place new modules under `Sources/Modules/<Feature>` with `View`, `ViewModel`, and any local helpers.
- Define protocols in `Sources/Core/Protocols` when a service crosses module boundaries, then add concrete + mock implementations under `Sources/Services`.
- Wire new services in `ProjectAuroraApp.swift` so dependency injection stays centralized.
- Update tests in `ProjectAuroraTests/` alongside new logic; mock services already support injection for deterministic tests.
