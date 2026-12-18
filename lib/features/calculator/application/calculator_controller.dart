/// Calculator state controller using Riverpod.
/// Manages expression, cursor position, preview, result, angle mode, and history.
/// Does NOT depend on Flutter widgets; pure state management.

import 'package:riverpod/riverpod.dart';

import 'package:astrolab/features/calculator/domain/math_expression.dart'
    show Tokenizer, Parser;

import 'package:astrolab/core/errors/exceptions.dart'
    show
        MathEngineException,
        SyntaxError;

/// Calculator state - immutable, copied on changes.
class CalculatorState {
  /// Current expression being entered (canonical form).
  final String expression;

  /// Display expression (what user sees, may include formatting).
  final String displayExpression;

  /// Cursor position (index into expression string).
  final int cursorPosition;

  /// Preview result (live preview while typing, valid when expression is complete).
  final String? preview;

  /// Final result after equals (empty until equals pressed).
  final String? result;

  /// Last successful answer (Ans).
  final double lastAnswer;

  /// Angle mode.
  final AngleMode angleMode;

  /// Scientific panel visibility.
  final bool scientificPanelVisible;

  CalculatorState({
    this.expression = '',
    this.displayExpression = '',
    this.cursorPosition = 0,
    this.preview,
    this.result,
    required this.lastAnswer,
    this.angleMode = AngleMode.deg,
    this.scientificPanelVisible = false,
  });

  /// Copy with null safety.
  CalculatorState copyWith({
    String? expression,
    String? displayExpression,
    int? cursorPosition,
    String? preview,
    String? result,
    double? lastAnswer,
    AngleMode? angleMode,
    bool? scientificPanelVisible,
  }) {
    return CalculatorState(
      expression: expression ?? this.expression,
      displayExpression: displayExpression ?? this.displayExpression,
      cursorPosition: cursorPosition ?? this.cursorPosition,
      preview: preview ?? this.preview,
      result: result ?? this.result,
      lastAnswer: lastAnswer ?? this.lastAnswer,
      angleMode: angleMode ?? this.angleMode,
      scientificPanelVisible:
          scientificPanelVisible ?? this.scientificPanelVisible,
    );
  }

  @override
  String toString() =>
      'CalculatorState(expression: "$expression", result: "$result", mode: $angleMode)';
}

/// Angle mode for trigonometric functions.
enum AngleMode { deg, rad }

/// Actions that can be dispatched to the calculator.
enum CalculatorAction {
  // Input actions
  insertDigit,
  insertDecimal,
  insertOperator,
  insertFunction,
  insertParen,

  // Editing actions
  backspace,
  clearAll,

  // Evaluation
  equals,

  // Mode changes
  toggleAngleMode,
  toggleScientificPanel,

  // History
  saveToHistory,
  clearHistory,
}

/// Result of an action, contains new state and any error/error message.
class CalculatorResult {
  final CalculatorState state;
  final MathEngineException? error;
  final String? errorMessage;

  CalculatorResult(this.state, [this.error, this.errorMessage]);

  /// Factory for success result.
  factory CalculatorResult.success(CalculatorState state) =>
      CalculatorResult(state, null, null);

  /// Factory for failure result.
  factory CalculatorResult.failure(MathEngineException error) =>
      CalculatorResult(CalculatorState(lastAnswer: 0), error);

}

/// Controller for calculator state.
/// Exposes methods to dispatch actions and get current state.
class CalculatorController extends StateNotifier<CalculatorState> {
  CalculatorController() : super(CalculatorState(lastAnswer: 0));

  /// Get current state.
  @override
  CalculatorState get state => _state;

  CalculatorState get _state => state;

  /// Dispatch an action and return [CalculatorResult].
  CalculatorResult dispatch(CalculatorAction action, {String? payload}) {
    switch (action) {
      case CalculatorAction.insertDigit:
        return _insertDigit(payload ?? '');

      case CalculatorAction.insertOperator:
        return _insertOperator(payload ?? '');

      case CalculatorAction.insertFunction:
        return _insertFunction(payload ?? '');

      case CalculatorAction.insertParen:
        return _insertParen(payload ?? '');

      case CalculatorAction.insertDecimal:
        return _insertDecimal();

      case CalculatorAction.backspace:
        return _backspace();

      case CalculatorAction.clearAll:
        return _clearAll();

      case CalculatorAction.equals:
        return _equals();

      case CalculatorAction.toggleAngleMode:
        return _toggleAngleMode();

      case CalculatorAction.toggleScientificPanel:
        return _toggleScientificPanel();

      case CalculatorAction.saveToHistory:
        return _saveToHistory();

      case CalculatorAction.clearHistory:
        return _clearHistory();
    }
  }

