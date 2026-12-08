import 'package:material_ui/material_ui.dart';

import '../models/dish.dart';
import '../data/dish_catalog.dart';
import '../services/collection_service.dart';

class DishesScreen extends StatefulWidget {
  const DishesScreen({super.key});

  @override
  State<DishesScreen> createState() => _DishesScreenState();
}

class _DishesScreenState extends State<DishesScreen> {
  final CollectionService _service = CollectionService();

  Set<String> _collected = {};

  String _search = '';
  DishCategory? _category;

  bool _onlyCollected = false;
  bool _loading = true;
  bool _saving = false;

  String? _error;

  static const accent = Color(0xFFC4492A);
  static const surface = Color(0xFFFFFAF3);
  static const success = Color(0xFF3E5340);
  static const foreground = Color(0xFF241C16);

  @override
  void initState() {
    super.initState();
    _loadCollection();
  }

  Future<void> _loadCollection() async {
    try {
      final result = await _service.loadCollection();

      if (!mounted) return;

      setState(() {
        _collected = result;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = 'Не удалось загрузить коллекцию';
      });
    }
  }

  Future<bool> _collectDish(Dish dish) async {
    if (_saving || _collected.contains(dish.id)) {
      return false;
    }

    setState(() {
      _saving = true;
    });

    final updated = {..._collected, dish.id};

    try {
      await _service.saveCollection(updated);

      if (!mounted) return false;

      setState(() {
        _collected = updated;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${dish.name} добавлено в коллекцию!')),
      );

      return true;
    } catch (error) {
      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось сохранить блюдо')),
      );

      return false;
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  List<Dish> get _filteredDishes {
    return dishCatalog.where((dish) {
      final matchesSearch = dish.name.toLowerCase().contains(
        _search.toLowerCase().trim(),
      );

      final matchesCategory = _category == null || dish.category == _category;

      final matchesCollection = !_onlyCollected || _collected.contains(dish.id);

      return matchesSearch && matchesCategory && matchesCollection;
    }).toList();
  }

  int get _collectionCount {
    return dishCatalog.where((dish) => _collected.contains(dish.id)).length;
  }

  void _showDish(Dish dish) {
    final unlocked = _collected.contains(dish.id);

    showModalBottomSheet(
      context: context,
      backgroundColor: surface,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(dish.emoji, style: const TextStyle(fontSize: 85)),
                ),
                const SizedBox(height: 16),
                Text(
                  dish.name,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${dish.cuisine} кухня',
                  style: const TextStyle(color: accent),
                ),
                const SizedBox(height: 16),
                Text(dish.description),
                const SizedBox(height: 20),
                const Text(
                  'Ингредиенты',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: dish.ingredients
                      .map((ingredient) => Chip(label: Text(ingredient)))
                      .toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: unlocked ? success : accent,
                    ),
                    onPressed: unlocked || _saving
                        ? null
                        : () async {
                            final saved = await _collectDish(dish);

                            if (saved && sheetContext.mounted) {
                              Navigator.pop(sheetContext);
                            }
                          },
                    icon: Icon(unlocked ? Icons.check_circle : Icons.add),
                    label: Text(unlocked ? 'Уже в коллекции' : 'Я попробовал!'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDishCard(Dish dish) {
    final unlocked = _collected.contains(dish.id);

    return Card(
      color: surface,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showDish(dish),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    unlocked ? Icons.check_circle : Icons.lock_outline,
                    color: unlocked ? success : Colors.grey,
                    size: 20,
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: Opacity(
                    opacity: unlocked ? 1 : 0.45,
                    child: Text(
                      dish.emoji,
                      style: const TextStyle(fontSize: 52),
                    ),
                  ),
                ),
              ),
              Text(
                dish.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: foreground,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dish.cuisine,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            TextButton(
              onPressed: _loadCollection,
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    final dishes = _filteredDishes;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Коллекция блюд',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: foreground,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                color: surface,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(child: Text('Открыто блюд')),
                          Text(
                            '$_collectionCount / ${dishCatalog.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _collectionCount / dishCatalog.length,
                        color: accent,
                        backgroundColor: const Color(0xFFE7DCCB),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                onChanged: (value) {
                  setState(() {
                    _search = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Найти блюдо',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Все'),
                      selected: _category == null,
                      onSelected: (_) {
                        setState(() {
                          _category = null;
                        });
                      },
                    ),
                    ...DishCategory.values.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          label: Text(category.label),
                          selected: _category == category,
                          onSelected: (_) {
                            setState(() {
                              _category = category;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  FilterChip(
                    label: const Text('Только открытые'),
                    selected: _onlyCollected,
                    onSelected: (value) {
                      setState(() {
                        _onlyCollected = value;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: dishes.isEmpty
              ? const Center(child: Text('Блюда не найдены'))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: dishes.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.9,
                  ),
                  itemBuilder: (context, index) {
                    return _buildDishCard(dishes[index]);
                  },
                ),
        ),
      ],
    );
  }
}
