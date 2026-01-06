import '../models/signal_models.dart';

/// Service untuk operasi-operasi sinyal diskrit
class SignalOperations {
  /// Apply operation to signal
  static List<SignalValue> applyOperation(
    List<SignalValue> samples,
    Operation operation,
    int nMin,
    int nMax,
  ) {
    switch (operation.type) {
      case OperationType.shift:
        return _applyShift(samples, operation.k ?? 0, nMin, nMax);
      case OperationType.fold:
        return _applyFold(samples, nMin, nMax);
      case OperationType.scale:
        return _applyScale(samples, operation.mu ?? 1, nMin, nMax);
      case OperationType.compose:
        return _applyCompose(samples, operation.expression ?? 'n', nMin, nMax);
      default:
        return samples.where((s) => s.n >= nMin && s.n <= nMax).toList();
    }
  }

  /// Time shifting: y(n) = x(n - k)
  static List<SignalValue> _applyShift(
    List<SignalValue> samples,
    int k,
    int nMin,
    int nMax,
  ) {
    final result = <SignalValue>[];
    
    for (int n = nMin; n <= nMax; n++) {
      final sourceN = n - k;
      final sourceSample = samples.firstWhere(
        (s) => s.n == sourceN,
        orElse: () => SignalValue(n: sourceN, value: 0),
      );
      result.add(SignalValue(n: n, value: sourceSample.value));
    }
    
    return result;
  }

  /// Time folding (reversal): y(n) = x(-n)
  static List<SignalValue> _applyFold(
    List<SignalValue> samples,
    int nMin,
    int nMax,
  ) {
    final result = <SignalValue>[];
    
    for (int n = nMin; n <= nMax; n++) {
      final sourceN = -n;
      final sourceSample = samples.firstWhere(
        (s) => s.n == sourceN,
        orElse: () => SignalValue(n: sourceN, value: 0),
      );
      result.add(SignalValue(n: n, value: sourceSample.value));
    }
    
    return result;
  }

  /// Time scaling: y(n) = x(μn)
  static List<SignalValue> _applyScale(
    List<SignalValue> samples,
    int mu,
    int nMin,
    int nMax,
  ) {
    final result = <SignalValue>[];
    
    if (mu == 0) return result;
    
    for (int n = nMin; n <= nMax; n++) {
      final sourceN = n * mu;
      final sourceSample = samples.firstWhere(
        (s) => s.n == sourceN,
        orElse: () => SignalValue(n: sourceN, value: 0),
      );
      result.add(SignalValue(n: n, value: sourceSample.value));
    }
    
    return result;
  }

  /// Composition: y(n) = x(f(n)) where f(n) is a linear function
  static List<SignalValue> _applyCompose(
    List<SignalValue> samples,
    String expression,
    int nMin,
    int nMax,
  ) {
    final result = <SignalValue>[];
    
    // Parse expression like "-n-2", "-2*n+4", "2*n-1"
    final parsed = _parseComposeExpression(expression);
    if (parsed == null) return samples;
    
    final a = parsed['a']!;
    final b = parsed['b']!;
    
    for (int n = nMin; n <= nMax; n++) {
      final sourceN = (a * n + b).round();
      final sourceSample = samples.firstWhere(
        (s) => s.n == sourceN,
        orElse: () => SignalValue(n: sourceN, value: 0),
      );
      result.add(SignalValue(n: n, value: sourceSample.value));
    }
    
    return result;
  }

  static Map<String, double>? _parseComposeExpression(String expr) {
    try {
      expr = expr.replaceAll(' ', '').toLowerCase();
      
      double a = 0;
      double b = 0;
      
      // Handle different formats
      // Format: -n-2, -2*n+4, 2n-1, n+3, -n, n
      
      // Check for coefficient of n
      final nPattern = RegExp(r'([+-]?\d*\.?\d*)\*?n');
      final nMatch = nPattern.firstMatch(expr);
      
      if (nMatch != null) {
        final coef = nMatch.group(1);
        if (coef == null || coef.isEmpty || coef == '+') {
          a = 1;
        } else if (coef == '-') {
          a = -1;
        } else {
          a = double.parse(coef);
        }
      }
      
      // Find constant term (everything after n that's not part of n coefficient)
      String remaining = expr.replaceAll(nPattern, '');
      if (remaining.isNotEmpty) {
        // Clean up and parse
        remaining = remaining.replaceAll('*', '');
        b = double.tryParse(remaining) ?? 0;
      }
      
      // Handle formats like "-n-2"
      if (expr.contains('n')) {
        final afterN = expr.split('n').last;
        if (afterN.isNotEmpty) {
          b = double.tryParse(afterN) ?? 0;
        }
      }
      
      return {'a': a, 'b': b};
    } catch (e) {
      return null;
    }
  }

