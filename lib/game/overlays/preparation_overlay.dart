import 'package:material_ui/material_ui.dart';

import '../models/ingredient.dart';

class PreparationOverlay extends StatefulWidget {
  final List<Ingredient> ingredients;
  final VoidCallback onChanged;

  const PreparationOverlay({
    super.key,
    required this.ingredients,
    required this.onChanged,
  });

  @override
  State<PreparationOverlay> createState() => _PreparationOverlayState();
}

class _PreparationOverlayState extends State<PreparationOverlay> {
  Ingredient? _selected;

  @override
  void initState() {
    super.initState();

    for (final ingredient in widget.ingredients) {
      if (ingredient.state == IngredientState.raw) {
        _selected = ingredient;
        break;
      }
    }
  }

  String get _tool {
    switch (_selected?.preparation) {
      case PreparationType.cutting:
        return '🔪';
      case PreparationType.washing:
        return '💧';
      case PreparationType.shaping:
        return '🖐️';
      case PreparationType.mixing:
        return '🥄';
      default:
        return '';
    }
  }

  void _prepare() {
    final ingredient = _selected;

    if (ingredient == null || ingredient.state != IngredientState.raw) {
      return;
    }

    setState(() {
      ingredient.prepare();
    });

    widget.onChanged();
  }

  Color _ingredientColor(Ingredient ingredient) {
    if (ingredient.state == IngredientState.ready) {
      return const Color(0xFF3E7950);
    }

    if (ingredient.state == IngredientState.prepared) {
      return const Color(0xFFC4492A);
    }

    return const Color(0xFF241C16);
  }

  @override
  Widget build(BuildContext context) {
    final available = widget.ingredients
        .where(
          (ingredient) =>
              ingredient.state == IngredientState.raw ||
              ingredient.state == IngredientState.prepared ||
              ingredient.state == IngredientState.ready,
        )
        .toList();

    final selected = _selected;

    return Scaffold(
      backgroundColor: const Color(0xFFF3EADF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3EADF),
        title: const Text('Рабочий стол'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                'Выбери ингредиент',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (available.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Сначала возьми продукты '
                    'из холодильника.',
                    textAlign: TextAlign.center,
                  ),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: available.map((ingredient) {
                  final isSelected = identical(_selected, ingredient);

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selected = ingredient;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 88,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFAF3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFFC4492A)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            ingredient.emoji,
                            style: const TextStyle(fontSize: 36),
                          ),
                          Text(
                            ingredient.name,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: _ingredientColor(ingredient),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (ingredient.state == IngredientState.ready)
                            const Icon(
                              Icons.check_circle,
                              color: Color(0xFF3E7950),
                              size: 16,
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (selected != null) ...[
                const SizedBox(height: 24),
                Text(
                  selected.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(selected.preparationLabel),
                const SizedBox(height: 16),

                // Разделочная доска.
                GestureDetector(
                  onTap: _prepare,
                  child: Container(
                    width: double.infinity,
                    height: 240,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9CA95),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFB48B56),
                        width: 5,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 100),
                          child: Transform.rotate(
                            key: ValueKey(
                              '${selected.id}-'
                              '${selected.preparationProgress}',
                            ),
                            angle: selected.preparationProgress.isEven
                                ? -0.08
                                : 0.08,
                            child: Text(
                              selected.emoji,
                              style: const TextStyle(fontSize: 100),
                            ),
                          ),
                        ),
                        if (selected.state == IngredientState.raw)
                          Positioned(
                            right: 20,
                            top: 20,
                            child: Text(
                              _tool,
                              style: const TextStyle(fontSize: 52),
                            ),
                          ),
                        if (selected.state != IngredientState.raw)
                          const Positioned(
                            right: 16,
                            bottom: 16,
                            child: Icon(
                              Icons.check_circle,
                              color: Color(0xFF3E7950),
                              size: 36,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                LinearProgressIndicator(
                  value: selected.requiredPreparationTaps == 0
                      ? 1.0
                      : (selected.preparationProgress /
                                selected.requiredPreparationTaps)
                            .clamp(0.0, 1.0)
                            .toDouble(),
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: const Color(0xFFE7DCCB),
                  color: selected.state == IngredientState.raw
                      ? const Color(0xFFC4492A)
                      : const Color(0xFF3E7950),
                ),
                const SizedBox(height: 12),
                Text(
                  selected.state == IngredientState.raw
                      ? 'Нажимай на продукт: '
                            '${selected.preparationProgress} / '
                            '${selected.requiredPreparationTaps}'
                      : selected.state == IngredientState.prepared
                      ? 'Подготовлено! Перенеси на плиту.'
                      : 'Ингредиент готов!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _ingredientColor(selected),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Назад на кухню'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
