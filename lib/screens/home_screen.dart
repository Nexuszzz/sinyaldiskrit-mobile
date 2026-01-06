import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/signal_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/signal_input_card.dart';
import '../widgets/operation_controls_card.dart';
import '../widgets/stem_plot.dart';
import '../widgets/explanation_card.dart';
import '../widgets/value_table_card.dart';
import '../widgets/quick_tips_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Main content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Input card
                    const SignalInputCard(),
                    const SizedBox(height: 16),

                    // Operation controls
                    const OperationControlsCard(),
                    const SizedBox(height: 16),

                    // Quick tips
                    const QuickTipsCard(),
                    const SizedBox(height: 16),

                    // Results section
                    _buildResultsSection(),
                    
                    // Footer
                    const SizedBox(height: 24),
                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        border: Border(
          bottom: BorderSide(color: AppTheme.borderColor),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Discrete-Time Signal Simulator',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Visualize and analyze discrete-time signals with step-by-step explanations',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsSection() {
    return Consumer<SignalProvider>(
      builder: (context, provider, _) {
        if (!provider.hasSimulated) {
          return _buildEmptyState();
        }

        final inputSamples = provider.inputSamples;
        final outputSamples = provider.outputSamples;
        final decomp = provider.decompositionResult;
        final secondSignal = provider.secondSignalSamples;

        return Column(
          children: [
            // Signal plots
            if (decomp != null)
              // Decomposition plot with 3 subplots
              DecompositionPlot(
                original: inputSamples,
                even: decomp.even,
                odd: decomp.odd,
              )
            else if (secondSignal.isNotEmpty && outputSamples.isNotEmpty)
              // Arithmetic operation plot with 3 subplots
              ArithmeticPlot(
                signal1: inputSamples,
                signal2: secondSignal,
                result: outputSamples,
                operationName: 'Hasil Operasi',
              )
            else if (outputSamples.isNotEmpty)
              // Standard transformation plot with 2 subplots
              DualStemPlot(
                inputData: inputSamples,
                outputData: outputSamples,
              )
            else
              // Single input plot only
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.bgSecondary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                padding: const EdgeInsets.all(16),
                child: StemPlot(
                  data: inputSamples,
                  title: 'Signal Asli x(n)',
                  color: AppTheme.accentBlue,
                  label: 'x(n)',
                ),
              ),
            
            const SizedBox(height: 16),
            
            // Explanation
            const ExplanationCard(),
            const SizedBox(height: 16),
            
            // Value table
            const ValueTableCard(),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Text(
              '📊',
              style: TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 12),
            Text(
              'Ready to Simulate',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Configure your signal and operation, then click "Simulate" to see the results.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Text(
        'Discrete-Time Signal Simulator | Flutter Version',
        style: TextStyle(
          fontSize: 11,
          color: AppTheme.textMuted,
        ),
      ),
    );
  }
}
