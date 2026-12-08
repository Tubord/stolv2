import '../models/ingredient.dart';

class Burner {
  Ingredient? ingredient;

  final Stopwatch stopwatch = Stopwatch();

  double initialProgress = 0;

  bool get isEmpty => ingredient == null;

  void clear() {
    stopwatch.stop();
    stopwatch.reset();
    ingredient = null;
    initialProgress = 0;
  }
}

class CookingController {
  final List<Burner> burners = List.generate(4, (_) => Burner());

  bool get isCooking => burners.any((burner) => !burner.isEmpty);

  bool canStart(int index, Ingredient ingredient) {
    return burners[index].isEmpty &&
        ingredient.state == IngredientState.prepared &&
        ingredient.requiresCooking;
  }

  bool start(int index, Ingredient ingredient) {
    if (!canStart(index, ingredient)) {
      return false;
    }

    final burner = burners[index];

    burner.ingredient = ingredient;
    burner.initialProgress = ingredient.cookingProgress;

    ingredient.state = IngredientState.cooking;

    burner.stopwatch
      ..reset()
      ..start();

    return true;
  }

  void _updateProgress(Burner burner) {
    final ingredient = burner.ingredient;

    if (ingredient == null) return;

    final seconds = burner.stopwatch.elapsedMicroseconds / 1000000;

    ingredient.cookingProgress =
        (burner.initialProgress + seconds / ingredient.cookingTime)
            .clamp(0.0, 1.0)
            .toDouble();
  }

  List<Ingredient> update() {
    final burned = <Ingredient>[];

    for (final burner in burners) {
      final ingredient = burner.ingredient;

      if (ingredient == null) continue;

      _updateProgress(burner);

      if (ingredient.cookingProgress > ingredient.readyUntil) {
        ingredient.state = IngredientState.burned;

        burned.add(ingredient);

        burner.clear();
      }
    }

    return burned;
  }

  Ingredient? stop(int index) {
    final burner = burners[index];
    final ingredient = burner.ingredient;

    if (ingredient == null) return null;

    _updateProgress(burner);

    final progress = ingredient.cookingProgress;

    if (progress > ingredient.readyUntil) {
      ingredient.state = IngredientState.burned;
    } else if (progress >= ingredient.readyFrom) {
      ingredient.state = IngredientState.ready;
    } else {
      ingredient.state = IngredientState.prepared;
    }

    burner.clear();

    return ingredient;
  }

  void dispose() {
    for (final burner in burners) {
      burner.clear();
    }
  }
}
