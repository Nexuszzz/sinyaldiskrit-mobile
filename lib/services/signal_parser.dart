import 'dart:math' as math;
import '../models/signal_models.dart';

/// Parser dan evaluator untuk ekspresi sinyal diskrit
class SignalParser {
  /// Validasi ekspresi sinyal
  static ValidationResult validateExpression(String expr) {
    if (expr.trim().isEmpty) {
      return ValidationResult(valid: false, error: 'Expression cannot be empty');
    }

    // Check for valid characters
    final validPattern = RegExp(r'^[\d\w\s\+\-\*\/\^\(\)\.\,]+$');
    if (!validPattern.hasMatch(expr)) {
      return ValidationResult(valid: false, error: 'Invalid characters in expression');
    }

    // Check for balanced parentheses
    int depth = 0;
    for (var char in expr.split('')) {
      if (char == '(') depth++;
      if (char == ')') depth--;
      if (depth < 0) {
        return ValidationResult(valid: false, error: 'Unbalanced parentheses');
      }
    }
    if (depth != 0) {
      return ValidationResult(valid: false, error: 'Unbalanced parentheses');
    }

    return ValidationResult(valid: true);
  }

  /// Generate samples dari ekspresi
  static List<SignalValue> generateSamples(String expr, int nMin, int nMax) {
    final samples = <SignalValue>[];
    
    for (int n = nMin; n <= nMax; n++) {
      final value = _evaluateExpression(expr, n);
      samples.add(SignalValue(n: n, value: value));
    }
    
    return samples;
  }

  /// Evaluate expression for a given n
  static double _evaluateExpression(String expr, int n) {
    try {
      // Preprocess expression
      String processed = expr.toLowerCase().trim();
      
      // Replace signal functions
      processed = _replaceSignalFunctions(processed, n);
      
      // Replace n with value
      processed = processed.replaceAll('n', n.toString());
      
      // Evaluate the expression
      return _evaluateMath(processed);
    } catch (e) {
      return 0;
    }
  }

  static String _replaceSignalFunctions(String expr, int n) {
    String result = expr;
    
    // Unit impulse: d(n), delta(n)
    result = _replaceFunction(result, 'd', (arg) {
      final val = _evaluateArg(arg, n);
      return val == 0 ? '1' : '0';
    });
    result = _replaceFunction(result, 'delta', (arg) {
      final val = _evaluateArg(arg, n);
      return val == 0 ? '1' : '0';
    });
    
    // Unit step: u(n)
    result = _replaceFunction(result, 'u', (arg) {
      final val = _evaluateArg(arg, n);
      return val >= 0 ? '1' : '0';
    });
    
    // Ramp: r(n)
    result = _replaceFunction(result, 'r', (arg) {
      final val = _evaluateArg(arg, n);
      return val >= 0 ? val.toString() : '0';
    });
    
    return result;
  }

  static String _replaceFunction(String expr, String funcName, String Function(String) evaluator) {
    final pattern = RegExp('$funcName\\(([^)]+)\\)');
    String result = expr;
    
    while (pattern.hasMatch(result)) {
      result = result.replaceFirstMapped(pattern, (match) {
        final arg = match.group(1)!;
        return evaluator(arg);
      });
    }
    
    return result;
  }

  static double _evaluateArg(String arg, int n) {
    String expr = arg.replaceAll('n', n.toString());
    return _evaluateMath(expr);
  }

  static double _evaluateMath(String expr) {
    try {
      // Handle exponential: a^n format
      expr = expr.replaceAllMapped(RegExp(r'(\d+\.?\d*)\^(\-?\d+\.?\d*)'), (match) {
        final base = double.parse(match.group(1)!);
        final exp = double.parse(match.group(2)!);
        return math.pow(base, exp).toString();
      });
      
      // Handle negative exponents in parentheses
      expr = expr.replaceAllMapped(RegExp(r'(\d+\.?\d*)\^\((\-?\d+\.?\d*)\)'), (match) {
        final base = double.parse(match.group(1)!);
        final exp = double.parse(match.group(2)!);
        return math.pow(base, exp).toString();
      });

      // Simple expression evaluator
      return _parseExpression(expr);
    } catch (e) {
      return 0;
    }
  }

  static double _parseExpression(String expr) {
    expr = expr.replaceAll(' ', '');
    
    // Handle addition/subtraction (lowest precedence)
    int depth = 0;
    for (int i = expr.length - 1; i >= 0; i--) {
      if (expr[i] == ')') depth++;
      if (expr[i] == '(') depth--;
      if (depth == 0 && (expr[i] == '+' || (expr[i] == '-' && i > 0))) {
        final left = expr.substring(0, i);
        final right = expr.substring(i + 1);
        if (left.isNotEmpty && right.isNotEmpty) {
          if (expr[i] == '+') {
            return _parseExpression(left) + _parseExpression(right);
          } else {
            return _parseExpression(left) - _parseExpression(right);
          }
        }
      }
    }
    
    // Handle multiplication/division
    depth = 0;
    for (int i = expr.length - 1; i >= 0; i--) {
      if (expr[i] == ')') depth++;
      if (expr[i] == '(') depth--;
      if (depth == 0 && (expr[i] == '*' || expr[i] == '/')) {
        final left = expr.substring(0, i);
        final right = expr.substring(i + 1);
        if (left.isNotEmpty && right.isNotEmpty) {
          if (expr[i] == '*') {
            return _parseExpression(left) * _parseExpression(right);
          } else {
            final rightVal = _parseExpression(right);
            return rightVal != 0 ? _parseExpression(left) / rightVal : 0;
          }
        }
      }
    }
    
    // Handle parentheses
    if (expr.startsWith('(') && expr.endsWith(')')) {
      return _parseExpression(expr.substring(1, expr.length - 1));
    }
    
    // Handle negative numbers
    if (expr.startsWith('-')) {
      return -_parseExpression(expr.substring(1));
    }
    
    // Parse number
    return double.tryParse(expr) ?? 0;
  }
}

class ValidationResult {
  final bool valid;
  final String? error;

  ValidationResult({required this.valid, this.error});
}
