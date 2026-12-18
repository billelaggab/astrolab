import 'package:astrolab/features/calculator/domain/math_expression.dart';

void main() {
  final tests = {
    '2^3^2': 512.0, // Right-associative: 2^(3^2) = 2^9 = 512
    '-2^2': -4.0,   // Unary minus lower precedence than exponentiation
    '(-2)^2': 4.0,  // Parenthesized negation
    '2^-2': 0.25,   // Negative exponent
    'sin(pi/2)': 1.0,
    'sqrt(16)': 4.0,
    'cbrt(-8)': -2.0,
    'abs(-5)': 5.0,
    '5+2*3': 11.0,
  };

  print('--- Math Engine Test ---');
  tests.forEach((expr, expected) {
    try {
      final tokens = Tokenizer.tokenize(expr);
      final parser = Parser(tokens);
      final result = parser.evaluate();
      final passed = (result - expected).abs() < 1e-10;
      print('$expr = $result (Expected: $expected) -> ${passed ? "PASSED" : "FAILED"}');
    } catch (e) {
      print('$expr = ERROR: $e');
    }
  });
}
