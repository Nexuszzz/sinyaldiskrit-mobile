import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/signal_provider.dart';
import '../models/signal_models.dart';
import '../theme/app_theme.dart';

class SignalInputCard extends StatefulWidget {
  const SignalInputCard({super.key});

  @override
  State<SignalInputCard> createState() => _SignalInputCardState();
}

class _SignalInputCardState extends State<SignalInputCard> {
  final _expressionController = TextEditingController();
  final _customNController = TextEditingController(text: '0');
  final _customValueController = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    final provider = context.read<SignalProvider>();
    _expressionController.text = provider.signalExpression;
  }

  @override
  void dispose() {
    _expressionController.dispose();
    _customNController.dispose();
    _customValueController.dispose();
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
                // Input Mode Tabs
                _buildInputModeTabs(provider),
                const SizedBox(height: 16),

                // Expression Input or Custom Input
                if (provider.inputMode == InputMode.expression)
                  _buildExpressionInput(provider)
                else
                  _buildCustomInput(provider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInputModeTabs(SignalProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Input Signal Mode',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.borderColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildTabButton(
                  label: '📝 Persamaan',
                  isActive: provider.inputMode == InputMode.expression,
                  onTap: () => provider.setInputMode(InputMode.expression),
                ),
              ),
              Expanded(
                child: _buildTabButton(
                  label: '✏️ Custom',
                  isActive: provider.inputMode == InputMode.custom,
                  onTap: () => provider.setInputMode(InputMode.custom),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabButton({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.accentBlue : AppTheme.bgPrimary,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isActive ? Colors.white : AppTheme.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpressionInput(SignalProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Signal Expression x(n)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            GestureDetector(
              onTap: provider.toggleHelp,
              child: Text(
                '? Help',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.accentBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _expressionController,
          onChanged: provider.setSignalExpression,
          style: TextStyle(
            fontFamily: 'monospace',
            color: AppTheme.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'e.g., u(n+2) - u(n-1)',
            errorText: provider.validationError,
            errorStyle: TextStyle(color: AppTheme.accentRed),
          ),
        ),

        // Help box
        if (provider.showHelp) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.bgPrimary,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Supported Functions:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                _buildHelpItem('d(n)', 'Impulse δ(n)'),
                _buildHelpItem('u(n)', 'Unit step'),
                _buildHelpItem('r(n)', 'Ramp'),
                _buildHelpItem('a^n', 'Exponential'),
                const SizedBox(height: 8),
                Text(
                  'Examples:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  'u(n-2), d(n+3), 0.8^n * u(n)',
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: AppTheme.accentBlue,
                  ),
                ),
              ],
            ),
          ),
        ],

        // Examples toggle
        const SizedBox(height: 12),
        GestureDetector(
          onTap: provider.toggleExamples,
          child: Center(
            child: Text(
              '📚 ${provider.showExamples ? "Hide" : "Show"} Examples',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.accentBlue,
              ),
            ),
          ),
        ),

        // Examples list
        if (provider.showExamples) ...[
          const SizedBox(height: 12),
          ...provider.examples.take(6).map((ex) => _buildExampleItem(ex, provider)),
        ],
      ],
    );
  }

  Widget _buildHelpItem(String code, String desc) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 2),
      child: Row(
        children: [
          Text(
            '• $code',
            style: TextStyle(
              fontSize: 11,
              fontFamily: 'monospace',
              color: AppTheme.accentBlue,
            ),
          ),
          Text(
            ' - $desc',
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExampleItem(ExampleProblem example, SignalProvider provider) {
    return GestureDetector(
      onTap: () {
        provider.loadExample(example);
        _expressionController.text = example.signal;
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.bgPrimary,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              example.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              example.signal,
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'monospace',
                color: AppTheme.accentBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomInput(SignalProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Custom Signal Input',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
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
                    controller: _customNController,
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
                  Text('x(n)', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _customValueController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: AppTheme.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                final n = int.tryParse(_customNController.text);
                final value = double.tryParse(_customValueController.text);
                if (n != null && value != null) {
                  provider.addCustomSample(n, value);
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              child: const Text('+ Add'),
            ),
          ],
        ),

        // Custom samples list
        if (provider.customSamples.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: provider.customSamples.asMap().entries.map((entry) {
              return _buildSampleChip(
                'x(${entry.value.n})=${entry.value.value}',
                () => provider.removeCustomSample(entry.key),
                AppTheme.accentBlue,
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
}
