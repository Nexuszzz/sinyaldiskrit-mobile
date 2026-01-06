import 'package:flutter/material.dart';
import '../models/signal_models.dart';
import '../services/signal_parser.dart';
import '../services/signal_operations.dart';
import '../data/example_problems.dart';

class SignalProvider extends ChangeNotifier {
  // Input state
  InputMode _inputMode = InputMode.expression;
  String _signalExpression = 'u(n+2) - u(n-1)';
  bool _isValidExpression = true;
  String? _validationError;
  List<SignalValue> _customSamples = [];
  List<SignalValue> _secondSignal = [];

  // Operation state
  Operation _operation = Operation(type: OperationType.none);
  int _nMin = -10;
  int _nMax = 10;

  // Result state
  List<SignalValue> _inputSamples = [];
  List<SignalValue> _outputSamples = [];
  DecompositionResult? _decompositionResult;
  ArithmeticResult? _arithmeticResult;
  ExplanationStep _explanation = ExplanationStep(
    title: 'Belum Ada Operasi',
    description: 'Klik "Simulate" untuk menghasilkan signal dan menerapkan operasi.',
    formula: '',
  );
  bool _hasSimulated = false;
  bool _showHelp = false;
  bool _showExamples = false;

  // Getters
  InputMode get inputMode => _inputMode;
  String get signalExpression => _signalExpression;
  bool get isValidExpression => _isValidExpression;
  String? get validationError => _validationError;
  List<SignalValue> get customSamples => _customSamples;
  List<SignalValue> get secondSignal => _secondSignal;
  List<SignalValue> get secondSignalSamples => _secondSignal;
  Operation get operation => _operation;
  int get nMin => _nMin;
  int get nMax => _nMax;
  List<SignalValue> get inputSamples => _inputSamples;
  List<SignalValue> get outputSamples => _outputSamples;
  DecompositionResult? get decompositionResult => _decompositionResult;
  ArithmeticResult? get arithmeticResult => _arithmeticResult;
  ExplanationStep get explanation => _explanation;
  bool get hasSimulated => _hasSimulated;
  bool get showHelp => _showHelp;
  bool get showExamples => _showExamples;
  List<ExampleProblem> get examples => exampleProblems;

  // Check if can simulate
  bool get canSimulate {
    final hasSignal1 = _inputMode == InputMode.expression 
        ? _isValidExpression 
        : _customSamples.isNotEmpty;
    
    if (_operation.type == OperationType.arithmetic) {
      final hasSignal2 = _secondSignal.any((s) => s.value != 0);
      return hasSignal1 && hasSignal2 && _operation.arithmeticOp != null;
    }
    
    return hasSignal1;
  }

  // Setters and actions
  void setInputMode(InputMode mode) {
    _inputMode = mode;
    notifyListeners();
  }

  void setSignalExpression(String expr) {
    _signalExpression = expr;
    final result = SignalParser.validateExpression(expr);
    _isValidExpression = result.valid;
    _validationError = result.error;
    notifyListeners();
  }

  void addCustomSample(int n, double value) {
    final existingIndex = _customSamples.indexWhere((s) => s.n == n);
    if (existingIndex >= 0) {
      _customSamples[existingIndex] = SignalValue(n: n, value: value);
    } else {
      _customSamples.add(SignalValue(n: n, value: value));
      _customSamples.sort((a, b) => a.n.compareTo(b.n));
    }
    notifyListeners();
  }

  void removeCustomSample(int index) {
    _customSamples.removeAt(index);
    notifyListeners();
  }

  void clearCustomSamples() {
    _customSamples.clear();
    notifyListeners();
  }

  void addSecondSignalSample(int n, double value) {
    final existingIndex = _secondSignal.indexWhere((s) => s.n == n);
    if (existingIndex >= 0) {
      _secondSignal[existingIndex] = SignalValue(n: n, value: value);
    } else {
      _secondSignal.add(SignalValue(n: n, value: value));
      _secondSignal.sort((a, b) => a.n.compareTo(b.n));
    }
    notifyListeners();
  }

  void removeSecondSignalSample(int index) {
    _secondSignal.removeAt(index);
    notifyListeners();
  }

  void clearSecondSignal() {
    _secondSignal.clear();
    notifyListeners();
  }

  void setOperationType(OperationType type) {
    _operation = Operation(type: type);
    notifyListeners();
  }

  void setOperationK(int k) {
    _operation = _operation.copyWith(k: k);
    notifyListeners();
  }

  void setOperationMu(int mu) {
    _operation = _operation.copyWith(mu: mu);
    notifyListeners();
  }

  void setOperationExpression(String expr) {
    _operation = _operation.copyWith(expression: expr);
    notifyListeners();
  }

  void setArithmeticOp(ArithmeticOperationType op) {
    _operation = _operation.copyWith(arithmeticOp: op);
    notifyListeners();
  }

