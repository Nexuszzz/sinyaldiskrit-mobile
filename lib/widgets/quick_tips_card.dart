import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class QuickTipsCard extends StatelessWidget {
  const QuickTipsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Tips:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            _buildTip('d(n)', 'for impulse (δ)', AppTheme.accentBlue),
            _buildTip('u(n)', 'for unit step', AppTheme.accentBlue),
            _buildTip('r(n)', 'for ramp', AppTheme.accentBlue),
            _buildTip('Custom', 'input nilai manual', AppTheme.accentGreen),
            _buildTip('Arithmetic', 'operasi 2 signal', AppTheme.accentOrange),
          ],
        ),
      ),
    );
  }

  Widget _buildTip(String code, String desc, Color codeColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          Text(
            '• ',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
          ),
          Text(
            code,
            style: TextStyle(
              fontSize: 11,
              color: codeColor,
              fontFamily: 'monospace',
            ),
          ),
          Text(
            ': $desc',
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
