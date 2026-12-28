import 'package:flutter/material.dart';

enum OnboardingIllustrationKind {
  discover,
  organize,
  flashcards,
  progress,
}

/// Theme-aware vector illustrations for Lexivo onboarding slides.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.kind,
    this.size = 240,
  });

  final OnboardingIllustrationKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _OnboardingIllustrationPainter(
          kind: kind,
          primary: scheme.primary,
          primaryContainer: scheme.primaryContainer,
          secondary: scheme.secondary,
          secondaryContainer: scheme.secondaryContainer,
          tertiary: scheme.tertiary,
          tertiaryContainer: scheme.tertiaryContainer,
          surface: scheme.surface,
          outline: scheme.outlineVariant,
          onPrimary: scheme.onPrimary,
        ),
      ),
    );
  }
}

class _OnboardingIllustrationPainter extends CustomPainter {
  const _OnboardingIllustrationPainter({
    required this.kind,
    required this.primary,
    required this.primaryContainer,
    required this.secondary,
    required this.secondaryContainer,
    required this.tertiary,
    required this.tertiaryContainer,
    required this.surface,
    required this.outline,
    required this.onPrimary,
  });

  final OnboardingIllustrationKind kind;
  final Color primary;
  final Color primaryContainer;
  final Color secondary;
  final Color secondaryContainer;
  final Color tertiary;
  final Color tertiaryContainer;
  final Color surface;
  final Color outline;
  final Color onPrimary;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft circular halo backdrop shared across all illustrations.
    final haloPaint = Paint()
      ..color = primaryContainer.withValues(alpha: 0.55);
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.43, haloPaint);

    // Subtle secondary accent orb.
    canvas.drawCircle(
      Offset(w * 0.8, h * 0.22),
      w * 0.08,
      Paint()..color = tertiaryContainer.withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      Offset(w * 0.18, h * 0.78),
      w * 0.055,
      Paint()..color = secondaryContainer,
    );

    switch (kind) {
      case OnboardingIllustrationKind.discover:
        _paintDiscover(canvas, size);
      case OnboardingIllustrationKind.organize:
        _paintOrganize(canvas, size);
      case OnboardingIllustrationKind.flashcards:
        _paintFlashcards(canvas, size);
      case OnboardingIllustrationKind.progress:
        _paintProgress(canvas, size);
    }
  }

  void _drawCard(
    Canvas canvas,
    Rect rect, {
    double radius = 18,
    Color? fill,
    double borderWidth = 1.5,
  }) {
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(
      rrect.shift(const Offset(0, 8)),
      Paint()..color = primary.withValues(alpha: 0.12),
    );
    canvas.drawRRect(rrect, Paint()..color = fill ?? surface);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth,
    );
  }

  void _drawLine(
    Canvas canvas,
    double x1,
    double y,
    double x2,
    Color color, {
    double stroke = 8,
  }) {
    canvas.drawLine(
      Offset(x1, y),
      Offset(x2, y),
      Paint()
        ..color = color
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintDiscover(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Back tilted card.
    canvas.save();
    canvas.translate(w * 0.5, h * 0.5);
    canvas.rotate(-0.08);
    _drawCard(
      canvas,
      Rect.fromCenter(center: Offset.zero, width: w * 0.54, height: h * 0.58),
      fill: secondaryContainer.withValues(alpha: 0.8),
    );
    canvas.restore();

    // Main Word of the Day card.
    final cardRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.52),
      width: w * 0.56,
      height: h * 0.58,
    );
    _drawCard(canvas, cardRect);

    // Gradient header band.
    final headerRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(cardRect.left, cardRect.top, cardRect.width, h * 0.16),
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
    );
    canvas.drawRRect(headerRect, Paint()..color = primary);

    // Bookmark ribbon hanging on top-right.
    final ribbon = Path()
      ..moveTo(cardRect.right - w * 0.12, cardRect.top - h * 0.03)
      ..lineTo(cardRect.right - w * 0.05, cardRect.top - h * 0.03)
      ..lineTo(cardRect.right - w * 0.05, cardRect.top + h * 0.14)
      ..lineTo(cardRect.right - w * 0.085, cardRect.top + h * 0.11)
      ..lineTo(cardRect.right - w * 0.12, cardRect.top + h * 0.14)
      ..close();
    canvas.drawPath(ribbon, Paint()..color = tertiary);

    // Word text bars.
    _drawLine(
      canvas,
      cardRect.left + w * 0.07,
      cardRect.top + h * 0.27,
      cardRect.right - w * 0.14,
      primary,
      stroke: 11,
    );
    _drawLine(
      canvas,
      cardRect.left + w * 0.07,
      cardRect.top + h * 0.36,
      cardRect.right - w * 0.24,
      outline,
      stroke: 6,
    );
    _drawLine(
      canvas,
      cardRect.left + w * 0.07,
      cardRect.top + h * 0.44,
      cardRect.right - w * 0.09,
      secondary.withValues(alpha: 0.45),
      stroke: 6,
    );
    _drawLine(
      canvas,
      cardRect.left + w * 0.07,
      cardRect.top + h * 0.50,
      cardRect.right - w * 0.18,
      secondary.withValues(alpha: 0.35),
      stroke: 6,
    );
  }

  void _paintOrganize(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Stacked word rows.
    for (var i = 0; i < 3; i++) {
      final y = h * (0.27 + i * 0.17);
      final rect = Rect.fromLTWH(w * 0.18, y, w * 0.62, h * 0.13);
      _drawCard(canvas, rect, radius: 14);
      final badgeColor = [primary, secondary, tertiary][i];
      canvas.drawCircle(
        Offset(rect.left + w * 0.075, rect.center.dy),
        w * 0.032,
        Paint()..color = badgeColor,
      );
      _drawLine(
        canvas,
        rect.left + w * 0.14,
        rect.center.dy - h * 0.015,
        rect.right - w * 0.18,
        primary.withValues(alpha: 0.8),
        stroke: 7,
      );
      _drawLine(
        canvas,
        rect.left + w * 0.14,
        rect.center.dy + h * 0.024,
        rect.right - w * 0.28,
        outline,
        stroke: 5,
      );
    }

    // Floating magnifying glass.
    final lensCenter = Offset(w * 0.72, h * 0.68);
    final lensRadius = w * 0.11;
    canvas.drawLine(
      Offset(lensCenter.dx + lensRadius * 0.7, lensCenter.dy + lensRadius * 0.7),
      Offset(w * 0.88, h * 0.84),
      Paint()
        ..color = primary
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(lensCenter, lensRadius, Paint()..color = surface);
    canvas.drawCircle(
      lensCenter,
      lensRadius,
      Paint()
        ..color = primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
  }

  void _paintFlashcards(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Back card (answer side).
    canvas.save();
    canvas.translate(w * 0.56, h * 0.45);
    canvas.rotate(0.12);
    _drawCard(
      canvas,
      Rect.fromCenter(center: Offset.zero, width: w * 0.5, height: h * 0.42),
      fill: secondaryContainer,
    );
    _drawLine(canvas, -w * 0.16, -h * 0.04, w * 0.16, secondary, stroke: 7);
    _drawLine(
      canvas,
      -w * 0.16,
      h * 0.04,
      w * 0.10,
      secondary.withValues(alpha: 0.5),
      stroke: 6,
    );
    canvas.restore();

    // Front card (prompt side).
    canvas.save();
    canvas.translate(w * 0.44, h * 0.55);
    canvas.rotate(-0.07);
    final rect =
        Rect.fromCenter(center: Offset.zero, width: w * 0.52, height: h * 0.42);
    _drawCard(canvas, rect, fill: primary);
    _drawLine(canvas, -w * 0.14, -h * 0.02, w * 0.14, onPrimary, stroke: 11);
    _drawLine(
      canvas,
      -w * 0.09,
      h * 0.07,
      w * 0.09,
      onPrimary.withValues(alpha: 0.65),
      stroke: 6,
    );
    canvas.restore();

    // Checkmark mastery badge.
    final badgeCenter = Offset(w * 0.72, h * 0.72);
    canvas.drawCircle(badgeCenter, w * 0.095, Paint()..color = secondary);
    final check = Path()
      ..moveTo(badgeCenter.dx - w * 0.04, badgeCenter.dy)
      ..lineTo(badgeCenter.dx - w * 0.01, badgeCenter.dy + h * 0.03)
      ..lineTo(badgeCenter.dx + w * 0.045, badgeCenter.dy - h * 0.028);
    canvas.drawPath(
      check,
      Paint()
        ..color = onPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintProgress(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final cardRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.52),
      width: w * 0.68,
      height: h * 0.54,
    );
    _drawCard(canvas, cardRect);

    // Rising bar chart columns.
    final barColors = [
      primaryContainer,
      primary.withValues(alpha: 0.55),
      secondary.withValues(alpha: 0.75),
      primary,
    ];
    final heights = [0.16, 0.24, 0.30, 0.38];
    final baseLine = cardRect.bottom - h * 0.09;
    final barWidth = w * 0.095;
    final gap = w * 0.045;
    final startX = cardRect.left + w * 0.085;

    for (var i = 0; i < heights.length; i++) {
      final bh = h * heights[i];
      final x = startX + i * (barWidth + gap);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, baseLine - bh, barWidth, bh),
          const Radius.circular(8),
        ),
        Paint()..color = barColors[i],
      );
    }

    // Baseline rule.
    _drawLine(
      canvas,
      cardRect.left + w * 0.06,
      baseLine + 6,
      cardRect.right - w * 0.06,
      outline,
      stroke: 3,
    );

    // Goal badge floating top-right.
    final badgeCenter = Offset(cardRect.right - w * 0.05, cardRect.top + h * 0.02);
    canvas.drawCircle(badgeCenter, w * 0.1, Paint()..color = tertiary);
    canvas.drawCircle(
      badgeCenter,
      w * 0.055,
      Paint()
        ..color = onPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5,
    );
    canvas.drawCircle(badgeCenter, w * 0.02, Paint()..color = onPrimary);
  }

  @override
  bool shouldRepaint(covariant _OnboardingIllustrationPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.primary != primary ||
      oldDelegate.surface != surface ||
      oldDelegate.secondary != secondary ||
      oldDelegate.tertiary != tertiary;
}
