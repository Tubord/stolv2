import 'package:material_ui/material_ui.dart';

import '../models/ingredient.dart';
import '../controllers/cooking_controller.dart';
import 'cooking_indicator.dart';

class BurnerWidget extends StatelessWidget {
  final int index;
  final CookingController controller;
  final bool enabled;

  final void Function(int, Ingredient) onStart;
  final void Function(int) onStop;

  const BurnerWidget({
    super.key,
    required this.index,
    required this.controller,
    required this.enabled,
    required this.onStart,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final burner = controller.burners[index];
    final ingredient = burner.ingredient;

    return DragTarget<Ingredient>(
      onWillAcceptWithDetails: (details) {
        return enabled && controller.canStart(index, details.data);
      },
      onAcceptWithDetails: (details) {
        onStart(index, details.data);
      },
      builder: (context, candidates, rejected) {
        final highlighted = candidates.isNotEmpty;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: ingredient != null ? () => onStop(index) : null,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: highlighted
                  ? const Color(0xFF73B87E).withValues(alpha: 0.5)
                  : Colors.transparent,
              border: highlighted
                  ? Border.all(color: const Color(0xFF73B87E), width: 2)
                  : null,
            ),
            child: ingredient == null
                ? const SizedBox.expand()
                : Stack(
                    alignment: Alignment.center,
                    fit: StackFit.expand,
                    children: [
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF262B29),
                        ),
                      ),
                      CustomPaint(
                        painter: CookingIndicator(
                          progress: ingredient.cookingProgress,
                          readyFrom: ingredient.readyFrom,
                          readyUntil: ingredient.readyUntil,
                        ),
                      ),
                      Center(
                        child: FractionallySizedBox(
                          widthFactor: 0.65,
                          heightFactor: 0.65,
                          child: FittedBox(child: Text(ingredient.emoji)),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
