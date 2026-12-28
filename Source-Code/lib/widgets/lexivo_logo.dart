import 'package:flutter/material.dart';

/// Vector brand mark for Lexivo: a rounded gradient badge with a crisp
/// open-book / "L" lexicon emblem rendered via CustomPainter.
class LexivoLogo extends StatelessWidget {
  const LexivoLogo({
    super.key,
    this.size = 88,
    this.showShadow = true,
  });

  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = size * 0.28;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary,
            Color.lerp(scheme.primary, scheme.tertiary, 0.4) ?? scheme.primary,
          ],
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.32),
                  blurRadius: size * 0.28,
                  offset: Offset(0, size * 0.1),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _LexivoMarkPainter(color: scheme.onPrimary),
      ),
    );
  }
}

class _LexivoMarkPainter extends CustomPainter {
  const _LexivoMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = color.withValues(alpha: 0.24)
      ..style = PaintingStyle.fill;

    // Subtle open book page base on the right side.
    final pagePath = Path()
      ..moveTo(w * 0.48, h * 0.64)
      ..quadraticBezierTo(w * 0.63, h * 0.56, w * 0.77, h * 0.62)
      ..lineTo(w * 0.77, h * 0.32)
      ..quadraticBezierTo(w * 0.63, h * 0.26, w * 0.48, h * 0.35)
      ..close();
    canvas.drawPath(pagePath, fill);

    // Bold geometric "L" spine + stroke forming the left side & baseline.
    final lPath = Path()
      ..moveTo(w * 0.31, h * 0.28)
      ..lineTo(w * 0.31, h * 0.68)
      ..lineTo(w * 0.70, h * 0.68);
    canvas.drawPath(lPath, stroke);

    // Crisp page lines representing lexicon entries.
    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.48, h * 0.36),
      Offset(w * 0.70, h * 0.36),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.48, h * 0.50),
      Offset(w * 0.65, h * 0.50),
      linePaint,
    );

    // Tiny accent sparkle dot above the spine.
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.74, h * 0.23), w * 0.048, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _LexivoMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
