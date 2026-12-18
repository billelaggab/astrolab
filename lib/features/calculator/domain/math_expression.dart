/// Math expression parser and evaluator.
/// Pure Dart implementation conforming to MATH_ENGINE.md.
/// Does NOT import Flutter. All arithmetic uses Dart [double].

import 'dart:math' as math;

import 'package:astrolab/core/errors/exceptions.dart'
    show
        SyntaxError,
        DivisionByZero,
        FunctionDomainError,
        OverflowError,
        NonFiniteResult;

/// Tokens returned by the tokenizer.
enum TokenType {
  number,
  variable, // Ans, pi, e
  operatorAdd, // +
  operatorSubtract, // -
  operatorMultiply, // *
  operatorDivide, // /
  operatorPower, // ^
  operatorFactorial, // !
  operatorPercent, // %
  leftParen, // (
  rightParen, // )
  function, // sin, cos, etc.
}

/// Extension on TokenType to get symbol representation.
extension TokenTypeExt on TokenType {
  String get symbol {
    switch (this) {
      case TokenType.operatorAdd:
        return '+';
      case TokenType.operatorSubtract:
        return '-';
      case TokenType.operatorMultiply:
        return '*';
      case TokenType.operatorDivide:
        return '/';
      case TokenType.operatorPower:
        return '^';
      case TokenType.operatorFactorial:
        return '!';
      case TokenType.operatorPercent:
        return '%';
      case TokenType.leftParen:
        return '(';
      case TokenType.rightParen:
        return ')';
      default:
        return '';
    }
  }
}

/// A token from the tokenizer.
class Token {
  final TokenType type;
  final String? text; // For display (number string, function name, etc.)
  final double? value; // Numeric value (for numbers, constants)

  Token(this.type, [this.text, this.value]);
}

/// Tokenizer: converts expression string into a list of Tokens.
/// Throws [SyntaxError] if the expression is invalid.
class Tokenizer {
  /// Tokenizes the given [expression].
  static List<Token> tokenize(String expression) {
    final normalized = _normalize(expression);
    final tokens = <Token>[];
    int i = 0;

    while (i < normalized.length) {
      final char = normalized[i];

      // Skip whitespace
      if (char == ' ') {
        i++;
        continue;
      }

      // Numbers (including decimal)
      if (_isDigit(char)) {
        final start = i;
        bool hasDot = false;
        while (i < normalized.length &&
            (_isDigit(normalized[i]) || normalized[i] == '.')) {
          if (normalized[i] == '.') {
            if (hasDot) break; // second dot -> stop
            hasDot = true;
          }
          i++;
        }
        final numStr = normalized.substring(start, i);
        final value = double.tryParse(numStr);
        if (value == null) {
          throw SyntaxError('Invalid number: $numStr');
        }
        tokens.add(Token(TokenType.number, numStr, value));
        continue;
      }

      // Operators
      if (char == '+') {
        // Check for unary + or binary +
        // If tokens is empty or last token is operator/open paren, it's unary
        if (tokens.isEmpty ||
            _isOperatorToken(tokens.last.type) ||
            tokens.last.type == TokenType.leftParen) {
          // Unary plus - consume and continue
          i++;
          continue;
        }
        tokens.add(Token(TokenType.operatorAdd));
        i++;
        continue;
      }

      if (char == '-') {
        // Always add - as a token; parser will determine if unary or binary based on context
        tokens.add(Token(TokenType.operatorSubtract));
        i++;
        continue;
      }

      if (char == '*') {
        tokens.add(Token(TokenType.operatorMultiply));
        i++;
        continue;
      }

      if (char == '/') {
        tokens.add(Token(TokenType.operatorDivide));
        i++;
        continue;
      }

      if (char == '^') {
        tokens.add(Token(TokenType.operatorPower));
        i++;
        continue;
      }

      if (char == '(') {
        tokens.add(Token(TokenType.leftParen));
        i++;
        continue;
      }

      if (char == ')') {
        tokens.add(Token(TokenType.rightParen));
        i++;
        continue;
      }

      // Functions: sin, cos, tan, asin, acos, atan, log, ln, sqrt, cbrt, exp, abs
      if (_isAlpha(char)) {
        final word = _readWord(normalized, i);
        if (word != null && word.length > 1) {
          i += word.length;
          // Check if it's a known function or a variable/named number
          final lower = word.toLowerCase();
          if (_isFunctionName(lower)) {
            tokens.add(Token(TokenType.function, lower));
          } else {
            // Could be a variable like pi, e, Ans - handle later in parser
            tokens.add(Token(TokenType.variable, lower));
          }
          continue;
        }
      }

      // Unknown character - skip
      i++;
    }

    return tokens;
  }