  /// Even/Odd decomposition
  static DecompositionResult applyDecomposition(
    List<SignalValue> samples,
    int nMin,
    int nMax,
  ) {
    final evenSamples = <SignalValue>[];
    final oddSamples = <SignalValue>[];
    
    for (int n = nMin; n <= nMax; n++) {
      final xn = samples.firstWhere(
        (s) => s.n == n,
        orElse: () => SignalValue(n: n, value: 0),
      ).value;
      
      final xNegN = samples.firstWhere(
        (s) => s.n == -n,
        orElse: () => SignalValue(n: -n, value: 0),
      ).value;
      
      // Even: xe(n) = [x(n) + x(-n)] / 2
      final evenValue = (xn + xNegN) / 2;
      evenSamples.add(SignalValue(n: n, value: evenValue));
      
      // Odd: xo(n) = [x(n) - x(-n)] / 2
      final oddValue = (xn - xNegN) / 2;
      oddSamples.add(SignalValue(n: n, value: oddValue));
    }
    
    return DecompositionResult(even: evenSamples, odd: oddSamples);
  }

  /// Arithmetic operations between two signals
  static ArithmeticResult applyArithmeticOperation(
    List<SignalValue> signal1,
    List<SignalValue> signal2,
    ArithmeticOperationType opType,
    int nMin,
    int nMax,
  ) {
    switch (opType) {
      case ArithmeticOperationType.add:
        return _add(signal1, signal2, nMin, nMax);
      case ArithmeticOperationType.subtract:
        return _subtract(signal1, signal2, nMin, nMax);
      case ArithmeticOperationType.multiply:
        return _multiply(signal1, signal2, nMin, nMax);
      case ArithmeticOperationType.convolve:
        return _convolve(signal1, signal2, nMin, nMax);
    }
  }

  static ArithmeticResult _add(
    List<SignalValue> s1,
    List<SignalValue> s2,
    int nMin,
    int nMax,
  ) {
    final result = <SignalValue>[];
    final calculations = <ArithmeticCalculation>[];
    
    for (int n = nMin; n <= nMax; n++) {
      final v1 = s1.firstWhere((s) => s.n == n, orElse: () => SignalValue(n: n, value: 0)).value;
      final v2 = s2.firstWhere((s) => s.n == n, orElse: () => SignalValue(n: n, value: 0)).value;
      final sum = v1 + v2;
      
      result.add(SignalValue(n: n, value: sum));
      calculations.add(ArithmeticCalculation(
        n: n,
        x1: v1,
        x2: v2,
        result: sum,
        formula: 'y($n) = x₁($n) + x₂($n) = $v1 + $v2 = $sum',
      ));
    }
    
    return ArithmeticResult(output: result, calculations: calculations);
  }

  static ArithmeticResult _subtract(
    List<SignalValue> s1,
    List<SignalValue> s2,
    int nMin,
    int nMax,
  ) {
    final result = <SignalValue>[];
    final calculations = <ArithmeticCalculation>[];
    
    for (int n = nMin; n <= nMax; n++) {
      final v1 = s1.firstWhere((s) => s.n == n, orElse: () => SignalValue(n: n, value: 0)).value;
      final v2 = s2.firstWhere((s) => s.n == n, orElse: () => SignalValue(n: n, value: 0)).value;
      final diff = v1 - v2;
      
      result.add(SignalValue(n: n, value: diff));
      calculations.add(ArithmeticCalculation(
        n: n,
        x1: v1,
        x2: v2,
        result: diff,
        formula: 'y($n) = x₁($n) - x₂($n) = $v1 - $v2 = $diff',
      ));
    }
    
    return ArithmeticResult(output: result, calculations: calculations);
  }

