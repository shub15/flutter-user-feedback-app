import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';

/// The Echo "sound wave" mark, used on the login and splash screens.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 52,
    this.dark = true,
    this.showShadow = true,
  });

  final double size;
  final bool dark;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(
          color: dark ? Colors.white.withValues(alpha: 0.18) : Colors.white,
          width: 1.2,
        ),
        boxShadow: showShadow
            ? <BoxShadow>[
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.32),
                  blurRadius: size * 0.5,
                  offset: Offset(0, size * 0.2),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _WaveMarkPainter(
          color: Colors.white,
          dotColor: const Color(0xFFBEF264),
        ),
      ),
    );
  }
}

class _WaveMarkPainter extends CustomPainter {
  const _WaveMarkPainter({required this.color, required this.dotColor});

  final Color color;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.fill;

    final double w = size.width;
    final double h = size.height;
    final double barWidth = w * 0.095;
    final List<double> heights = <double>[0.30, 0.52, 0.72, 0.44, 0.26];
    final double spacing = w * 0.115;
    final double totalWidth =
        barWidth * heights.length + spacing * (heights.length - 1);
    double x = (w - totalWidth) / 2;
    final double centerY = h * 0.52;

    for (final double factor in heights) {
      final double barHeight = h * factor;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, centerY - barHeight / 2, barWidth, barHeight),
          Radius.circular(barWidth / 2),
        ),
        paint,
      );
      x += barWidth + spacing;
    }

    final Paint dotPaint = Paint()..color = dotColor;
    canvas.drawCircle(Offset(w * 0.5, h * 0.82), w * 0.045, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _WaveMarkPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.dotColor != dotColor;
  }
}
