import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/signal_provider.dart';
import '../models/signal_models.dart';
import '../theme/app_theme.dart';

class OperationControlsCard extends StatefulWidget {
  const OperationControlsCard({super.key});

  @override
  State<OperationControlsCard> createState() => _OperationControlsCardState();
}

class _OperationControlsCardState extends State<OperationControlsCard> {
  final _kController = TextEditingController(text: '0');
  final _muController = TextEditingController(text: '1');
  final _composeController = TextEditingController();
  final _nMinController = TextEditingController(text: '-10');
  final _nMaxController = TextEditingController(text: '10');
  final _secondNController = TextEditingController(text: '0');
  final _secondValueController = TextEditingController(text: '1');

  @override
  void dispose() {
    _kController.dispose();
    _muController.dispose();
    _composeController.dispose();
    _nMinController.dispose();
    _nMaxController.dispose();
    _secondNController.dispose();
    _secondValueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SignalProvider>(
      builder: (context, provider, _) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Operation Type Selection
                _buildLabel('Operation Type'),
                const SizedBox(height: 8),
                _buildOperationTypeGrid(provider),

                // Arithmetic operations submenu
                if (provider.operation.type == OperationType.arithmetic) ...[
                  const SizedBox(height: 16),
                  _buildArithmeticSection(provider),
                ],

                // Parameter inputs
                if (provider.operation.type == OperationType.shift) ...[
                  const SizedBox(height: 16),
                  _buildShiftInput(provider),
                ],
                if (provider.operation.type == OperationType.scale) ...[
                  const SizedBox(height: 16),
                  _buildScaleInput(provider),
                ],
                if (provider.operation.type == OperationType.compose) ...[
                  const SizedBox(height: 16),
                  _buildComposeInput(provider),
                ],

                // Divider
                const SizedBox(height: 16),
                Divider(color: AppTheme.borderColor),
                const SizedBox(height: 16),

                // Range controls
                _buildRangeControls(provider),

                // Simulate button
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: provider.canSimulate ? provider.simulate : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: provider.canSimulate 
                          ? AppTheme.accentBlue 
                          : AppTheme.borderColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      '🚀 Simulate',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppTheme.textSecondary,
      ),
    );
  }

  Widget _buildOperationTypeGrid(SignalProvider provider) {
    final operations = [
      ('none', 'None'),
      ('shift', 'Time Shift'),
      ('fold', 'Folding'),
      ('scale', 'Scaling'),
      ('compose', 'Composition'),
      ('decompose', 'Even/Odd'),
      ('arithmetic', '➕ Arithmetic'),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: operations.map((op) {
        final type = OperationType.values.firstWhere(
          (t) => t.name == op.$1,
          orElse: () => OperationType.none,
        );
        final isActive = provider.operation.type == type;

        return GestureDetector(
          onTap: () => provider.setOperationType(type),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isActive ? AppTheme.accentBlue : AppTheme.bgPrimary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isActive ? AppTheme.accentBlue : AppTheme.borderColor,
              ),
            ),
            child: Text(
              op.$2,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : AppTheme.textMuted,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildArithmeticSection(SignalProvider provider) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.accentGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.accentGreen.withOpacity(0.5), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🔢 Pilih Operasi Aritmatika:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.accentGreen,
            ),
          ),
          const SizedBox(height: 12),
          _buildArithmeticGrid(provider),
          const SizedBox(height: 16),
          _buildSecondSignalInput(provider),
        ],
      ),
    );
  }

  Widget _buildArithmeticGrid(SignalProvider provider) {
    final operations = [
      (ArithmeticOperationType.add, '➕ Tambah', 'x₁ + x₂'),
      (ArithmeticOperationType.subtract, '➖ Kurang', 'x₁ - x₂'),
      (ArithmeticOperationType.multiply, '✖️ Kali', 'x₁ × x₂'),
      (ArithmeticOperationType.convolve, '⊛ Konvolusi', 'Σx₁(k)x₂(n-k)'),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: operations.map((op) {
        final isActive = provider.operation.arithmeticOp == op.$1;

        return GestureDetector(
          onTap: () => provider.setArithmeticOp(op.$1),
          child: Container(
            width: (MediaQuery.of(context).size.width - 80) / 2,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isActive ? AppTheme.accentGreen : AppTheme.bgPrimary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isActive ? AppTheme.accentGreen : AppTheme.borderColor,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  op.$2,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isActive ? Colors.white : AppTheme.textPrimary,
                  ),
                ),
                Text(
                  op.$3,
                  style: TextStyle(
                    fontSize: 10,
                    fontFamily: 'monospace',
                    color: isActive ? Colors.white70 : AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSecondSignalInput(SignalProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📊 Signal Kedua x₂(n):',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.accentGreen,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('n', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _secondNController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: AppTheme.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('x₂(n)', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _secondValueController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: AppTheme.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                final n = int.tryParse(_secondNController.text);
                final value = double.tryParse(_secondValueController.text);
                if (n != null && value != null) {
                  provider.addSecondSignalSample(n, value);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGreen,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              child: const Text('+ Add'),
            ),
          ],
        ),
        if (provider.secondSignal.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: provider.secondSignal.asMap().entries.map((entry) {
              return _buildSampleChip(
                'x₂(${entry.value.n})=${entry.value.value}',
                () => provider.removeSecondSignalSample(entry.key),
                AppTheme.accentGreen,
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildSampleChip(String label, VoidCallback onRemove, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontFamily: 'monospace',
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 14, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftInput(SignalProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Shift Amount (k)'),
        const SizedBox(height: 8),
        TextField(
          controller: _kController,
          keyboardType: TextInputType.number,
          onChanged: (value) {
            final k = int.tryParse(value);
            if (k != null) provider.setOperationK(k);
          },
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 4),
        Text(
          '+ shift right, - shift left',
          style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
      ],
    );
  }

  Widget _buildScaleInput(SignalProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Scale Factor (μ)'),
        const SizedBox(height: 8),
        TextField(
          controller: _muController,
          keyboardType: TextInputType.number,
          onChanged: (value) {
            final mu = int.tryParse(value);
            if (mu != null) provider.setOperationMu(mu);
          },
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 4),
        Text(
          '> 1 compression, < 1 expansion',
          style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
      ],
    );
  }

  Widget _buildComposeInput(SignalProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Index Transformation f(n)'),
        const SizedBox(height: 8),
        TextField(
          controller: _composeController,
          onChanged: provider.setOperationExpression,
          style: TextStyle(
            fontFamily: 'monospace',
            color: AppTheme.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: '-n-2 or -2*n+4',
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Examples: -n-2, -2*n+4, 2*n',
          style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
      ],
    );
  }

  Widget _buildRangeControls(SignalProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Sample Range'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('n min', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _nMinController,
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final n = int.tryParse(value);
                      if (n != null) provider.setNMin(n);
                    },
                    style: TextStyle(color: AppTheme.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('n max', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _nMaxController,
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final n = int.tryParse(value);
                      if (n != null) provider.setNMax(n);
                    },
                    style: TextStyle(color: AppTheme.textPrimary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
