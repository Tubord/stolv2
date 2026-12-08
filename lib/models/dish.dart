enum DishCategory { main, soup, fastFood, salad, dessert, drink }

extension DishCategoryLabel on DishCategory {
  String get label {
    switch (this) {
      case DishCategory.main:
        return 'Основные блюда';
      case DishCategory.soup:
        return 'Супы';
      case DishCategory.fastFood:
        return 'Фастфуд';
      case DishCategory.salad:
        return 'Салаты';
      case DishCategory.dessert:
        return 'Десерты';
      case DishCategory.drink:
        return 'Напитки';
    }
  }
}

class Dish {
  final String id;
  final String name;
  final String description;
  final String cuisine;
  final String emoji;
  final DishCategory category;
  final List<String> ingredients;

  const Dish({
    required this.id,
    required this.name,
    required this.description,
    required this.cuisine,
    required this.emoji,
    required this.category,
    required this.ingredients,
  });
}
