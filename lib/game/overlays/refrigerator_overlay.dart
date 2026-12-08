import 'package:material_ui/material_ui.dart';

import '../models/ingredient.dart';

class RefrigeratorOverlay extends StatefulWidget {
  final List<Ingredient> ingredients;
  final VoidCallback onChanged;

  const RefrigeratorOverlay({
    super.key,
    required this.ingredients,
    required this.onChanged,
  });

  @override
  State<RefrigeratorOverlay> createState() => _RefrigeratorOverlayState();
}

class _RefrigeratorOverlayState extends State<RefrigeratorOverlay> {
  void _take(Ingredient ingredient) {
    setState(() {
      ingredient.take();
    });

    widget.onChanged();
  }

  Widget _foodCard(Ingredient ingredient) {
    final available =
        ingredient.state == IngredientState.inFridge ||
        ingredient.state == IngredientState.burned;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: available ? () => _take(ingredient) : null,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE7EFE9),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Center(
                child: Opacity(
                  opacity: available ? 1 : 0.3,
                  child: Text(
                    ingredient.emoji,
                    style: const TextStyle(fontSize: 44),
                  ),
                ),
              ),
            ),
            Text(
              ingredient.name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 4),
            if (available)
              const Text(
                'Взять',
                style: TextStyle(color: Color(0xFF627F75), fontSize: 11),
              )
            else
              const Icon(
                Icons.check_circle,
                color: Color(0xFF3E7950),
                size: 18,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inventory = widget.ingredients
        .where(
          (ingredient) =>
              ingredient.state != IngredientState.inFridge &&
              ingredient.state != IngredientState.burned,
        )
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF829B91),
      appBar: AppBar(
        title: const Text('Холодильник'),
        backgroundColor: const Color(0xFFD4E1D9),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4E1D9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Выбери продукты для заказа',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F5F2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: ListView.builder(
                    itemCount: (widget.ingredients.length + 2) ~/ 3,
                    itemBuilder: (context, row) {
                      return Column(
                        children: [
                          Row(
                            children: List.generate(3, (col) {
                              final index = row * 3 + col;

                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: SizedBox(
                                    height: 110,
                                    child: index < widget.ingredients.length
                                        ? _foodCard(widget.ingredients[index])
                                        : const SizedBox(),
                                  ),
                                ),
                              );
                            }),
                          ),
                          Container(
                            height: 10,
                            decoration: BoxDecoration(
                              color: const Color(0xFFA4BEB1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFAF3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      'Инвентарь: ${inventory.length}'
                      ' / ${widget.ingredients.length}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.ingredients
                          .map(
                            (ingredient) => Container(
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7DCCB),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                inventory.contains(ingredient)
                                    ? ingredient.emoji
                                    : '',
                                style: const TextStyle(fontSize: 28),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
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
