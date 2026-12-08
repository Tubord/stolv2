import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

class Customer extends PositionComponent with TapCallbacks {
  final String dishEmoji;
  final VoidCallback onOrderAccepted;

  bool _arrived = false;
  bool _accepted = false;

  double _animationTime = 0;

  Customer({required this.dishEmoji, required this.onOrderAccepted})
    : super(position: Vector2(370, 75), size: Vector2(82, 85), priority: 10);

  @override
  void update(double dt) {
    super.update(dt);

    _animationTime += dt;

    if (!_arrived) {
      position.x -= 100 * dt;

      if (position.x <= 250) {
        position.x = 250;
        _arrived = true;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final bob = _arrived ? 0.0 : math.sin(_animationTime * 14) * 2;

    canvas.save();
    canvas.translate(0, bob);

    // Тень.
    canvas.drawOval(
      const Rect.fromLTWH(17, 73, 48, 10),
      Paint()..color = const Color(0x33000000),
    );

    // Ноги.
    for (final x in [29.0, 45.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 58, 10, 18),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF493D38),
      );
    }

    // Туловище.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(21, 36, 40, 32),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFF6C8A75),
    );

    // Руки.
    for (final x in [15.0, 59.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 40, 9, 23),
          const Radius.circular(5),
        ),
        Paint()..color = const Color(0xFFE8B58D),
      );
    }

    // Голова.
    canvas.drawCircle(
      const Offset(41, 27),
      19,
      Paint()..color = const Color(0xFFE8B58D),
    );

    // Волосы.
    final hair = Path()
      ..moveTo(22, 27)
      ..quadraticBezierTo(16, 5, 41, 6)
      ..quadraticBezierTo(65, 6, 60, 26)
      ..lineTo(49, 17)
      ..lineTo(39, 23)
      ..lineTo(29, 19)
      ..close();

    canvas.drawPath(hair, Paint()..color = const Color(0xFF49332A));

    // Глаза.
    for (final x in [34.0, 48.0]) {
      canvas.drawCircle(
        Offset(x, 29),
        2,
        Paint()..color = const Color(0xFF49332A),
      );
    }

    // Улыбка.
    canvas.drawArc(
      const Rect.fromLTWH(36, 32, 10, 7),
      0,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFF49332A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    canvas.restore();

    if (_arrived && !_accepted) {
      _drawOrderBubble(canvas);
    }

    if (_accepted) {
      _drawAcceptedIcon(canvas);
    }
  }

  void _drawOrderBubble(Canvas canvas) {
    final floating = math.sin(_animationTime * 3) * 2;

    canvas.save();
    canvas.translate(0, floating);

    final bubble = Path()
      ..moveTo(9, -18)
      ..cubicTo(0, -35, 18, -50, 39, -46)
      ..cubicTo(61, -53, 80, -37, 74, -22)
      ..quadraticBezierTo(71, -9, 49, -10)
      ..lineTo(40, 3)
      ..lineTo(34, -10)
      ..quadraticBezierTo(13, -7, 9, -18)
      ..close();

    canvas.drawPath(bubble, Paint()..color = Colors.white);

    canvas.drawPath(
      bubble,
      Paint()
        ..color = const Color(0xFF49332A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    final painter = TextPainter(
      text: TextSpan(text: dishEmoji, style: const TextStyle(fontSize: 28)),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(canvas, Offset(41 - painter.width / 2, -44));

    canvas.restore();
  }

  void _drawAcceptedIcon(Canvas canvas) {
    canvas.drawCircle(
      const Offset(41, -14),
      12,
      Paint()..color = const Color(0xFF3E7950),
    );

    final check = Path()
      ..moveTo(35, -14)
      ..lineTo(39, -10)
      ..lineTo(47, -18);

    canvas.drawPath(
      check,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    return point.x >= 0 &&
        point.x <= size.x &&
        point.y >= -52 &&
        point.y <= size.y;
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!_arrived || _accepted) return;

    _accepted = true;
    onOrderAccepted();
  }
}
