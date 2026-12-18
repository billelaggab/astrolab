# Math Engine Specification

## 1. Purpose

This document defines the V1 mathematical contract. The implementation and tests must conform to it unless an intentional change is documented.

## 2. Processing Pipeline

```text
Displayed input
  -> Digit and separator normalization
  -> Canonical expression
  -> Tokenizer
  -> Parser
  -> Evaluator
  -> Finite-result validation
  -> Display formatter
```

Formatting is for presentation only. Do not round intermediate calculations to make displayed results appear cleaner.

## 3. Supported Values

- Decimal numeric literals.
- Constants `pi` and `e`.
- `Ans`, initialized to `0` for a new process.
- Real-number results represented by Dart `double`.

`Ans` changes only after a successful equals operation.

Scientific notation is optional in V1. If implemented, define its input and display behavior and test it.

## 4. Operators

| Operator | Meaning |
|---|---|
| `+`, `-` | Addition and subtraction |
| `*`, `/` | Multiplication and division |
| `^` | Exponentiation |
| Unary `+`, `-` | Numeric sign |
| Postfix `!` | Factorial |
| Postfix `%` | Divide the preceding operand by 100 |

The UI may display multiplication and division as `×` and `÷`, but parser input must use a consistent canonical representation.

## 5. Reference Grammar

The following grammar describes the intended behavior:

```text
expression     := additive
additive       := multiplicative (("+" | "-") multiplicative)*
multiplicative := unary (("*" | "/") unary)*
unary          := ("+" | "-") unary | power
power          := postfix ("^" unary)?
postfix        := primary (("!" | "%"))*
primary        := number
                | constant
                | "Ans"
                | function "(" expression ")"
                | "(" expression ")"
```

This grammar is intended to provide:

- Right-associative exponentiation.
- Lower precedence for unary minus than exponentiation.
- Negative exponents.
- Postfix factorial and percentage.

## 6. Required Examples

| Expression | Expected result |
|---|---:|
| `2 + 3 * 4` | `14` |
| `(2 + 3) * 4` | `20` |
| `2^3^2` | `512` |
| `-2^2` | `-4` |
| `(-2)^2` | `4` |
| `2^-2` | `0.25` |
| `2^3!` | `64` |
| `200 * 10%` | `20` |
| `200 + 10%` | `200.1` |

## 7. Implicit Multiplication

V1 does not silently accept implicit multiplication.

Expressions such as `2(3+4)` and `2pi` must either be rejected with a useful syntax error or be explicitly converted by the input layer under a documented rule. The parser must not accidentally change this behavior.

## 8. Functions

Required functions:

- `sin`, `cos`, `tan`
- `asin`, `acos`, `atan`
- `log` for base-10 logarithm
- `ln` for natural logarithm
- `sqrt`
- `cbrt`
- `exp`
- `abs`

Square, cube, and reciprocal actions may be represented as operators or function adapters, provided their behavior is tested.

Functions use explicit parentheses in the canonical expression.

## 9. Angle Modes

- In DEG mode, direct trigonometric inputs are converted from degrees to radians.
- In RAD mode, direct trigonometric inputs are treated as radians.
- Inverse trigonometric functions return results in the active angle mode.
- History entries store the angle mode used for the calculation.

Examples:

- `sin(30)` in DEG is approximately `0.5`.
- `sin(pi/2)` in RAD is approximately `1`.
- `asin(1)` in DEG is `90`.
- `asin(1)` in RAD is approximately `pi/2`.

## 10. Domain Rules

| Operation | Rule |
|---|---|
| Division | Denominator must not be zero |
| `sqrt(x)` | `x >= 0` |
| `log(x)` | `x > 0` |
| `ln(x)` | `x > 0` |
| `asin(x)`, `acos(x)` | `-1 <= x <= 1` |
| `tan(x)` | Reject values considered singular under a documented numerical tolerance |
| `n!` | `n` must be a non-negative integer |
| Any operation | Result must be finite |

With `double` arithmetic, factorial inputs greater than `170` must produce an overflow error rather than raw infinity.

Document and test the tolerance used to detect tangent singularities.

## 11. Percentage

V1 uses a simple unary rule:

```text
x% = x / 100
```

There is no contextual percentage behavior for addition or subtraction. Therefore:

- `200 * 10% = 20`
- `200 + 10% = 200.1`

## 12. Editing States

A trailing operator, opening parenthesis, or partially entered function may be an incomplete expression rather than an error.

The UI should avoid showing a disruptive preview error during normal editing. Pressing equals on an incomplete expression should produce a clear message without discarding the expression.

## 13. Number Formatting

The formatter should:

- Trim unnecessary trailing zeros.
- Avoid displaying negative zero.
- Use a documented format for very large and very small values.
- Respect configured precision if that setting is implemented.
- Keep displayed and copied output unambiguous.
- Avoid implying that a rounded display value has greater mathematical precision.

Do not use display formatting to round intermediate calculations.

## 14. Numeric Tests

Use exact comparisons only where appropriate. Use a documented absolute or relative tolerance for trigonometric and transcendental calculations.

Test the calculation result and display formatting separately.

## 15. Known Limitations

- V1 uses IEEE-754 floating-point arithmetic.
- Values such as `0.1 + 0.2` may not be exactly representable as decimal `0.3`.
- Formatting can hide distracting artifacts but does not add precision.
- V1 does not provide symbolic simplification, exact fractions, complex numbers, or arbitrary precision.