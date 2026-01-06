/// Represents a single discrete signal sample
class SignalValue {
  final int n;
  final double value;

  SignalValue({required this.n, required this.value});

  SignalValue copyWith({int? n, double? value}) {
    return SignalValue(
      n: n ?? this.n,
      value: value ?? this.value,
    );
  }

  @override
  String toString() => 'SignalValue(n: $n, value: $value)';
}

/// Type of signal operations
enum OperationType {
  none,
  shift,
  fold,
  scale,
  compose,
  decompose,
  arithmetic,
}

/// Type of arithmetic operations
enum ArithmeticOperationType {
  add,
  subtract,
  multiply,
  convolve,
}

/// Operation configuration
class Operation {
  final OperationType type;
  final int? k; // shift amount
  final int? mu; // scale factor
  final String? expression; // compose expression
  final ArithmeticOperationType? arithmeticOp;

  Operation({
    this.type = OperationType.none,
    this.k,
    this.mu,
    this.expression,
    this.arithmeticOp,
  });

  Operation copyWith({
    OperationType? type,
    int? k,
    int? mu,
    String? expression,
    ArithmeticOperationType? arithmeticOp,
  }) {
    return Operation(
      type: type ?? this.type,
      k: k ?? this.k,
      mu: mu ?? this.mu,
      expression: expression ?? this.expression,
      arithmeticOp: arithmeticOp ?? this.arithmeticOp,
    );
  }
}

/// Decomposition result for even/odd
class DecompositionResult {
  final List<SignalValue> even;
  final List<SignalValue> odd;

  DecompositionResult({required this.even, required this.odd});
}

/// Calculation step for explanation
class CalculationExample {
  final int n;
  final String calculation;
  final double result;

  CalculationExample({
    required this.n,
    required this.calculation,
    required this.result,
  });
}

/// Explanation step
class ExplanationStep {
  final String title;
  final String description;
  final String formula;
  final List<CalculationExample> examples;

  ExplanationStep({
    required this.title,
    required this.description,
    required this.formula,
    this.examples = const [],
  });
}

/// Input mode type
enum InputMode {
  expression,
  custom,
}

/// Example problem
class ExampleProblem {
  final String id;
  final String name;
  final String description;
  final String signal;
  final Operation operation;
  final int nMin;
  final int nMax;

  ExampleProblem({
    required this.id,
    required this.name,
    required this.description,
    required this.signal,
    required this.operation,
    this.nMin = -10,
    this.nMax = 10,
  });
}
