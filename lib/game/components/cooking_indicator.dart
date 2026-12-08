import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class CookingIndicator extends CustomPainter {
  final double progress;
  final double readyFrom;
  final double readyUntil;

  const CookingIndicator({
    required this.progress,
    required this.readyFrom,
    required this.readyUntil,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final strokeWidth = size.shortestSide * 0.12;

    final radius = (size.shortestSide - strokeWidth) / 2;

    final rect = Rect.fromCircle(center: center, radius: radius);

    const startAngle = -math.pi / 2;
    const fullCircle = math.pi * 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;

    // Серая зона.
    paint.color = const Color(0xFF929A96);

    canvas.drawCircle(center, radius, paint);

    // Зелёная зона готовности.
    paint.color = const Color(0xFF73B87E);

    canvas.drawArc(
      rect,
      startAngle + readyFrom * fullCircle,
      (readyUntil - readyFrom) * fullCircle,
      false,
      paint,
    );

    // Красная зона порчи.
    paint.color = const Color(0xFFC4492A);

    canvas.drawArc(
      rect,
      startAngle + readyUntil * fullCircle,
      (1 - readyUntil) * fullCircle,
      false,
      paint,
    );

    // Пройденное время.
    paint
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = strokeWidth * 0.28;

    canvas.drawArc(rect, startAngle, progress * fullCircle, false, paint);

    // Движущийся указатель.
    final angle = startAngle + progress * fullCircle;

    final pointer = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );

    canvas.drawCircle(
      pointer,
      strokeWidth * 0.65,
      Paint()..color = const Color(0xFF241C16),
    );

    canvas.drawCircle(
      pointer,
      strokeWidth * 0.45,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CookingIndicator oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.readyFrom != readyFrom ||
        oldDelegate.readyUntil != readyUntil;
  }
}
