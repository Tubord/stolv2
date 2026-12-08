import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flame/game.dart';

import '../data/dish_catalog.dart';
import '../game/restaurant_game.dart';
import '../game/models/ingredient.dart';
import '../game/models/recipe.dart';
import '../game/controllers/cooking_controller.dart';
import '../game/components/burner_widget.dart';
import '../game/overlays/refrigerator_overlay.dart';
import '../game/overlays/preparation_overlay.dart';
import '../services/collection_service.dart';

class KitchenScreen extends StatefulWidget {
  const KitchenScreen({super.key});

  @override
  State<KitchenScreen> createState() => _KitchenScreenState();
}

class _KitchenScreenState extends State<KitchenScreen> {
  final CollectionService _collectionService = CollectionService();
  final CookingController _cooking = CookingController();

  Timer? _cookingTimer;

  RestaurantGame? _game;
  Recipe? _recipe;

  bool _loading = true;
  bool _orderAccepted = false;
  bool _stationOpen = false;

  String? _error;

  static const accent = Color(0xFFC4492A);
  static const surface = Color(0xFFFFFAF3);
  static const success = Color(0xFF3E7950);

  @override
  void initState() {
    super.initState();

    _initializeKitchen();

    _cookingTimer = Timer.periodic(
      const Duration(milliseconds: 50),
      (_) => _updateCooking(),
    );
  }

  @override
  void dispose() {
    _cookingTimer?.cancel();
    _cooking.dispose();

    super.dispose();
  }

  Future<void> _initializeKitchen() async {
    try {
      final collected = await _collectionService.loadCollection();

      if (!mounted) return;

      final availableDishes = dishCatalog
          .where((dish) => collected.contains(dish.id))
          .toList();

      if (availableDishes.isEmpty) {
        setState(() {
          _loading = false;
        });
        return;
      }

      final selectedDish =
          availableDishes[Random().nextInt(availableDishes.length)];

      final recipe = Recipe.fromDish(selectedDish);

      setState(() {
        _recipe = recipe;

        _game = RestaurantGame(
          dishEmoji: recipe.emoji,
          onStationTap: _handleStationTap,
          onOrderAccepted: _acceptOrder,
        );

        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = 'Не удалось загрузить кухню: $error';
        _loading = false;
      });
    }
  }

  void _acceptOrder() {
    if (!mounted) return;

    setState(() {
      _orderAccepted = true;
    });
  }

  void _updateCooking() {
    if (!mounted || !_cooking.isCooking) return;
    final burned = _cooking.update();
    setState(() {});
    if (burned.isNotEmpty) {
      final names = burned.map((item) => item.name).join(', ');
      _message('$names: испорчено!');
    }
  }

  void _startCooking(int index, Ingredient ingredient) {
    if (!mounted || !_orderAccepted) return;
    if (_cooking.start(index, ingredient)) {
      setState(() {});
    }
  }

  void _stopCooking(int index) {
    if (!mounted) return;
    final ingredient = _cooking.stop(index);
    if (ingredient == null) return;
    setState(() {});
    switch (ingredient.state) {
      case IngredientState.ready:
        _message('${ingredient.name}: готово!');
        break;
      case IngredientState.prepared:
        _message('${ingredient.name}: нужно готовить дольше.');
        break;
      case IngredientState.burned:
        _message('${ingredient.name}: испорчено! Возьми новый продукт.');
        break;
      default:
        break;
    }
  }