  /// Check if a character is a digit ('0'-'9').
  static bool _isDigit(String c) =>
      c.length == 1 && c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;

  /// Check if a character is an alphabetic character.
  static bool _isAlpha(String c) =>
      c.length == 1 &&
      ((c.codeUnitAt(0) >= 97 && c.codeUnitAt(0) <= 122) ||
          (c.codeUnitAt(0) >= 65 && c.codeUnitAt(0) <= 90));

  /// Read a word starting at position [i] in [normalized].
  /// Returns the word and advances [i], or null if not a word.
  static String? _readWord(String normalized, int i) {
    if (i >= normalized.length) return null;
    if (!_isAlpha(normalized[i])) return null;
    var start = i;
    while (i < normalized.length &&
        (_isAlpha(normalized[i]) || normalized[i] == '_')) {
      i++;
    }
    return normalized.substring(start, i);
  }

  /// Check if [lower] is a known function name.
  static bool _isFunctionName(String lower) {
    switch (lower) {
      case 'sin':
      case 'cos':
      case 'tan':
      case 'asin':
      case 'acos':
      case 'atan':
      case 'log':
      case 'ln':
      case 'sqrt':
      case 'cbrt':
      case 'exp':
      case 'abs':
        return true;
      default:
        return false;
    }
  }

  /// Normalizes the expression: trim, handle spaces, etc.
  static String _normalize(String expr) {
    return expr.trim();
  }

  /// Check if a token type represents an operator.
  static bool _isOperatorToken(TokenType type) {
    return type == TokenType.operatorAdd ||
        type == TokenType.operatorSubtract ||
        type == TokenType.operatorMultiply ||
        type == TokenType.operatorDivide ||
        type == TokenType.operatorPower;
  }
}

/// Parser: converts tokens into an AST and evaluates it.
class Parser {
  final List<Token> tokens;
  int pos = 0;

  Parser(this.tokens);

  /// Parses and evaluates the expression.
  double evaluate() {
    final result = _additive();
    // If there are remaining tokens, it's an error
    if (pos < tokens.length) {
      throw SyntaxError('Unexpected token at end of expression');
    }
    return result;
  }

  /// additive := multiplicative (("+" | "-") multiplicative)*
  double _additive() {
    var result = _multiplicative();
    while (pos < tokens.length) {
      if (tokens[pos].type == TokenType.operatorAdd) {
        pos++; // consume +
        result += _multiplicative();
      } else if (tokens[pos].type == TokenType.operatorSubtract) {
        pos++; // consume -
        result -= _multiplicative();
      } else {
        break;
      }
    }
    return result;
  }

  /// multiplicative := unary (("*" | "/") unary)*
  double _multiplicative() {
    var result = _unary();
    while (pos < tokens.length) {
      if (tokens[pos].type == TokenType.operatorMultiply) {
        pos++; // consume *
        result *= _unary();
      } else if (tokens[pos].type == TokenType.operatorDivide) {
        pos++; // consume /
        final divisor = _unary();
        if (divisor == 0) {
          throw DivisionByZero();
        }
        result /= divisor;
      } else {
        break;
      }
    }
    return result;
  }

  /// power := postfix ("^" unary)?  -- Right associative
  double _power() {
    final base = _postfix();
    if (pos < tokens.length && tokens[pos].type == TokenType.operatorPower) {
      pos++; // consume ^
      final exponent = _unary(); // Right-associative: 2^3^2 = 2^(3^2), exponent can be unary
      return _pow(base, exponent);
    }
    return base;
  }

  /// unary := ("+" | "-") unary | power
  double _unary() {
    if (pos < tokens.length &&
        (tokens[pos].type == TokenType.operatorAdd ||
            tokens[pos].type == TokenType.operatorSubtract)) {
      final op = tokens[pos];
      pos++; // consume unary operator
      final val = _unary(); // Right-recursive for chained unary: --2, -+3
      return op.type == TokenType.operatorAdd ? val : -val;
    }
    return _power();
  }