  static ArithmeticResult _multiply(
    List<SignalValue> s1,
    List<SignalValue> s2,
    int nMin,
    int nMax,
  ) {
    final result = <SignalValue>[];
    final calculations = <ArithmeticCalculation>[];
    
    for (int n = nMin; n <= nMax; n++) {
      final v1 = s1.firstWhere((s) => s.n == n, orElse: () => SignalValue(n: n, value: 0)).value;
      final v2 = s2.firstWhere((s) => s.n == n, orElse: () => SignalValue(n: n, value: 0)).value;
      final prod = v1 * v2;
      
      result.add(SignalValue(n: n, value: prod));
      calculations.add(ArithmeticCalculation(
        n: n,
        x1: v1,
        x2: v2,
        result: prod,
        formula: 'y($n) = x₁($n) × x₂($n) = $v1 × $v2 = $prod',
      ));
    }
    
    return ArithmeticResult(output: result, calculations: calculations);
  }

  static ArithmeticResult _convolve(
    List<SignalValue> s1,
    List<SignalValue> s2,
    int nMin,
    int nMax,
  ) {
    final result = <SignalValue>[];
    final calculations = <ArithmeticCalculation>[];
    
    // Find non-zero ranges
    final s1NonZero = s1.where((s) => s.value != 0).toList();
    final s2NonZero = s2.where((s) => s.value != 0).toList();
    
    if (s1NonZero.isEmpty || s2NonZero.isEmpty) {
      for (int n = nMin; n <= nMax; n++) {
        result.add(SignalValue(n: n, value: 0));
      }
      return ArithmeticResult(output: result, calculations: calculations);
    }
    
    final k1Min = s1NonZero.map((s) => s.n).reduce((a, b) => a < b ? a : b);
    final k1Max = s1NonZero.map((s) => s.n).reduce((a, b) => a > b ? a : b);
    
    for (int n = nMin; n <= nMax; n++) {
      double sum = 0;
      final terms = <String>[];
      
      for (int k = k1Min; k <= k1Max; k++) {
        final x1k = s1.firstWhere((s) => s.n == k, orElse: () => SignalValue(n: k, value: 0)).value;
        final x2nk = s2.firstWhere((s) => s.n == n - k, orElse: () => SignalValue(n: n - k, value: 0)).value;
        
        if (x1k != 0 && x2nk != 0) {
          sum += x1k * x2nk;
          terms.add('x₁($k)×x₂(${n - k})');
        }
      }
      
      result.add(SignalValue(n: n, value: sum));
      calculations.add(ArithmeticCalculation(
        n: n,
        x1: 0,
        x2: 0,
        result: sum,
        formula: 'y($n) = Σ ${terms.isEmpty ? "0" : terms.join(" + ")} = $sum',
      ));
    }
    
    return ArithmeticResult(output: result, calculations: calculations);
  }

  /// Generate explanation for operation
  static ExplanationStep generateExplanation(
    Operation operation,
    List<SignalValue> input,
    List<SignalValue> output,
  ) {
    switch (operation.type) {
      case OperationType.shift:
        return _shiftExplanation(operation.k ?? 0, input, output);
      case OperationType.fold:
        return _foldExplanation(input, output);
      case OperationType.scale:
        return _scaleExplanation(operation.mu ?? 1, input, output);
      case OperationType.compose:
        return _composeExplanation(operation.expression ?? 'n', input, output);
      case OperationType.decompose:
        return _decomposeExplanation();
      default:
        return ExplanationStep(
          title: 'No Operation',
          description: 'Signal displayed without any transformation.',
          formula: 'y(n) = x(n)',
        );
    }
  }

