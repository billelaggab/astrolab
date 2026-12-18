# Architecture

## 1. Overview

Astrolab uses a feature-first project structure with MVVM-style presentation state. Riverpod provides state management and dependency injection.

The primary architectural constraint is that mathematical calculation is a pure-Dart concern. Widgets display state and forward user intent; they do not parse or evaluate expressions.

## 2. Design Principles

- Keep domain logic independent from Flutter.
- Keep dependencies pointed toward domain contracts.
- Prefer immutable state and explicit state transitions.
- Introduce abstractions where they improve testability or hide an external dependency.
- Avoid unnecessary architectural layers.
- Keep calculations synchronous unless profiling demonstrates a need for background work.
- Preserve existing, unrelated repository files.

## 3. Suggested Module Structure

```text
lib/
  app/
    app.dart
    router.dart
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

### App

Contains the application root, theme wiring, localization setup, and top-level navigation.

### Core

Contains genuinely shared infrastructure, such as application failures, theme definitions, and general-purpose utilities.

Feature-specific behavior should remain within its feature.

### Calculator

- `domain`: parser, evaluator, angle mode, results, and math errors.
- `application`: calculator state, controller or notifier, and providers.
- `presentation`: calculator screen, display, keypad, and scientific panel.

### History

- `domain`: history model and repository contract.
- `data`: SQLite data source and repository implementation.
- `application`: history state and actions.
- `presentation`: history screen and history widgets.

### Settings

Contains settings model, persistence adapter, application state, and settings UI.

## 4. Runtime Flow

### Editing and Preview

```text
Input action
  -> Calculator controller
  -> Updated expression state
  -> Input normalization
  -> Parse and evaluate when complete
  -> Format preview
  -> Immutable state update
  -> Relevant widgets rebuild
```

An incomplete expression is a normal editing state, not necessarily an error.

### Equals

```text
Equals action
  -> Parse and evaluate
  -> Validate finite result
  -> Update displayed result and Ans
  -> Save history asynchronously
  -> Show localized error if evaluation fails
```

A live preview must not create a history entry.

## 5. State

Calculator state may include:

- Canonical expression.
- Display expression.
- Cursor or selection position.
- Preview or final result.
- Angle mode.
- Scientific panel visibility.
- Last successful answer.
- Localized-error key or typed error.

Avoid storing redundant mutable values that can drift apart. Derive values where practical.

## 6. Error Handling

The math engine should return typed failures or a typed result for cases such as:

- Syntax error.
- Incomplete expression.
- Division by zero.
- Function-domain error.
- Invalid factorial.
- Overflow or non-finite result.

Presentation code maps failures to localized messages. Do not show raw exception messages.

## 7. Persistence

SQLite and SharedPreferences are infrastructure details accessed through repositories or small adapters.

UI code must not issue SQL statements or access preference keys directly.

History writes should not block displaying a successful result. Database schema changes require versioned migrations.

## 8. Dependency Direction

```text
Presentation -> Application -> Domain
Data --------> Domain contracts
App composition -> Concrete implementations
```

The calculator domain must not depend on Flutter, Riverpod, SQLite, history UI, or settings UI.

## 9. Parser Decision

A package such as `math_expressions` may be used only after it passes the tests required by `docs/MATH_ENGINE.md`.

If the package cannot provide the required precedence, error handling, percentage behavior, or function support predictably, use a focused pure-Dart tokenizer and parser. Record the selected approach and its limitations here after implementation.

## 10. Performance

Simple expressions do not justify isolate overhead. Test reasonable expression-length limits and profile before adding caching, isolates, or complex memoization.

## 11. Known Limits

- V1 uses Dart `double` arithmetic.
- V1 is not a symbolic algebra system.
- Display formatting does not increase underlying numeric precision.
- Android is the release priority, while shared Flutter code should remain portable where practical.