  void setNMin(int value) {
    _nMin = value;
    notifyListeners();
  }

  void setNMax(int value) {
    _nMax = value;
    notifyListeners();
  }

  void toggleHelp() {
    _showHelp = !_showHelp;
    notifyListeners();
  }

  void toggleExamples() {
    _showExamples = !_showExamples;
    notifyListeners();
  }

  void loadExample(ExampleProblem example) {
    _signalExpression = example.signal;
    _operation = example.operation;
    _nMin = example.nMin;
    _nMax = example.nMax;
    _isValidExpression = true;
    _validationError = null;
    _showExamples = false;
    notifyListeners();
  }

  void simulate() {
    if (!canSimulate) return;

    try {
      List<SignalValue> samples;

      // Generate input samples
      if (_inputMode == InputMode.expression) {
        int inputNMin = _nMin;
        int inputNMax = _nMax;

        // Extend range based on operation
        if (_operation.type == OperationType.decompose || 
            _operation.type == OperationType.fold) {
          final maxAbs = _nMin.abs() > _nMax.abs() ? _nMin.abs() : _nMax.abs();
          inputNMin = -maxAbs;
          inputNMax = maxAbs;
        } else if (_operation.type == OperationType.compose) {
          final extend = (_nMin.abs() > _nMax.abs() ? _nMin.abs() : _nMax.abs()) + 10;
          inputNMin = _nMin < -extend ? _nMin : -extend;
          inputNMax = _nMax > extend ? _nMax : extend;
        } else if (_operation.type == OperationType.scale && _operation.mu != null) {
          final mu = _operation.mu!.abs();
          inputNMin = (_nMin * mu) - 5;
          inputNMax = (_nMax * mu) + 5;
        } else if (_operation.type == OperationType.shift && _operation.k != null) {
          final k = _operation.k!.abs();
          inputNMin = _nMin - k - 5;
          inputNMax = _nMax + k + 5;
        }

        samples = SignalParser.generateSamples(_signalExpression, inputNMin, inputNMax);
      } else {
        samples = [..._customSamples];
        final extendedSamples = <SignalValue>[];
        for (int n = _nMin; n <= _nMax; n++) {
          final existing = samples.where((s) => s.n == n).firstOrNull;
          extendedSamples.add(SignalValue(n: n, value: existing?.value ?? 0));
        }
        samples = extendedSamples;
      }

      _inputSamples = samples.where((s) => s.n >= _nMin && s.n <= _nMax).toList();

      // Apply operation
      if (_operation.type == OperationType.arithmetic && _operation.arithmeticOp != null) {
        _arithmeticResult = SignalOperations.applyArithmeticOperation(
          samples,
          _secondSignal,
          _operation.arithmeticOp!,
          _nMin,
          _nMax,
        );
        _outputSamples = _arithmeticResult!.output;
        _decompositionResult = null;
        
        final opNames = {
          ArithmeticOperationType.add: 'Penjumlahan',
          ArithmeticOperationType.subtract: 'Pengurangan',
          ArithmeticOperationType.multiply: 'Perkalian',
          ArithmeticOperationType.convolve: 'Konvolusi',
        };
        
        _explanation = ExplanationStep(
          title: 'Operasi: ${opNames[_operation.arithmeticOp]}',
          description: 'Operasi ${opNames[_operation.arithmeticOp]} antara x₁(n) dan x₂(n)',
          formula: _operation.arithmeticOp == ArithmeticOperationType.convolve
              ? 'y(n) = Σ x₁(k)×x₂(n-k)'
              : 'y(n) = x₁(n) ${_operation.arithmeticOp == ArithmeticOperationType.add ? '+' : _operation.arithmeticOp == ArithmeticOperationType.subtract ? '-' : '×'} x₂(n)',
        );
      } else if (_operation.type == OperationType.decompose) {
        _decompositionResult = SignalOperations.applyDecomposition(samples, _nMin, _nMax);
        _outputSamples = [];
        _arithmeticResult = null;
        _explanation = SignalOperations.generateExplanation(_operation, samples, []);
      } else {
        _decompositionResult = null;
        _arithmeticResult = null;
        _outputSamples = SignalOperations.applyOperation(samples, _operation, _nMin, _nMax);
        _explanation = SignalOperations.generateExplanation(_operation, _inputSamples, _outputSamples);
      }

      _hasSimulated = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Simulate error: $e');
    }
  }

  void reset() {
    _inputMode = InputMode.expression;
    _signalExpression = 'u(n+2) - u(n-1)';
    _isValidExpression = true;
    _validationError = null;
    _customSamples = [];
    _secondSignal = [];
    _operation = Operation(type: OperationType.none);
    _nMin = -10;
    _nMax = 10;
    _inputSamples = [];
    _outputSamples = [];
    _decompositionResult = null;
    _arithmeticResult = null;
    _hasSimulated = false;
    notifyListeners();
  }
}
