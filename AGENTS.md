# AGENTS.md

## Project Identity

This repository contains **Astrolab**, an offline, Android-first scientific calculator built with Flutter.

- App display name: `Astrolab`
- Google Play title (English): `Astrolab Scientific Calculator`
- Google Play title (Arabic): `أسطرلاب: آلة حاسبة علمية`
- Android application ID: `com.dzair.astrolab`
- Dart package name: `astrolab`

The Play Store titles are listing metadata. The Android app display name is `Astrolab`.

## Purpose

These instructions apply to AI coding agents and human contributors working in this repository.

Correct mathematical behavior, maintainable architecture, accessibility, and truthful verification take priority over adding features quickly.

## Read Before Making Changes

Read the relevant project documentation before changing code:

- `docs/PRD.md` — product scope and acceptance criteria.
- `docs/ARCHITECTURE.md` — module boundaries and application flow.
- `docs/MATH_ENGINE.md` — expression grammar, precedence, and math behavior.
- `docs/UI_UX.md` — interface, localization, and accessibility requirements.
- `docs/DATA_AND_STORAGE.md` — history and settings persistence.
- `docs/TESTING.md` — testing requirements and verification commands.
- `docs/ROADMAP.md` — implementation status.

If implementation and documentation disagree, investigate the discrepancy. Update the documentation when intentionally changing behavior.

## Documentation File Requirements

- Store project documentation as actual UTF-8 Markdown files ending in `.md`.
- Use the paths listed in the repository structure and in `docs/ROADMAP.md`.
- Do not create `.txt` substitutes for Markdown documents.
- When repository tools are available, create or edit files directly in the repository rather than only printing their contents in the final response.
- Keep documentation in English unless a document explicitly requires otherwise.
- Mark planned or incomplete features clearly. Do not describe planned functionality as implemented.

## Technology

- Flutter stable and Dart with sound null safety.
- Material Design 3.
- Riverpod for application state and dependency injection.
- SQLite through `sqflite` for calculation history.
- SharedPreferences for simple settings.
- Flutter localization and `intl` for user-facing localization.
- `flutter_test` for unit and widget tests.
- Integration tests where the environment permits.

Do not add a backend, account system, analytics, advertisements, or payment flow to V1.

## Common Commands

Run commands from the repository root:

```bash
flutter pub get
dart format .
flutter analyze
flutter test
flutter test --coverage
flutter build apk --debug
```

To check formatting without modifying files:

```bash
dart format --output=none --set-exit-if-changed .
```

Integration tests may require an emulator or physical device. If a tool or device is unavailable, report that fact rather than claiming the command passed.

## Architecture Rules

1. Keep the calculation engine in pure Dart. It must not import Flutter.
2. Keep parsing and evaluation out of widgets and button callbacks.
3. Keep SQL and SharedPreferences access out of presentation code.
4. Expose immutable UI state through Riverpod controllers or notifiers.
5. Use repositories or small adapters to hide persistence details.
6. Prefer small, testable modules over unnecessary abstraction layers.
7. Do not introduce code generation, isolates, or additional architectural frameworks without a demonstrated need.
8. Avoid global mutable state, oversized widgets, and unnecessary `dynamic` usage.
9. Preserve unrelated work in the repository.

A simplified calculation flow is:

```text
User input
  -> Calculator controller
  -> Input normalization
  -> Parser and evaluator
  -> Result formatter
  -> Immutable UI state
```

Successful calculations are saved separately:

```text
Successful equals action
  -> History repository
  -> SQLite
```

## Mathematical Invariants

Do not change these behaviors without updating `docs/MATH_ENGINE.md` and the relevant tests:

- Multiplication and division take precedence over addition and subtraction.
- Exponentiation is right-associative: `2^3^2 = 512`.
- Unary minus has lower precedence than exponentiation: `-2^2 = -4`.
- Parenthesized negation behaves normally: `(-2)^2 = 4`.
- Negative exponents are supported: `2^-2 = 0.25`.
- Trigonometric input and inverse-trigonometric output respect the active angle mode.
- V1 percentage is a unary postfix operator meaning division by 100.
- V1 does not silently accept implicit multiplication.
- History is saved only after a successful equals action, not after live previews.
- Invalid expressions must not crash the application.
- Raw `NaN`, `Infinity`, stack traces, and technical exception text must not be shown to users.

## UI and Localization Rules

- Use Material 3 theme roles instead of scattering hard-coded colors.
- Provide system, light, and dark themes.
- Support English and Arabic user-facing text.
- Keep mathematical expressions left-to-right, including in Arabic RTL layouts.
- Use touch targets of at least 48 x 48 logical pixels.
- Provide semantic labels for symbolic and icon-only controls.
- Test narrow screens, landscape orientation, and large text scaling.
- Do not add user-visible strings directly to widgets when a localization resource is appropriate.

## Dependency Rules

Before adding a dependency:

1. Explain why current dependencies or the Dart/Flutter standard libraries are insufficient.
2. Check compatibility with the project’s resolved Flutter and Dart versions.
3. Keep the dependency scope narrow.
4. Document important architectural or behavioral effects.

Do not upgrade unrelated packages as part of a focused change.

## Testing Requirements

For math changes, add or update tests for:

- Precedence, associativity, unary operators, and parentheses.
- DEG and RAD behavior.
- Function domains and invalid inputs.
- Division by zero and non-finite results.
- Factorial boundaries and overflow.
- Incomplete and malformed expressions.
- Number formatting and floating-point tolerances.

For controller changes, test state transitions and cursor behavior.

For UI changes, test affected widgets, accessibility semantics, and responsive layouts where practical.

For persistence changes, test saving, reading, deletion, history limits, and migrations where applicable.

Do not weaken or remove valid tests merely to make a test suite pass.

## Definition of Done

A change is complete when:

- It satisfies the relevant requirement.
- It follows the project’s module boundaries.
- Appropriate tests are added or updated.
- Formatting and analysis are run when tooling is available.
- Relevant tests are run and their actual results are reported.
- Documentation is updated when behavior, architecture, storage, or commands change.
- No unrelated files are rewritten.
- No secrets, credentials, local machine paths, or build artifacts are added.

## Delivery and Reporting

Keep changes focused and reviewable. Do not publish the application or create a signed release unless explicitly requested.

In the final report, state:

- What changed.
- Which tests and checks were actually run.
- Which checks were not run and why.
- Any known limitations or remaining work.

Never claim that a file was created or a command succeeded unless that actually happened.