  /// Insert a digit at cursor position.
  CalculatorResult _insertDigit(String digit) {
    if (digit.isEmpty ||
        int.tryParse(digit) == null ||
        int.parse(digit) < 0 ||
        int.parse(digit) > 9) {
      return CalculatorResult.failure(SyntaxError('Invalid digit'));
    }

    final expr = state.expression;
    final cp = state.cursorPosition;

    // Build new expression by inserting digit
    final newExpr = '${expr.substring(0, cp)}$digit${expr.substring(cp)}';
    final newCp = cp + 1;

    // Try to evaluate to get preview
    final preview = _tryEvaluate(newExpr);

    return CalculatorResult.success(
      state.copyWith(
        expression: newExpr,
        displayExpression: preview ?? '',
        cursorPosition: newCp,
        preview: preview?.isNotEmpty ?? false ? preview : null,
      ),
    );
  }

  /// Insert an operator (+, -, *, ^) at cursor position.
  CalculatorResult _insertOperator(String operator) {
    // Don't allow two operators in a row without an operand
    final expr = state.expression;
    final cp = state.cursorPosition;

    if (cp == 0 && (operator == '+' || operator == '-')) {
      // Leading operator - just insert
      final newExpr = operator + expr;
      final preview = _tryEvaluate(newExpr);
      return CalculatorResult.success(
        state.copyWith(
          expression: newExpr,
          cursorPosition: 1,
          displayExpression: preview ?? '',
          preview: preview?.isNotEmpty ?? false ? preview : null,
        ),
      );
    }

    // Check last character
    if (cp > 0) {
      final lastChar = expr[cp - 1];
      // If last char is an operator or open paren, don't insert another operator
      if (_isOperator(lastChar) || lastChar == '(') {
        // Special case: allow unary minus situation
        return _insertDigit(operator);
      }
    }

    // Insert operator
    final newExpr = '${expr.substring(0, cp)}$operator${expr.substring(cp)}';
    final newCp = cp + operator.length;

    final preview = _tryEvaluate(newExpr);

    return CalculatorResult.success(
      state.copyWith(
        expression: newExpr,
        displayExpression: preview ?? '',
        cursorPosition: newCp,
        preview: preview?.isNotEmpty ?? false ? preview : null,
      ),
    );
  }

  bool _isOperator(String char) =>
      char == '+' || char == '-' || char == '*' || char == '/' || char == '^';

  /// Insert a decimal point at cursor position.
  CalculatorResult _insertDecimal() {
    final expr = state.expression;
    final cp = state.cursorPosition;

    // Check if there's already a decimal in the current number segment
    final before = expr.substring(0, cp);

    // Check if the segment before cursor already has a decimal
    final lastSegment = before.isNotEmpty
        ? before.split(RegExp(r'[+*/^/-]')).last
        : '';
    if (lastSegment.contains('.')) {
      // Already has a decimal in this number - don't add another
      return CalculatorResult.success(state.copyWith(cursorPosition: cp));
    }

    final newExpr = '${expr.substring(0, cp)}.${expr.substring(cp)}';
    final preview = _tryEvaluate(newExpr);

    return CalculatorResult.success(
      state.copyWith(
        expression: newExpr,
        displayExpression: preview ?? '',
        preview: preview?.isNotEmpty ?? false ? preview : null,
      ),
    );
  }

  /// Insert a function (sin, cos, tan, etc.) at cursor position.
  CalculatorResult _insertFunction(String funcName) {
    final validFunctions = [
      'sin',
      'cos',
      'tan',
      'asin',
      'acos',
      'atan',
      'log',
      'ln',
      'sqrt',
      'cbrt',
      'exp',
      'abs',
    ];
    if (!validFunctions.contains(funcName)) {
      return CalculatorResult.failure(
        SyntaxError('Unknown function: $funcName'),
      );
    }

    final expr = state.expression;
    final cp = state.cursorPosition;

    // Insert function name followed by (
    final newExpr = '${expr.substring(0, cp)}$funcName(${expr.substring(cp)}';
    final newCp = cp + funcName.length + 1; // +1 for (

    final preview = _tryEvaluate(newExpr);

    return CalculatorResult.success(
      state.copyWith(
        expression: newExpr,
        displayExpression: preview ?? '',
        cursorPosition: newCp,
        preview: preview?.isNotEmpty ?? false ? preview : null,
      ),
    );
  }

  /// Insert parentheses at cursor position.
  CalculatorResult _insertParen(String paren) {
    if (paren != '(' && paren != ')') {
      return CalculatorResult.failure(SyntaxError('Invalid parenthesis'));
    }

    final expr = state.expression;
    final cp = state.cursorPosition;

    if (paren == '(') {
      // Insert open paren
      final newExpr = '${expr.substring(0, cp)}(${expr.substring(cp)}';
      final newCp = cp + 1;
      final preview = _tryEvaluate(newExpr);
      return CalculatorResult.success(
        state.copyWith(
          expression: newExpr,
          displayExpression: preview ?? '',
          cursorPosition: newCp,
          preview: preview?.isNotEmpty ?? false ? preview : null,
        ),
      );
    } else {
      // Insert close paren - check if there's matching open paren
      final openCount = expr.substring(0, cp).split('(').length - 1;
      final closeCount = expr.substring(0, cp).split(')').length - 1;
      if (openCount > closeCount) {
        final newExpr = '${expr.substring(0, cp)})${expr.substring(cp)}';
        final newCp = cp + 1;
        final preview = _tryEvaluate(newExpr);
        return CalculatorResult.success(
          state.copyWith(
            expression: newExpr,
            displayExpression: preview ?? '',
            cursorPosition: newCp,
            preview: preview?.isNotEmpty ?? false ? preview : null,
          ),
        );
      }
      // No matching open paren - just move cursor (or could show error)
      return CalculatorResult.success(state.copyWith(cursorPosition: cp));
    }
  }