  static ExplanationStep _shiftExplanation(int k, List<SignalValue> input, List<SignalValue> output) {
    final direction = k > 0 ? 'right (delay)' : k < 0 ? 'left (advance)' : 'no change';
    
    final examples = <CalculationExample>[];
    for (var sample in output.where((s) => s.value != 0).take(3)) {
      examples.add(CalculationExample(
        n: sample.n,
        calculation: 'y(${sample.n}) = x(${sample.n} - ${k > 0 ? k : "($k)"}) = x(${sample.n - k}) = ${sample.value}',
        result: sample.value,
      ));
    }
    
    return ExplanationStep(
      title: 'Time Shifting',
      description: 'Signal shifted $direction by |$k| units.\n'
          'k > 0: Shift right (delay)\n'
          'k < 0: Shift left (advance)',
      formula: 'y(n) = x(n - k) where k = $k',
      examples: examples,
    );
  }

  static ExplanationStep _foldExplanation(List<SignalValue> input, List<SignalValue> output) {
    final examples = <CalculationExample>[];
    for (var sample in output.where((s) => s.value != 0).take(3)) {
      examples.add(CalculationExample(
        n: sample.n,
        calculation: 'y(${sample.n}) = x(-${sample.n}) = x(${-sample.n}) = ${sample.value}',
        result: sample.value,
      ));
    }
    
    return ExplanationStep(
      title: 'Time Folding (Reversal)',
      description: 'Signal is reflected about the vertical axis (n = 0).\n'
          'The signal is "flipped" horizontally.',
      formula: 'y(n) = x(-n)',
      examples: examples,
    );
  }

  static ExplanationStep _scaleExplanation(int mu, List<SignalValue> input, List<SignalValue> output) {
    final scaleType = mu.abs() > 1 ? 'compression' : 'expansion';
    
    final examples = <CalculationExample>[];
    for (var sample in output.where((s) => s.value != 0).take(3)) {
      examples.add(CalculationExample(
        n: sample.n,
        calculation: 'y(${sample.n}) = x($mu × ${sample.n}) = x(${mu * sample.n}) = ${sample.value}',
        result: sample.value,
      ));
    }
    
    return ExplanationStep(
      title: 'Time Scaling',
      description: 'Signal undergoes $scaleType with factor μ = $mu.\n'
          '|μ| > 1: Compression\n'
          '|μ| < 1: Expansion',
      formula: 'y(n) = x(μn) where μ = $mu',
      examples: examples,
    );
  }

  static ExplanationStep _composeExplanation(String expr, List<SignalValue> input, List<SignalValue> output) {
    final examples = <CalculationExample>[];
    for (var sample in output.where((s) => s.value != 0).take(3)) {
      examples.add(CalculationExample(
        n: sample.n,
        calculation: 'y(${sample.n}) = x(f(${sample.n})) = ${sample.value}',
        result: sample.value,
      ));
    }
    
    return ExplanationStep(
      title: 'Composition',
      description: 'Signal transformed with index transformation f(n) = $expr.\n'
          'This combines multiple operations into one.',
      formula: 'y(n) = x($expr)',
      examples: examples,
    );
  }

  static ExplanationStep _decomposeExplanation() {
    return ExplanationStep(
      title: 'Even/Odd Decomposition',
      description: 'Any signal can be decomposed into:\n'
          '• Even component: xₑ(n) = [x(n) + x(-n)] / 2\n'
          '• Odd component: xₒ(n) = [x(n) - x(-n)] / 2\n\n'
          'Properties:\n'
          '• xₑ(-n) = xₑ(n) (symmetric)\n'
          '• xₒ(-n) = -xₒ(n) (antisymmetric)\n'
          '• x(n) = xₑ(n) + xₒ(n)',
      formula: 'xₑ(n) = [x(n) + x(-n)]/2\nxₒ(n) = [x(n) - x(-n)]/2',
    );
  }
}

class ArithmeticCalculation {
  final int n;
  final double x1;
  final double x2;
  final double result;
  final String formula;

  ArithmeticCalculation({
    required this.n,
    required this.x1,
    required this.x2,
    required this.result,
    required this.formula,
  });
}

class ArithmeticResult {
  final List<SignalValue> output;
  final List<ArithmeticCalculation> calculations;

  ArithmeticResult({required this.output, required this.calculations});
}
