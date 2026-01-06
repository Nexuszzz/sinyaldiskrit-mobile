import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/signal_provider.dart';
import '../theme/app_theme.dart';

class ExplanationCard extends StatelessWidget {
  const ExplanationCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SignalProvider>(
      builder: (context, provider, _) {
        if (!provider.hasSimulated) return const SizedBox.shrink();

        final explanation = provider.explanation;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.description, color: AppTheme.accentBlue, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '📝 Step-by-Step',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  explanation.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),

                // Formula
                if (explanation.formula.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgPrimary,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: Text(
                      explanation.formula,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'monospace',
                        color: AppTheme.accentBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Description
                Text(
                  explanation.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),

                // Examples
                if (explanation.examples.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Divider(color: AppTheme.borderColor),
                  const SizedBox(height: 12),
                  Text(
                    'Contoh Perhitungan:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...explanation.examples.take(5).map((ex) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      ex.calculation,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: AppTheme.textMuted,
                      ),
                    ),
                  )),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