  /// Backspace: remove character before cursor.
  CalculatorResult _backspace() {
    final expr = state.expression;
    final cp = state.cursorPosition;

    if (cp <= 0) {
      // Already at start - clear all
      return _clearAll();
    }

    final newExpr = expr.substring(0, cp - 1) + expr.substring(cp);
    final newCp = cp - 1;

    final preview = _tryEvaluate(newExpr);

    return CalculatorResult.success(
      state.copyWith(
        expression: newExpr,
        displayExpression: preview ?? '',
        cursorPosition: newCp,
        preview: preview?.isNotEmpty ?? false ? preview : null,
      ),
    );
  }

  /// Clear all: reset expression and state.
  CalculatorResult _clearAll() {
    return CalculatorResult.success(
      state.copyWith(
        expression: '',
        displayExpression: '',
        cursorPosition: 0,
        preview: null,
        result: '',
      ),
    );
  }

  /// Equals: evaluate the expression, save to history, return result.
  CalculatorResult _equals() {
    final expr = state.expression;
    if (expr.isEmpty) {
      return CalculatorResult.success(
        state.copyWith(result: '0', displayExpression: '0', preview: '0'),
      );
    }

    // Trim trailing operators/parens for evaluation
    final trimmed = _trimForEvaluation(expr);

    try {
      final resultValue = _evaluateExpression(trimmed);
      final resultString = _formatResult(resultValue);

      // Update last answer
      final newLastAnswer = resultValue;

      // Save to history (will be handled by application state)
      // Here we just return the result; history persistence is separate

      return CalculatorResult.success(
        state.copyWith(
          result: resultString,
          displayExpression: resultString,
          lastAnswer: newLastAnswer,
          expression: '', // Clear expression after equals
          cursorPosition: 0,
          preview: resultString,
        ),
      );
    } on MathEngineException catch (e) {
      // Evaluation error - don't discard the expression
      return CalculatorResult.failure(e);
    } catch (e) {
      return CalculatorResult.failure(SyntaxError('Evaluation error'));
    }
  }

  /// Trim trailing operator or unary for evaluation
  String _trimForEvaluation(String expr) {
    var e = expr;
    // Remove trailing operators
    while (e.isNotEmpty && _isOperator(e[e.length - 1])) {
      e = e.substring(0, e.length - 1);
    }
    // Remove trailing open paren
    while (e.isNotEmpty && e[e.length - 1] == '(') {
      e = e.substring(0, e.length - 1);
    }
    return e;
  }

  /// Evaluate a canonical expression string.
  double _evaluateExpression(String expr) {
    final tokens = Tokenizer.tokenize(expr);
    final parser = Parser(tokens);
    return parser.evaluate();
  }

  /// Try to evaluate and return the display string (preview or error message).
  String? _tryEvaluate(String expr) {
    try {
      final value = _evaluateExpression(expr);
      return _formatResult(value);
    } catch (_) {
      // Return empty string or partial result
      return null;
    }
  }

  /// Format a double result for display.
  String _formatResult(double value) {
    // Avoid negative zero
    if (value == 0.0 && 1 / value < 0) return '0';

    // Use Dart's default double-to-string conversion, then clean up
    var s = value.toString();

    // Remove trailing zeros after decimal point, but keep at least one digit
    if (s.contains('.')) {
      // Trim trailing zeros but keep at least one after the dot
      s = s.replaceAll(RegExp(r'0+$'), '');
      if (s.endsWith('.')) {
        s = s.substring(0, s.length - 1);
      }
    }

    // Handle very large/small with scientific notation if needed
    // For V1, keep simple formatting

    return s;
  }

  /// Toggle angle mode (DEG <-> RAD).
  CalculatorResult _toggleAngleMode() {
    final newMode = state.angleMode == AngleMode.deg
        ? AngleMode.rad
        : AngleMode.deg;
    return CalculatorResult.success(state.copyWith(angleMode: newMode));
  }

  /// Toggle scientific panel visibility.
  CalculatorResult _toggleScientificPanel() {
    return CalculatorResult.success(
      state.copyWith(scientificPanelVisible: !state.scientificPanelVisible),
    );
  }

  /// Save current calculation to history.
  CalculatorResult _saveToHistory() {
    // This will be coordinated with the history application state
    // For now, just return success
    return CalculatorResult.success(state.copyWith());
  }

  /// Clear history.
  CalculatorResult _clearHistory() {
    return CalculatorResult.success(state.copyWith());
  }
}

/// Provider for the calculator controller.
final calculatorControllerProvider =
    StateNotifierProvider<CalculatorController, CalculatorState>((ref) {
      return CalculatorController();
    });
