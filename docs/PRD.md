# Product Requirements Document

## 1. Product

- Product name: Astrolab
- Release scope: V1
- Primary platform: Android
- Framework: Flutter
- Status: Requirements baseline; update as implementation progresses

## 2. Product Identity

| Item | Value |
|---|---|
| App display name | `Astrolab` |
| Store title (English) | `Astrolab Scientific Calculator` |
| Store title (Arabic) | `أسطرلاب: آلة حاسبة علمية` |
| Android application ID | `com.dzair.astrolab` |
| Dart package name | `astrolab` |

The store titles are listing metadata. The Android app display name is `Astrolab`.

## 3. Problem Statement

Users need a scientific calculator that is accurate within clearly documented numeric limits, easy to use on a phone, and available without a network connection.

Astrolab aims to provide clear expression editing, predictable mathematical behavior, local calculation history, and an interface that works in both English and Arabic.

## 4. Product Goals

- Evaluate scientific expressions according to a documented mathematical contract.
- Make expressions easy to enter, inspect, and edit.
- Show immediate but non-disruptive previews for valid expressions.
- Provide a polished Material Design 3 experience.
- Support Arabic RTL layouts while keeping equations readable.
- Work offline for core functionality.
- Keep user data local.
- Keep the mathematical engine independently testable.

## 5. Non-Goals for V1

- Graph plotting.
- Matrices and vectors.
- Complex numbers.
- Symbolic simplification.
- Equation solving.
- Step-by-step solutions.
- Cloud synchronization.
- Accounts or social features.
- Advertisements, subscriptions, or payments.
- Arbitrary-precision or computer algebra system behavior.

## 6. Target Users

### Students

Need trigonometry, powers, roots, logarithms, reusable history, and clear errors.

### Engineers and Technical Users

Need predictable operator precedence, angle modes, and reliable expression editing.

### General Users

Need familiar arithmetic with optional access to scientific functions.

## 7. Core User Stories

- As a user, I can enter and edit an expression before evaluating it.
- As a user, I can move the cursor and correct part of an expression.
- As a user, I see a preview only when the expression is complete and valid.
- As a user, I can switch between DEG and RAD.
- As a user, I can reuse the last successful result through `Ans`.
- As a user, I can reopen a calculation from local history.
- As a user, I can delete an individual history entry or clear all history.
- As an Arabic user, I can use an RTL interface while equations remain readable.
- As a user, I can select system, light, or dark appearance.
- As a user, I receive an understandable error instead of a crash.

## 8. Functional Requirements

### Calculator

- Basic arithmetic, decimal numbers, parentheses, unary signs, and powers.
- Scientific functions defined in `docs/MATH_ENGINE.md`.
- Cursor-based insertion and deletion.
- AC, backspace, equals, and `Ans`.
- Live preview for valid, complete expressions.
- Incomplete input must not produce a disruptive error during normal editing.
- Localized handling of mathematical errors.
- Copying the displayed result.

### History

- Save successful equals operations only.
- Store expression, displayed result, angle mode, and timestamp.
- Restore expressions from history.
- Delete individual entries and clear all entries.
- Retain at most the latest 200 entries by default.

### Settings

- Theme: system, light, or dark.
- Locale: system where supported, English, or Arabic.
- Angle mode: DEG or RAD.
- Optional haptics.
- Additional display settings only if implemented and tested.

## 9. Non-Functional Requirements

- Core functionality works offline.
- Mathematical logic can be tested independently from Flutter UI.
- Persistence failures must not crash a successful calculation.
- UI remains usable on narrow screens and with increased text size.
- No credentials or personal data are required.
- Mathematical limitations are documented honestly.

## 10. Acceptance Criteria

V1 is ready for release consideration when:

1. A user can enter, edit, evaluate, and copy a scientific expression.
2. Precedence and angle behavior match `docs/MATH_ENGINE.md`.
3. Invalid expressions and mathematical domain errors do not crash the app.
4. Successful calculations can be saved to and restored from local history.
5. Settings persist across application restarts.
6. The current calculation survives orientation changes.
7. English and Arabic layouts are usable.
8. Light and dark themes are consistent.
9. Critical screens do not overflow at agreed test sizes.
10. Appropriate math, controller, and widget tests pass in the available environment.
11. Static analysis and a debug Android build pass, or unavailable tooling is reported clearly.

## 11. Release Considerations

Before public release:

- Verify the application ID and Android display name.
- Provide launcher icon and store assets.
- Add a suitable privacy policy for the final distribution.
- Review dependency and asset licenses.
- Select and add a project license.
- Test on representative physical devices.
- Review Android backup behavior.
- Configure release signing outside source control.