  void _refreshIngredients() {
    if (!mounted) return;

    setState(() {});
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleStationTap(String station) async {
    if (!mounted || _stationOpen) return;

    if (!_orderAccepted) {
      _message('Сначала прими заказ посетителя');
      return;
    }

    final recipe = _recipe!;

    if (station == 'stove') {
      _message(
        'Перетащи подготовленный продукт на конфорку. Нажми на него, чтобы снять.',
      );
      return;
    }

    if (station == 'serving') {
      _message(
        recipe.allIngredientsReady
            ? 'Все ингредиенты готовы! Сборка появится на следующем этапе.'
            : 'Сначала приготовь все ингредиенты.',
      );
      return;
    }

    Widget screen;

    if (station == 'fridge') {
      screen = RefrigeratorOverlay(
        ingredients: recipe.ingredients,
        onChanged: _refreshIngredients,
      );
    } else if (station == 'table') {
      screen = PreparationOverlay(
        ingredients: recipe.ingredients,
        onChanged: _refreshIngredients,
      );
    } else {
      return;
    }

    _stationOpen = true;
    _game?.pauseEngine();

    try {
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => screen));
    } finally {
      _stationOpen = false;

      if (mounted) {
        _game?.resumeEngine();
        setState(() {});
      }
    }
  }

  Color _stateColor(Ingredient ingredient) {
    switch (ingredient.state) {
      case IngredientState.ready:
      case IngredientState.assembled:
        return success;

      case IngredientState.prepared:
      case IngredientState.cooking:
        return accent;

      case IngredientState.burned:
        return Colors.red;

      case IngredientState.raw:
        return const Color(0xFF9A743A);

      case IngredientState.inFridge:
        return Colors.grey;
    }
  }

  IconData _stateIcon(Ingredient ingredient) {
    switch (ingredient.state) {
      case IngredientState.ready:
      case IngredientState.assembled:
        return Icons.check_circle;

      case IngredientState.prepared:
        return Icons.local_fire_department;

      case IngredientState.raw:
        return Icons.restaurant_menu;

      case IngredientState.cooking:
        return Icons.timer;

      case IngredientState.burned:
        return Icons.error_outline;

      case IngredientState.inFridge:
        return Icons.radio_button_unchecked;
    }
  }

  Widget _buildOrderPanel() {
    if (!_orderAccepted) {
      return const Card(
        color: surface,
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            'Нажми на облачко заказа',
            style: TextStyle(fontSize: 11),
          ),
        ),
      );
    }

    final recipe = _recipe!;

    return Card(
      color: surface,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ТЕКУЩИЙ ЗАКАЗ',
              style: TextStyle(
                fontSize: 9,
                color: accent,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${recipe.emoji} ${recipe.name}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 10),

            for (final ingredient in recipe.ingredients)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  children: [
                    Icon(
                      _stateIcon(ingredient),
                      color: _stateColor(ingredient),
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        ingredient.name,
                        style: TextStyle(
                          fontSize: 10,
                          color: _stateColor(ingredient),
                          fontWeight: ingredient.state == IngredientState.ready
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 4),
            Text(
              'Готово: ${recipe.readyCount}'
              ' / ${recipe.ingredients.length}',
              style: const TextStyle(
                fontSize: 10,
                color: success,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInventory(double scale) {
    final ingredients = _recipe!.ingredients;
    final count = max(5, ingredients.length);
    return Row(
      children: List.generate(count, (index) {
        final ingredient = index < ingredients.length
            ? ingredients[index]
            : null;
        final state = ingredient?.state;
        final visible =
            ingredient != null &&
            state != IngredientState.inFridge &&
            state != IngredientState.burned &&
            state != IngredientState.cooking &&
            state != IngredientState.assembled;
        final ready = state == IngredientState.ready;
        final draggable =
            _orderAccepted &&
            ingredient != null &&
            state == IngredientState.prepared &&
            ingredient.requiresCooking;
        final tile = Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFE7DCCB),
            borderRadius: BorderRadius.circular(6 * scale),
            border: ready || draggable
                ? Border.all(color: ready ? success : accent, width: 2 * scale)
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (visible)
                Text(ingredient.emoji, style: TextStyle(fontSize: 28 * scale)),
              if (ready || draggable)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Icon(
                    ready ? Icons.check_circle : Icons.local_fire_department,
                    color: ready ? success : accent,
                    size: 12 * scale,
                  ),
                ),
            ],
          ),
        );
        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.5 * scale),
            child: draggable
                ? Draggable<Ingredient>(
                    data: ingredient,
                    maxSimultaneousDrags: 1,
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    feedback: Material(
                      color: Colors.transparent,
                      child: Transform.translate(
                        offset: Offset(-24 * scale, -24 * scale),
                        child: Container(
                          width: 48 * scale,
                          height: 48 * scale,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            ingredient.emoji,
                            style: TextStyle(fontSize: 32 * scale),
                          ),
                        ),
                      ),
                    ),
                    childWhenDragging: Opacity(opacity: 0.25, child: tile),
                    child: tile,
                  )
                : tile,
          ),
        );
      }),
    );
  }

  Widget _buildBurner(int index, double scale) {
    final x = 283.0 + (index % 2) * 39.0;
    final y = 255.0 + (index ~/ 2) * 65.0;
    const diameter = 38.0;
    return Positioned(
      left: (x - diameter / 2) * scale,
      top: (y - diameter / 2) * scale,
      width: diameter * scale,
      height: diameter * scale,
      child: BurnerWidget(
        index: index,
        controller: _cooking,
        enabled: _orderAccepted,
        onStart: _startCooking,
        onStop: _stopCooking,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    if (_game == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🍽️', style: TextStyle(fontSize: 80)),
              SizedBox(height: 16),
              Text(
                'Открой свой ресторан',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12),
              Text(
                'Добавь любое блюдо в коллекцию, '
                'чтобы открыть свой ресторан.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: AspectRatio(
        aspectRatio: 360 / 560,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = constraints.maxWidth / 360;

            return ClipRect(
              child: Stack(
                children: [
                  Positioned.fill(child: GameWidget(game: _game!)),
                  Positioned(
                    top: 5 * scale,
                    left: 5 * scale,
                    width: 140 * scale,
                    child: _buildOrderPanel(),
                  ),
                  for (int i = 0; i < 4; i++) _buildBurner(i, scale),
                  Positioned(
                    left: 15.5 * scale,
                    right: 19.5 * scale,
                    top: 489 * scale,
                    height: 45 * scale,
                    child: _buildInventory(scale),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
