import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';

class KitchenRoom extends PositionComponent with TapCallbacks {
  final void Function(String station) onStationTap;

  KitchenRoom({required this.onStationTap}) : super(size: Vector2(360, 560));

  static const fridgeRect = Rect.fromLTWH(15, 225, 85, 155);
  static const tableRect = Rect.fromLTWH(115, 225, 130, 155);
  static const stoveRect = Rect.fromLTWH(260, 225, 85, 155);
  static const servingRect = Rect.fromLTWH(10, 160, 340, 45);

  void _rect(Canvas canvas, Rect rect, Color color, {double radius = 0}) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()..color = color,
    );
  }

  void _label(
    Canvas canvas,
    String text,
    double x,
    double y, {
    double fontSize = 11,
    Color color = const Color(0xFF49332A),
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(canvas, Offset(x - painter.width / 2, y));
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    _drawFloor(canvas);
    _drawWalls(canvas);
    _drawServingCounter(canvas);
    _drawFridge(canvas);
    _drawTable(canvas);
    _drawStove(canvas);
    _drawInventory(canvas);
  }

  void _drawFloor(Canvas canvas) {
    for (int row = 0; row < 14; row++) {
      for (int col = 0; col < 9; col++) {
        final color = (row + col).isEven
            ? const Color(0xFFEEE0C9)
            : const Color(0xFFE4D4BA);

        canvas.drawRect(
          Rect.fromLTWH(col * 40.0, row * 40.0, 40, 40),
          Paint()..color = color,
        );
      }
    }
  }

  void _drawWalls(Canvas canvas) {
    _rect(canvas, const Rect.fromLTWH(0, 0, 360, 150), const Color(0xFFD6B38B));

    _rect(canvas, const Rect.fromLTWH(0, 145, 360, 8), const Color(0xFF95643F));

    // Окно ресторана.
    _rect(
      canvas,
      const Rect.fromLTWH(120, 15, 120, 65),
      const Color(0xFF95643F),
      radius: 5,
    );

    _rect(
      canvas,
      const Rect.fromLTWH(126, 21, 108, 53),
      const Color(0xFFBBD9E0),
      radius: 3,
    );

    _rect(canvas, const Rect.fromLTWH(177, 21, 6, 53), const Color(0xFF95643F));

    _rect(
      canvas,
      const Rect.fromLTWH(126, 45, 108, 5),
      const Color(0xFF95643F),
    );
  }

  void _drawServingCounter(Canvas canvas) {
    _rect(
      canvas,
      servingRect.shift(const Offset(0, 8)),
      const Color(0xFF95643F),
      radius: 5,
    );

    _rect(canvas, servingRect, const Color(0xFFC79560), radius: 5);

    _label(canvas, 'ВЫДАЧА ЗАКАЗОВ', 180, 175);
  }

  void _drawFridge(Canvas canvas) {
    _rect(
      canvas,
      fridgeRect.shift(const Offset(3, 5)),
      const Color(0x22000000),
      radius: 8,
    );

    _rect(canvas, fridgeRect, const Color(0xFF829B91), radius: 8);

    _rect(
      canvas,
      const Rect.fromLTWH(20, 230, 75, 58),
      const Color(0xFFE7EFE9),
      radius: 5,
    );

    _rect(
      canvas,
      const Rect.fromLTWH(20, 293, 75, 82),
      const Color(0xFFD4E1D9),
      radius: 5,
    );

    _rect(
      canvas,
      const Rect.fromLTWH(80, 247, 6, 26),
      const Color(0xFF627F75),
      radius: 3,
    );

    _rect(
      canvas,
      const Rect.fromLTWH(80, 309, 6, 30),
      const Color(0xFF627F75),
      radius: 3,
    );

    _label(canvas, 'Холодильник', 57, 387);
  }

  void _drawTable(Canvas canvas) {
    _rect(
      canvas,
      tableRect.shift(const Offset(0, 8)),
      const Color(0xFF996C47),
      radius: 5,
    );

    _rect(canvas, tableRect, const Color(0xFFCCA373), radius: 5);

    // Разделочная доска.
    _rect(
      canvas,
      const Rect.fromLTWH(126, 241, 80, 70),
      const Color(0xFFE9CA95),
      radius: 6,
    );

    // Нож.
    canvas.drawPath(
      Path()
        ..moveTo(193, 252)
        ..lineTo(228, 244)
        ..lineTo(224, 257)
        ..lineTo(193, 263)
        ..close(),
      Paint()..color = const Color(0xFFDBDEDC),
    );

    _rect(
      canvas,
      const Rect.fromLTWH(181, 255, 17, 9),
      const Color(0xFF49332A),
      radius: 3,
    );

    // Тарелка.
    canvas.drawOval(
      const Rect.fromLTWH(153, 324, 58, 38),
      Paint()..color = const Color(0xFFFFFAF3),
    );

    canvas.drawOval(
      const Rect.fromLTWH(162, 330, 40, 26),
      Paint()
        ..color = const Color(0xFFD7C8B2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    _label(canvas, 'Рабочий стол', 180, 387);
  }

  void _drawStove(Canvas canvas) {
    _rect(
      canvas,
      stoveRect.shift(const Offset(0, 7)),
      const Color(0xFF484E4D),
      radius: 5,
    );

    _rect(canvas, stoveRect, const Color(0xFF737C79), radius: 5);

    _rect(
      canvas,
      const Rect.fromLTWH(264, 230, 77, 117),
      const Color(0xFF373E3C),
      radius: 3,
    );

    // Четыре конфорки.
    for (int i = 0; i < 4; i++) {
      final center = Offset(283 + (i % 2) * 39.0, 255 + (i ~/ 2) * 65.0);

      canvas.drawCircle(center, 16, Paint()..color = const Color(0xFF232827));

      canvas.drawCircle(
        center,
        13,
        Paint()
          ..color = const Color(0xFF9BA3A0)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      canvas.drawCircle(
        center,
        7,
        Paint()
          ..color = const Color(0xFF656D6A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    // Переключатели плиты.
    for (int i = 0; i < 4; i++) {
      canvas.drawCircle(
        Offset(274 + i * 19.0, 363),
        5,
        Paint()..color = const Color(0xFF262B29),
      );
    }

    _label(canvas, 'Плита', 303, 387);
  }

  void _drawInventory(Canvas canvas) {
    _rect(
      canvas,
      const Rect.fromLTWH(10, 460, 340, 85),
      const Color(0xFFFFFAF3),
      radius: 10,
    );

    _label(canvas, 'ИНВЕНТАРЬ', 180, 468);

    for (int i = 0; i < 5; i++) {
      _rect(
        canvas,
        Rect.fromLTWH(19 + i * 65.0, 489, 58, 45),
        const Color(0xFFE7DCCB),
        radius: 6,
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    final point = Offset(event.localPosition.x, event.localPosition.y);

    if (fridgeRect.contains(point)) {
      onStationTap('fridge');
    } else if (tableRect.contains(point)) {
      onStationTap('table');
    } else if (stoveRect.contains(point)) {
      onStationTap('stove');
    } else if (servingRect.contains(point)) {
      onStationTap('serving');
    }
  }
}
