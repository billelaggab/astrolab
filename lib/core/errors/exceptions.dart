/// Library level exceptions for the astrolab calculator.
library;

/// Exceptions thrown by the math engine and calculator features.

/// Base exception for math engine errors.
/// Implements [Exception] from dart:core, which provides the [message] field.
abstract class MathEngineException implements Exception {
  /// Creates a [MathEngineException] with an optional [message].
  ///
  /// The [message] parameter initializes the [Exception.message] field.
  final String? message;

  MathEngineException([this.message]);

  @override
  String toString() {
    if (message != null && message!.isNotEmpty) return message!;
    return 'MathEngineException';
  }
}

/// Syntax error in the expression.
class SyntaxError extends MathEngineException {
  /// Creates a [SyntaxError] with [message].
  ///
  /// Defaults to 'Syntax error in expression' if [message] is not provided.
  SyntaxError([super.message = 'Syntax error in expression']);

  /// Creates a [SyntaxError] with a position-specific message.
  SyntaxError.fromPosition(String expr, int position)
    : super('Syntax error at position $position: $expr');
}

/// Incomplete expression (trailing operator, unmatched paren, etc.).
class IncompleteExpression extends MathEngineException {
  /// Creates an [IncompleteExpression] with [message].
  ///
  /// Defaults to 'Incomplete expression' if [message] is not provided.
  IncompleteExpression([super.message = 'Incomplete expression']);
}

/// Division by zero.
class DivisionByZero extends MathEngineException {
  /// Creates a [DivisionByZero] with a default message.
  DivisionByZero();
}

/// Function domain error (e.g., sqrt of negative, log of non-positive).
class FunctionDomainError extends MathEngineException {
  /// The function name that caused the domain error.
  final String function;

  /// Creates a [FunctionDomainError] with [message] and [function].
  ///
  /// Defaults [function] to '' if not provided.
  FunctionDomainError(super.message, [this.function = '']);
}

/// Overflow error (e.g., factorial of large number).
class OverflowError extends MathEngineException {
  /// Creates an [OverflowError] with a default message.
  OverflowError();
}

/// Non-finite result (Infinity, NaN).
class NonFiniteResult extends MathEngineException {
  /// Creates a [NonFiniteResult] with a default message.
  NonFiniteResult();
}

/// Settings exceptions
class SettingNotFoundException implements Exception {
  /// The setting key that was not found.
  final String key;

  /// Creates a [SettingNotFoundException] for the given [key].
  SettingNotFoundException(this.key);

  @override
  String toString() => 'SettingNotFoundException: key="$key"';
}

/// History exceptions
class HistoryEmptyException implements Exception {
  @override
  String toString() => 'HistoryEmptyException: no entries';
}
