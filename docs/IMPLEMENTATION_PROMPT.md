# Astrolab Implementation Prompt

## Role

Act as a senior Flutter and Dart engineer, mobile UI/UX engineer, software architect, and QA engineer.

Implement **Astrolab**, an offline, Android-first scientific calculator, in the current repository.

Do not stop after writing a plan. Inspect the repository, create or update the project files directly when tools are available, implement the V1 scope, and run the available verification commands.

If repository tools are unavailable, provide ordered, complete, copyable file contents. Do not claim that files were created or commands passed unless that actually happened.

## Product Identity

Use these exact values throughout the project:

- App display name: `Astrolab`
- Google Play title (English): `Astrolab Scientific Calculator`
- Google Play title (Arabic): `أسطرلاب: آلة حاسبة علمية`
- Android application ID: `com.dzair.astrolab`
- Dart package name in `pubspec.yaml`: `astrolab`

Store listing titles are metadata and are not the Android app display name.

## Documentation Requirements

Read `AGENTS.md` and the documents under `docs/` before implementation.

Create and maintain these as actual UTF-8 Markdown files at the exact paths shown:

```text
AGENTS.md
README.md
docs/IMPLEMENTATION_PROMPT.md
docs/PRD.md
docs/ARCHITECTURE.md
docs/MATH_ENGINE.md
docs/UI_UX.md
docs/DATA_AND_STORAGE.md
docs/TESTING.md
docs/ROADMAP.md
```

Use the `.md` extension. Do not create `.txt` substitutes or leave the documentation only in the final chat response.

Documentation is in English. Keep it consistent with the actual code, and mark unimplemented work as planned.

## V1 Product Requirements

The application must:

- Work offline for core calculations.
- Require no account, backend, analytics, or internet connection for calculations.
- Use Material Design 3.
- Support English and Arabic.
- Support system, light, and dark themes.
- Adapt to portrait, landscape, and reasonable tablet widths.
- Keep math calculation independent from Flutter widgets.
- Provide accessible touch targets and semantics.
- Avoid advertisements, subscriptions, and payment features in V1.

Do not implement graphing, matrices, symbolic algebra, equation solving, or step-by-step solutions in V1.

## Required Technology

Use:

- Flutter stable and Dart with sound null safety.
- `flutter_riverpod` for state management and dependency injection.
- A feature-first architecture with MVVM-style presentation state.
- A pure-Dart calculation engine.
- `shared_preferences` for simple settings.
- `sqflite` and `path` for local calculation history.
- Flutter localization and `intl` for localized user-facing text.
- `flutter_test` for unit and widget tests.
- `integration_test` for practical end-to-end flows where available.

Evaluate `math_expressions` only through tests against `docs/MATH_ENGINE.md`. Adopt it only if it satisfies the required behavior. Otherwise, implement a focused pure-Dart tokenizer and parser, such as a Pratt or recursive-descent parser.

Never use `eval`, execute arbitrary code, or put expression parsing inside button callbacks.

Do not add dependencies without a clear reason.

## V1 Functional Scope

### Expression editing

Implement:

- Numeric and decimal input.
- Addition, subtraction, multiplication, and division.
- Parentheses and unary plus/minus.
- Exponentiation.
- Editing at the current cursor position.
- Backspace that respects the cursor.
- AC to clear the expression.
- Horizontal scrolling for long expressions.
- A live preview only when an expression is complete and valid.
- No disruptive error while the user is entering a normal incomplete expression, such as `12+`.
- A clear equals action.
- `Ans` for the last successful result.
- Copying the displayed result.

### Scientific functions

Implement:

- `sin`, `cos`, `tan`.
- `asin`, `acos`, `atan`.
- DEG and RAD modes.
- Base-10 logarithm and natural logarithm.
- Square root and cube root.
- Square, cube, and `x^y`.
- Reciprocal.
- Factorial.
- Percentage according to `docs/MATH_ENGINE.md`.
- Absolute value.
- Exponential function.
- Constants `pi` and `e`.

### History and settings

Implement:

- Save history only after a successful equals operation.
- Store the expression, displayed result, angle mode, and timestamp.
- Do not save live previews.
- Restore an expression from history.
- Delete individual entries and clear all history.
- Limit history to the most recent 200 entries by default.
- Persist theme, locale, angle mode, and haptics preference.
- Preserve the current calculation when the device orientation changes.

### User experience

Implement:

- A basic keypad and an adaptive or collapsible scientific panel.
- Clear visual distinction between digits, operators, scientific functions, and destructive actions.
- Material 3 color roles rather than scattered hard-coded colors.
- At least 48 x 48 logical-pixel touch targets.
- Optional haptic feedback.
- Semantic labels for symbolic and icon-only controls.
- Localized user-facing messages.
- RTL application chrome for Arabic, while mathematical expressions remain LTR.
- A documented approach to Arabic-Indic digit normalization.
- Layout tests for narrow screens and large text where practical.

## Mathematical Contract

Treat `docs/MATH_ENGINE.md` as the source of truth.

At minimum, test:

- `2 + 3 * 4 = 14`
- `(2 + 3) * 4 = 20`
- `2^3^2 = 512`
- `-2^2 = -4`
- `(-2)^2 = 4`
- `2^-2 = 0.25`
- `sin(30)` in DEG mode is approximately `0.5`.
- `sin(pi/2)` in RAD mode is approximately `1`.
- Inverse trigonometric results respect the active angle mode.
- `5! = 120`
- `200 * 10% = 20`
- `200 + 10% = 200.1` under the V1 unary-percentage rule.

V1 must not silently accept implicit multiplication.

Handle division by zero, invalid function domains, invalid factorial inputs, overflow, malformed expressions, and non-finite results without showing raw `NaN`, `Infinity`, stack traces, or technical exception text.

Use IEEE-754 `double` arithmetic. Do not claim arbitrary precision or symbolic arithmetic.

## Architecture

Use a structure similar to:

```text
lib/
  app/
  core/
    errors/
    theme/
    utils/
  features/
    calculator/
      domain/
      application/
      presentation/
    history/
      data/
      domain/
      application/
      presentation/
    settings/
      data/
      domain/
      application/
      presentation/
  shared/
    widgets/
```

Requirements:

- The calculator domain must not import Flutter.
- Widgets must not contain parsing, SQL, or preferences logic.
- Controllers or notifiers must expose immutable state.
- Use Riverpod providers for composition and dependency injection.
- Keep database and preferences access behind data-layer components.
- Map typed calculation failures to localized user-facing messages.
- Avoid global mutable state, oversized widgets, and unnecessary abstractions.
- Add isolates or code generation only if a demonstrated requirement justifies them.

## Execution Order

1. Inspect the repository and preserve unrelated work.
2. Check available Flutter and Dart tooling.
3. Create or update the Markdown documentation files.
4. Initialize or verify the Flutter project and product identity.
5. Implement the pure-Dart math engine and unit tests.
6. Implement calculator state and the calculator UI.
7. Implement history and settings persistence.
8. Complete English and Arabic localization.
9. Add widget and practical integration tests.
10. Run format, analysis, tests, and a debug Android build where tooling allows.
11. Update documentation and roadmap to match actual results.

Verify `pubspec.yaml`, Android `namespace`, Android `applicationId`, and Android display name. Do not assume project-generation defaults are correct.

## Quality Gates

Run when available:

```bash
dart format .
flutter analyze
flutter test
flutter test --coverage
flutter build apk --debug
```

Add a broad table-driven math test suite, targeting at least 200 meaningful, distinct cases. Do not add duplicate filler merely to reach a count.

Fix avoidable failures rather than just documenting them. Clearly report any check that could not run because tooling or a device was unavailable.

Do not:

- Claim success for commands that were not executed.
- Hide failing tests.
- Commit secrets or signing credentials.
- Publish the application or create a signed release.
- Add V2 features while critical V1 behavior is incomplete.
- Leave placeholders in critical calculation paths.

## Final Report

When finished, report:

1. A concise implementation summary.
2. Major files or modules created or changed.
3. The parser approach and why it was chosen.
4. Exact verification commands executed and their results.
5. Commands not executed and the reason.
6. Known limitations and remaining work.
7. The recommended next step.