import 'ingredient.dart';
import '../../models/dish.dart';

class Recipe {
  final String id;
  final String name;
  final String emoji;
  final List<Ingredient> ingredients;

  Recipe({
    required this.id,
    required this.name,
    required this.emoji,
    required this.ingredients,
  });

  bool get allIngredientsReady {
    return ingredients.every(
      (ingredient) =>
          ingredient.state == IngredientState.ready ||
          ingredient.state == IngredientState.assembled,
    );
  }

  int get readyCount {
    return ingredients
        .where(
          (ingredient) =>
              ingredient.state == IngredientState.ready ||
              ingredient.state == IngredientState.assembled,
        )
        .length;
  }

  static Ingredient _product(
    String name,
    String emoji, {
    PreparationType preparation = PreparationType.none,
    bool cook = false,
    double time = 10,
  }) {
    return Ingredient(
      id: name.toLowerCase(),
      name: name,
      emoji: emoji,
      preparation: preparation,
      requiresCooking: cook,
      cookingTime: time,
    );
  }

  factory Recipe.fromDish(Dish dish) {
    final List<Ingredient> products;

    switch (dish.id) {
      case 'burger':
        products = [
          _product(
            'Булочка',
            '🍞',
            preparation: PreparationType.cutting,
            cook: true,
            time: 6,
          ),
          _product(
            'Говядина',
            '🥩',
            preparation: PreparationType.shaping,
            cook: true,
            time: 12,
          ),
          _product('Салат', '🥬', preparation: PreparationType.washing),
          _product('Томаты', '🍅', preparation: PreparationType.cutting),
          _product('Соус', '🥫'),
        ];
        break;

      case 'pizza_margherita':
        products = [
          _product(
            'Тесто',
            '🍞',
            preparation: PreparationType.mixing,
            cook: true,
            time: 12,
          ),
          _product('Томаты', '🍅', preparation: PreparationType.cutting),
          _product('Моцарелла', '🧀', preparation: PreparationType.cutting),
          _product('Базилик', '🌿', preparation: PreparationType.washing),
        ];
        break;

      case 'ramen':
        products = [
          _product('Бульон', '🥣', cook: true, time: 8),
          _product('Лапша', '🍜', cook: true, time: 10),
          _product('Яйцо', '🥚', cook: true, time: 8),
          _product(
            'Мясо',
            '🥩',
            preparation: PreparationType.cutting,
            cook: true,
            time: 12,
          ),
          _product('Зелень', '🌿', preparation: PreparationType.cutting),
        ];
        break;

      case 'sushi':
        products = [
          _product(
            'Рис',
            '🍚',
            preparation: PreparationType.washing,
            cook: true,
            time: 12,
          ),
          _product('Рыба', '🐟', preparation: PreparationType.cutting),
          _product('Рисовый уксус', '🍶'),
        ];
        break;

      case 'pasta_carbonara':
        products = [
          _product('Спагетти', '🍝', cook: true, time: 10),
          _product('Яйцо', '🥚', preparation: PreparationType.mixing),
          _product('Сыр', '🧀', preparation: PreparationType.cutting),
          _product(
            'Гуанчале',
            '🥓',
            preparation: PreparationType.cutting,
            cook: true,
            time: 8,
          ),
          _product('Перец', '🧂'),
        ];
        break;

      case 'caesar':
        products = [
          _product('Салат ромэн', '🥬', preparation: PreparationType.washing),
          _product(
            'Сухарики',
            '🍞',
            preparation: PreparationType.cutting,
            cook: true,
            time: 6,
          ),
          _product('Пармезан', '🧀', preparation: PreparationType.cutting),
          _product('Соус', '🥫'),
        ];
        break;

      case 'borscht':
        products = [
          _product(
            'Свёкла',
            '🟣',
            preparation: PreparationType.cutting,
            cook: true,
            time: 10,
          ),
          _product(
            'Капуста',
            '🥬',
            preparation: PreparationType.cutting,
            cook: true,
            time: 8,
          ),
          _product(
            'Картофель',
            '🥔',
            preparation: PreparationType.cutting,
            cook: true,
            time: 12,
          ),
          _product(
            'Морковь',
            '🥕',
            preparation: PreparationType.cutting,
            cook: true,
            time: 8,
          ),
          _product('Бульон', '🥣', cook: true, time: 10),
        ];
        break;

      case 'shawarma':
        products = [
          _product('Лаваш', '🫓', cook: true, time: 6),
          _product(
            'Мясо',
            '🥩',
            preparation: PreparationType.cutting,
            cook: true,
            time: 12,
          ),
          _product('Овощи', '🥗', preparation: PreparationType.cutting),
          _product('Соус', '🥫'),
        ];
        break;

      case 'tacos':
        products = [
          _product('Тортилья', '🫓', cook: true, time: 6),
          _product(
            'Мясо',
            '🥩',
            preparation: PreparationType.cutting,
            cook: true,
            time: 12,
          ),
          _product('Овощи', '🥗', preparation: PreparationType.cutting),
          _product('Соус', '🥫'),
        ];
        break;

      case 'croissant':
        products = [
          _product('Мука', '🌾', preparation: PreparationType.mixing),
          _product('Масло', '🧈', preparation: PreparationType.cutting),
          _product('Молоко', '🥛'),
          _product('Дрожжи', '🟤'),
        ];
        break;

      case 'ice_cream':
        products = [
          _product('Молоко', '🥛'),
          _product('Сливки', '🥛', preparation: PreparationType.mixing),
          _product('Сахар', '🧂'),
        ];
        break;

      case 'cappuccino':
        products = [
          _product('Кофе', '☕', cook: true, time: 8),
          _product(
            'Молоко',
            '🥛',
            preparation: PreparationType.mixing,
            cook: true,
            time: 6,
          ),
        ];
        break;

      default:
        products = dish.ingredients
            .map(
              (name) =>
                  _product(name, '🥣', preparation: PreparationType.mixing),
            )
            .toList();
    }

    return Recipe(
      id: dish.id,
      name: dish.name,
      emoji: dish.emoji,
      ingredients: products,
    );
  }
}
