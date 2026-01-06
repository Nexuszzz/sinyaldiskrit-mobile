import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/signal_provider.dart';
import '../theme/app_theme.dart';
import '../models/signal_models.dart';

class ValueTableCard extends StatelessWidget {
  const ValueTableCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SignalProvider>(
      builder: (context, provider, _) {
        if (!provider.hasSimulated) return const SizedBox.shrink();

        final inputSamples = provider.inputSamples;
        final outputSamples = provider.outputSamples;
        final decomp = provider.decompositionResult;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.table_chart, color: AppTheme.accentBlue, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '📋 Tabel Nilai',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Table
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.bgPrimary,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
                        ),
                        child: Row(
                          children: [
                            _buildHeaderCell('n'),
                            _buildHeaderCell('x(n)'),
                            if (decomp != null) ...[
                              _buildHeaderCell('xₑ(n)'),
                              _buildHeaderCell('xₒ(n)'),
                            ] else if (outputSamples.isNotEmpty) ...[
                              _buildHeaderCell('y(n)'),
                            ],
                          ],
                        ),
                      ),

                      // Body
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          itemCount: inputSamples.length > 15 ? 15 : inputSamples.length,
                          itemBuilder: (context, index) {
                            final input = inputSamples[index];
                            
                            return Container(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: AppTheme.borderColor),
                                ),
                              ),
                              child: Row(
                                children: [
                                  _buildDataCell(input.n.toString()),
                                  _buildDataCell(input.value.toStringAsFixed(2)),
                                  if (decomp != null) ...[
                                    _buildDataCell(
                                      index < decomp.even.length 
                                          ? decomp.even[index].value.toStringAsFixed(2) 
                                          : '0',
                                    ),
                                    _buildDataCell(
                                      index < decomp.odd.length 
                                          ? decomp.odd[index].value.toStringAsFixed(2) 
                                          : '0',
                                    ),
                                  ] else if (outputSamples.isNotEmpty) ...[
                                    _buildDataCell(
                                      index < outputSamples.length 
                                          ? outputSamples[index].value.toStringAsFixed(2) 
                                          : '0',
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderCell(String text) {
    return Expanded(
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildDataCell(String text) {
    return Expanded(
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}
