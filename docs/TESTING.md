# Testing Strategy

## 1. Objectives

Prioritize mathematical correctness and state transitions, not only widget rendering or coverage percentages.

A passing UI test does not prove that a calculation is mathematically correct.

## 2. Unit Tests

Cover:

- Input normalization.
- Tokenization and parsing.
- Malformed and incomplete expressions.
- Operator precedence and associativity.
- Unary operators and parentheses.
- DEG and RAD behavior.
- Function domains.
- Division by zero.
- Factorial boundaries and overflow.
- Non-finite results.
- Result formatting.
- Calculator state transitions.
- History and settings mapping.

Use table-driven tests to target at least 200 meaningful, distinct calculation cases. Do not add duplicate filler merely to reach a number.

## 3. Widget Tests

Cover:

- Digit and operator input.
- Cursor editing and backspace.
- Preview and final-result display.
- Errors without loss of input.
- Scientific panel visibility.
- Theme changes.
- Empty and populated history.
- Settings controls.
- English and Arabic layouts.
- Semantics for custom buttons.
- Overflow at representative screen sizes.

## 4. Integration Tests

Where devices and tooling are available, test:

1. Entering and evaluating a scientific expression.
2. Saving, restoring, deleting, and clearing history.
3. Settings persisting across application restarts.
4. Switching language and angle mode.
5. Changing orientation during an active calculation.

## 5. Required Edge Cases

Include:

- Empty and whitespace input.
- Trailing operators.
- Unmatched parentheses.
- Repeated decimal separators.
- Unary signs around powers.
- Nested parentheses.
- Zero and negative values.
- Very large and very small values.
- Negative-zero formatting.
- Factorial of zero.
- Negative or non-integer factorial.
- Logarithm of zero and negative values.
- Square root of a negative value.
- Inverse trigonometric domain boundaries.
- Tangent near singular points.
- `Ans` before and after successful calculations.
- Arabic-Indic digit normalization.
- Explicit rejection of unsupported implicit multiplication.

## 6. Numeric Assertions

- Use exact comparisons only where appropriate.
- Use documented absolute or relative tolerances for transcendental calculations.
- Do not hide significant calculation errors with excessively large tolerances.
- Test raw engine results and display formatting separately.

## 7. Commands

Run from the repository root:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
flutter build apk --debug
```

Run integration tests with an appropriate emulator or physical device when available.

## 8. Manual Device Checks

Attempt to verify:

- A narrow phone around 320 logical pixels wide.
- A typical Android phone.
- Portrait and landscape layouts.
- Light and dark themes.
- English LTR and Arabic RTL.
- Increased font scaling.
- Screen-reader labels for primary controls.
- Offline core functionality.

## 9. Reporting

Report verification as:

- Passed.
- Failed.
- Skipped.
- Not run, with reason.

Do not report a test suite or build as successful unless it was actually executed.