  /// Helper for exponentiation with domain checks
  double _pow(num base, num exponent) {
    // 2^-2 = 1 / 2^2
    if (exponent < 0) {
      return 1 / math.pow(base, -exponent).toDouble();
    }
    final result = math.pow(base, exponent).toDouble();
    if (!result.isFinite) {
      throw NonFiniteResult();
    }
    return result;
  }

  /// postfix := primary (("!" | "%"))*
  double _postfix() {
    var result = _primary();

    // Handle postfix factorial and percentage
    while (pos < tokens.length) {
      if (tokens[pos].type == TokenType.operatorFactorial) {
        pos++; // consume !
        // factorial: n! must be non-negative integer
        if (result.isNaN ||
            result.isInfinite ||
            result < 0 ||
            result != result.truncateToDouble()) {
          throw OverflowError();
        }
        final n = result.truncateToDouble();
        if (n > 170) {
          throw OverflowError();
        }
        // Calculate factorial
        double fact = 1;
        for (int i = 2; i <= n; i++) {
          fact *= i;
        }
        result = fact;
      } else if (tokens[pos].type == TokenType.operatorPercent) {
        pos++; // consume %
        // x% = x / 100
        result /= 100;
      } else {
        break;
      }
    }
    return result;
  }

  /// primary := number | constant | "Ans" | function "(" expression ")" | "(" expression ")"
  double _primary() {
    if (pos >= tokens.length) {
      throw SyntaxError('Unexpected end of expression');
    }

    final token = tokens[pos];

    // Number
    if (token.type == TokenType.number) {
      pos++;
      return token.value!;
    }

    // Constant pi or e
    if (token.type == TokenType.variable) {
      final name = token.text!;
      pos++;
      if (name == 'pi') return pi;
      if (name == 'e') return e;
      if (name == 'Ans') {
        // Return last answer - will be provided via context
        return 0; // placeholder
      }
      throw SyntaxError('Unknown variable: $name');
    }

    // Function "(" expression ")"
    if (token.type == TokenType.function) {
      final funcName = token.text!;
      pos++; // consume function token

      // Expect left paren
      if (pos >= tokens.length || tokens[pos].type != TokenType.leftParen) {
        throw SyntaxError('Expected "(" after function "$funcName"');
      }
      pos++; // consume (")

      // Parse expression
      final exprResult = _additive();

      // Expect right paren
      if (pos >= tokens.length || tokens[pos].type != TokenType.rightParen) {
        throw SyntaxError('Expected ")" after function "$funcName"');
      }
      pos++; // consume )

      // Apply function
      return _applyFunction(funcName, exprResult);
    }

    // Parenthesized expression "(" expression ")"
    if (token.type == TokenType.leftParen) {
      pos++; // consume (
      final exprResult = _additive();
      if (pos >= tokens.length || tokens[pos].type != TokenType.rightParen) {
        throw SyntaxError('Expected ")"');
      }
      pos++; // consume )
      return exprResult;
    }

    throw SyntaxError('Unexpected token in primary: ${token.type}');
  }

  /// Applies a mathematical function to the argument.
  /// Angle mode is handled externally (DEG/RAD).
  double _applyFunction(String funcName, double arg) {
    switch (funcName) {
      case 'sin':
        return math.sin(arg);
      case 'cos':
        return math.cos(arg);
      case 'tan':
        return math.tan(arg);
      case 'asin':
        return math.asin(arg);
      case 'acos':
        return math.acos(arg);
      case 'atan':
        return math.atan(arg);
      case 'log':
        return math.log(arg); // natural log; use log10 for base 10
      case 'ln':
        return math.log(arg); // ln is natural log = log in Dart
      case 'sqrt':
        if (arg < 0) {
          throw FunctionDomainError('sqrt', 'sqrt(x): x >= 0');
        }
        return math.sqrt(arg);
      case 'cbrt':
        // لضمان الجذر التكعيبي للأعداد السالبة بشكل صحيح:
        return arg < 0 ? -math.pow(-arg, 1 / 3).toDouble() : math.pow(arg, 1 / 3).toDouble();
      case 'exp':
        return math.exp(arg);
      case 'abs':
        return arg.abs();
      default:
        throw SyntaxError('Unknown function: $funcName');
    }
  }

  // Constants
  static double get pi => 3.14159265358979323846;
  static double get e => 2.71828182845904523536;
}