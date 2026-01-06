import 'package:flutter/material.dart';
import '../models/signal_models.dart';
import '../theme/app_theme.dart';

/// Custom stem plot widget untuk sinyal diskrit - dengan fitur tap untuk info
class StemPlot extends StatefulWidget {
  final List<SignalValue> data;
  final String title;
  final Color color;
  final String label;
  final double? height;
  final bool showTitle;

  const StemPlot({
    super.key,
    required this.data,
    required this.title,
    this.color = AppTheme.accentBlue,
    this.label = 'x(n)',
    this.height = 180,
    this.showTitle = true,
  });

  @override
  State<StemPlot> createState() => _StemPlotState();
}

class _StemPlotState extends State<StemPlot> {
  SignalValue? _selectedPoint;
  Offset? _tapPosition;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: AppTheme.bgPrimary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Text('No data', style: TextStyle(color: AppTheme.textMuted)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showTitle)
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 4),
            child: Text(
              widget.title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: widget.color,
              ),
            ),
          ),
        Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: AppTheme.bgPrimary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (details) => _handleTap(details, constraints.biggest),
                onTapUp: (_) {
                  // Keep tooltip visible for a moment
                  Future.delayed(const Duration(seconds: 2), () {
                    if (mounted) {
                      setState(() {
                        _selectedPoint = null;
                        _tapPosition = null;
                      });
                    }
                  });
                },
                child: Stack(
                  children: [
                    CustomPaint(
                      size: constraints.biggest,
                      painter: StemPlotPainter(
                        data: widget.data,
                        color: widget.color,
                        label: widget.label,
                        selectedN: _selectedPoint?.n,
                      ),
                    ),
                    // Tooltip
                    if (_selectedPoint != null && _tapPosition != null)
                      Positioned(
                        left: _getTooltipX(_tapPosition!.dx, constraints.biggest.width),
                        top: _getTooltipY(_tapPosition!.dy, constraints.biggest.height),
                        child: _buildTooltip(),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _handleTap(TapDownDetails details, Size size) {
    final padding = const EdgeInsets.fromLTRB(45, 15, 25, 30);
    final plotArea = Rect.fromLTWH(
      padding.left,
      padding.top,
      size.width - padding.left - padding.right,
      size.height - padding.top - padding.bottom,
    );

    final tapX = details.localPosition.dx;
    final tapY = details.localPosition.dy;

    // Check if tap is within plot area
    if (tapX < plotArea.left || tapX > plotArea.right ||
        tapY < plotArea.top || tapY > plotArea.bottom) {
      setState(() {
        _selectedPoint = null;
        _tapPosition = null;
      });
      return;
    }

    // Find closest data point
    final data = widget.data;
    if (data.isEmpty) return;

    final minN = data.map((s) => s.n).reduce((a, b) => a < b ? a : b);
    final maxN = data.map((s) => s.n).reduce((a, b) => a > b ? a : b);
    final range = maxN - minN;

    // Convert tap position to n value
    double pixelToN(double x) {
      if (range == 0) return minN.toDouble();
      return minN - 0.5 + ((x - plotArea.left) / plotArea.width) * (range + 1);
    }

    final tappedN = pixelToN(tapX);
    
    // Find closest point
    SignalValue? closest;
    double minDist = double.infinity;
    
    for (final sample in data) {
      final dist = (sample.n - tappedN).abs();
      if (dist < minDist && dist < 0.6) {
        minDist = dist;
        closest = sample;
      }
    }

    setState(() {
      _selectedPoint = closest;
      _tapPosition = closest != null ? details.localPosition : null;
    });
  }

  double _getTooltipX(double tapX, double width) {
    const tooltipWidth = 90.0;
    if (tapX + tooltipWidth > width - 10) {
      return tapX - tooltipWidth - 10;
    }
    return tapX + 10;
  }

  double _getTooltipY(double tapY, double height) {
    const tooltipHeight = 50.0;
    if (tapY - tooltipHeight < 10) {
      return tapY + 10;
    }
    return tapY - tooltipHeight - 10;
  }

  Widget _buildTooltip() {
    if (_selectedPoint == null) return const SizedBox.shrink();
    
    final value = _selectedPoint!.value;
    final valueStr = value == value.roundToDouble() 
        ? value.toInt().toString() 
        : value.toStringAsFixed(3);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: widget.color, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.label}',
            style: TextStyle(
              color: widget.color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'n = ${_selectedPoint!.n}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
          Text(
            'value = $valueStr',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter untuk stem plot
class StemPlotPainter extends CustomPainter {
  final List<SignalValue> data;
  final Color color;
  final String label;
  final int? selectedN;

  StemPlotPainter({
    required this.data,
    required this.color,
    required this.label,
    this.selectedN,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final padding = const EdgeInsets.fromLTRB(45, 15, 25, 30);
    final plotArea = Rect.fromLTWH(
      padding.left,
      padding.top,
      size.width - padding.left - padding.right,
      size.height - padding.top - padding.bottom,
    );

    // Calculate ranges
    final minN = data.map((s) => s.n).reduce((a, b) => a < b ? a : b);
    final maxN = data.map((s) => s.n).reduce((a, b) => a > b ? a : b);
    final minVal = data.map((s) => s.value).reduce((a, b) => a < b ? a : b);
    final maxVal = data.map((s) => s.value).reduce((a, b) => a > b ? a : b);
    
    // Calculate nice Y range with clean numbers
    final dataYMin = minVal < 0 ? minVal : 0.0;
    final dataYMax = maxVal > 0 ? maxVal : 1.0;
    
    // Get nice round numbers for axis
    final niceYMin = _niceFloor(dataYMin);
    final niceYMax = _niceCeil(dataYMax);
    final yMin = niceYMin.toDouble();
    final yMax = niceYMax.toDouble();
    final yRange = yMax - yMin;

    // Transform functions
    double xToPixel(double n) {
      final range = maxN - minN;
      if (range == 0) return plotArea.center.dx;
      return plotArea.left + ((n - minN + 0.5) / (range + 1)) * plotArea.width;
    }

    double yToPixel(double v) {
      if (yRange == 0) return plotArea.center.dy;
      return plotArea.bottom - ((v - yMin) / yRange) * plotArea.height;
    }

    // Draw background grid
    final gridPaint = Paint()
      ..color = const Color(0xFF334155)
      ..strokeWidth = 1;

    // Horizontal grid lines (5 lines)
    for (int i = 0; i <= 4; i++) {
      final y = plotArea.top + (i / 4) * plotArea.height;
      canvas.drawLine(
        Offset(plotArea.left, y),
        Offset(plotArea.right, y),
        gridPaint,
      );
    }

    // Vertical grid lines at each n
    for (int n = minN; n <= maxN; n++) {
      final x = xToPixel(n.toDouble());
      canvas.drawLine(
        Offset(x, plotArea.top),
        Offset(x, plotArea.bottom),
        gridPaint,
      );
    }

    // Draw zero line (thicker, more visible)
    final zeroY = yToPixel(0);
    if (zeroY >= plotArea.top && zeroY <= plotArea.bottom) {
      final zeroPaint = Paint()
        ..color = const Color(0xFF64748b)
        ..strokeWidth = 2;
      canvas.drawLine(
        Offset(plotArea.left, zeroY),
        Offset(plotArea.right, zeroY),
        zeroPaint,
      );
    }

    // Draw stems and markers
    final stemPaint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final markerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final markerBorderPaint = Paint()
      ..color = AppTheme.bgPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Highlight paint for selected point
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    for (final sample in data) {
      final x = xToPixel(sample.n.toDouble());
      final yValue = yToPixel(sample.value);
      final y0 = yToPixel(0);
      
      final isSelected = selectedN == sample.n;

      // Draw highlight ring if selected
      if (isSelected) {
        canvas.drawCircle(Offset(x, yValue), 14, highlightPaint);
      }

      // Draw stem line from 0 to value
      if (isSelected) {
        final selectedStemPaint = Paint()
          ..color = Colors.white
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(x, y0), Offset(x, yValue), selectedStemPaint);
      }
      canvas.drawLine(Offset(x, y0), Offset(x, yValue), stemPaint);

      // Draw marker (filled circle with border)
      final radius = isSelected ? 10.0 : 8.0;
      canvas.drawCircle(Offset(x, yValue), radius, markerPaint);
      
      if (isSelected) {
        final selectedBorderPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;
        canvas.drawCircle(Offset(x, yValue), radius, selectedBorderPaint);
      } else {
        canvas.drawCircle(Offset(x, yValue), radius, markerBorderPaint);
      }
    }

    // Draw axis labels
    final textStyle = TextStyle(
      color: const Color(0xFF94a3b8),
      fontSize: 11,
      fontWeight: FontWeight.w500,
    );
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // X axis labels (n values)
    for (int n = minN; n <= maxN; n++) {
      final x = xToPixel(n.toDouble());
      textPainter.text = TextSpan(text: '$n', style: textStyle);
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, plotArea.bottom + 6),
      );
    }

    // Y axis labels - use nice round numbers
    final yLabels = _generateNiceYLabels(yMin, yMax);
    
    for (final yVal in yLabels) {
      final y = yToPixel(yVal);
      if (y >= plotArea.top - 5 && y <= plotArea.bottom + 5) {
        String labelText;
        if (yVal == yVal.roundToDouble()) {
          labelText = yVal.toInt().toString();
        } else if (yVal == (yVal * 2).round() / 2) {
          // Check if it's a .5 value
          labelText = yVal.toStringAsFixed(1);
        } else {
          labelText = yVal.toStringAsFixed(1);
        }
        
        textPainter.text = TextSpan(text: labelText, style: textStyle);
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(padding.left - textPainter.width - 8, y - textPainter.height / 2),
        );
      }
    }

    // Y axis title (rotated)
    textPainter.text = TextSpan(
      text: label,
      style: TextStyle(
        color: const Color(0xFF94a3b8),
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
    textPainter.layout();
    
    canvas.save();
    canvas.translate(12, plotArea.top + plotArea.height / 2 + textPainter.width / 2);
    canvas.rotate(-3.14159 / 2);
    textPainter.paint(canvas, Offset.zero);
    canvas.restore();
  }
  
  // Helper: Get nice floor value
  double _niceFloor(double value) {
    if (value >= 0) return 0;
    if (value >= -1) return -1;
    if (value >= -2) return -2;
    if (value >= -5) return -5;
    return (value / 5).floor() * 5.0;
  }
  
  // Helper: Get nice ceiling value
  double _niceCeil(double value) {
    if (value <= 0) return 0;
    if (value <= 1) return 1;
    if (value <= 2) return 2;
    if (value <= 3) return 3;
    if (value <= 4) return 4;
    if (value <= 5) return 5;
    if (value <= 10) return 10;
    return (value / 5).ceil() * 5.0;
  }
  
  // Helper: Generate nice Y axis labels
  List<double> _generateNiceYLabels(double yMin, double yMax) {
    final range = yMax - yMin;
    
    if (range <= 1) {
      // Small range: 0, 0.5, 1 or similar
      if (yMin >= 0 && yMax <= 1) {
        return [0, 0.5, 1];
      } else if (yMin >= -1 && yMax <= 0) {
        return [-1, -0.5, 0];
      } else {
        return [yMin, 0, yMax];
      }
    } else if (range <= 2) {
      // Range 0-2
      if (yMin >= 0) {
        return [0, 1, 2];
      } else {
        return [yMin.toInt().toDouble(), 0, yMax.toInt().toDouble()];
      }
    } else if (range <= 5) {
      // Range 0-5
      List<double> labels = [];
      for (int i = yMin.floor(); i <= yMax.ceil(); i++) {
        labels.add(i.toDouble());
      }
      return labels;
    } else {
      // Larger range - use step
      final step = range <= 10 ? 2.0 : 5.0;
      List<double> labels = [];
      double current = (yMin / step).floor() * step;
      while (current <= yMax) {
        labels.add(current);
        current += step;
      }
      return labels;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Dual stem plot for input/output comparison - seperti web
class DualStemPlot extends StatelessWidget {
  final List<SignalValue> inputData;
  final List<SignalValue> outputData;
  final String inputLabel;
  final String outputLabel;

  const DualStemPlot({
    super.key,
    required this.inputData,
    required this.outputData,
    this.inputLabel = 'x(n)',
    this.outputLabel = 'y(n)',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          const Center(
            child: Text(
              'Signal Transformation',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(color: AppTheme.accentBlue, label: inputLabel),
              const SizedBox(width: 24),
              _LegendItem(color: AppTheme.accentOrange, label: outputLabel),
            ],
          ),
          const SizedBox(height: 12),
          // Input plot
          StemPlot(
            data: inputData,
            title: 'Signal Asli $inputLabel',
            color: AppTheme.accentBlue,
            label: inputLabel,
            height: 160,
          ),
          const SizedBox(height: 12),
          // Output plot
          StemPlot(
            data: outputData,
            title: 'Hasil Transformasi $outputLabel',
            color: AppTheme.accentOrange,
            label: outputLabel,
            height: 160,
          ),
        ],
      ),
    );
  }
}

/// Triple stem plot for decomposition - x(n), xe(n), xo(n)
class DecompositionPlot extends StatelessWidget {
  final List<SignalValue> original;
  final List<SignalValue> even;
  final List<SignalValue> odd;

  const DecompositionPlot({
    super.key,
    required this.original,
    required this.even,
    required this.odd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title with legend
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Even/Odd Signal Decomposition',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              Row(
                children: [
                  _LegendItem(color: AppTheme.accentBlue, label: 'x(n)', isCircle: true),
                  const SizedBox(width: 12),
                  _LegendItem(color: AppTheme.accentGreen, label: 'xe(n)', isDiamond: true),
                  const SizedBox(width: 12),
                  _LegendItem(color: const Color(0xFFa855f7), label: 'xo(n)', isSquare: true),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Original signal
          StemPlot(
            data: original,
            title: 'Signal Asli x(n)',
            color: AppTheme.accentBlue,
            label: 'x(n)',
            height: 140,
          ),
          const SizedBox(height: 8),
          // Even component
          StemPlot(
            data: even,
            title: 'Komponen Genap xe(n) = [x(n)+x(-n)]/2',
            color: AppTheme.accentGreen,
            label: 'xe(n)',
            height: 140,
          ),
          const SizedBox(height: 8),
          // Odd component
          StemPlot(
            data: odd,
            title: 'Komponen Ganjil xo(n) = [x(n)-x(-n)]/2',
            color: const Color(0xFFa855f7),
            label: 'xo(n)',
            height: 140,
          ),
        ],
      ),
    );
  }
}

/// Triple stem plot for arithmetic operations - x1(n), x2(n), y(n)
class ArithmeticPlot extends StatelessWidget {
  final List<SignalValue> signal1;
  final List<SignalValue> signal2;
  final List<SignalValue> result;
  final String operationName;

  const ArithmeticPlot({
    super.key,
    required this.signal1,
    required this.signal2,
    required this.result,
    this.operationName = 'Hasil Operasi',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          const Center(
            child: Text(
              'Operasi Aritmatika Signal',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(color: AppTheme.accentBlue, label: 'x1(n)', isCircle: true),
              const SizedBox(width: 16),
              _LegendItem(color: AppTheme.accentGreen, label: 'x2(n)', isDiamond: true),
              const SizedBox(width: 16),
              _LegendItem(color: AppTheme.accentOrange, label: 'y(n)', isSquare: true),
            ],
          ),
          const SizedBox(height: 12),
          // Signal 1
          StemPlot(
            data: signal1,
            title: 'Signal Pertama x1(n)',
            color: AppTheme.accentBlue,
            label: 'x1(n)',
            height: 130,
          ),
          const SizedBox(height: 8),
          // Signal 2
          StemPlot(
            data: signal2,
            title: 'Signal Kedua x2(n)',
            color: AppTheme.accentGreen,
            label: 'x2(n)',
            height: 130,
          ),
          const SizedBox(height: 8),
          // Result
          StemPlot(
            data: result,
            title: '$operationName y(n)',
            color: AppTheme.accentOrange,
            label: 'y(n)',
            height: 130,
          ),
        ],
      ),
    );
  }
}

/// Legend item widget
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isCircle;
  final bool isDiamond;
  final bool isSquare;

  const _LegendItem({
    required this.color,
    required this.label,
    this.isCircle = false,
    this.isDiamond = false,
    this.isSquare = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isDiamond)
          Transform.rotate(
            angle: 0.785398, // 45 degrees
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          )
        else if (isSquare)
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          )
        else
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
