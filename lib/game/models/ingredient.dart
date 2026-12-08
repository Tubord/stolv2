enum IngredientState {
  inFridge,
  raw,
  prepared,
  cooking,
  ready,
  burned,
  assembled,
}

enum PreparationType { none, cutting, washing, shaping, mixing }

class Ingredient {
  final String id;
  final String name;
  final String emoji;
  final PreparationType preparation;
  final bool requiresCooking;
  final double cookingTime;
  final double readyFrom;
  final double readyUntil;

  IngredientState state;
  int preparationProgress;
  double cookingProgress;

  Ingredient({
    required this.id,
    required this.name,
    required this.emoji,
    this.preparation = PreparationType.none,
    this.requiresCooking = false,
    this.cookingTime = 10,
    this.readyFrom = 0.65,
    this.readyUntil = 0.85,
    this.state = IngredientState.inFridge,
    this.preparationProgress = 0,
    this.cookingProgress = 0,
  });

  int get requiredPreparationTaps {
    switch (preparation) {
      case PreparationType.none:
        return 0;
      case PreparationType.cutting:
        return 5;
      case PreparationType.washing:
        return 3;
      case PreparationType.shaping:
        return 4;
      case PreparationType.mixing:
        return 5;
    }
  }

  String get preparationLabel {
    switch (preparation) {
      case PreparationType.none:
        return 'Не требуется';
      case PreparationType.cutting:
        return 'Нарезать';
      case PreparationType.washing:
        return 'Помыть';
      case PreparationType.shaping:
        return 'Сформировать';
      case PreparationType.mixing:
        return 'Перемешать';
    }
  }

  String get stateLabel {
    switch (state) {
      case IngredientState.inFridge:
        return 'В холодильнике';
      case IngredientState.raw:
        return 'Нужно подготовить';
      case IngredientState.prepared:
        return 'Можно готовить';
      case IngredientState.cooking:
        return 'Готовится';
      case IngredientState.ready:
        return 'Готово';
      case IngredientState.burned:
        return 'Испорчено';
      case IngredientState.assembled:
        return 'В блюде';
    }
  }

  void take() {
    if (state != IngredientState.inFridge && state != IngredientState.burned) {
      return;
    }

    preparationProgress = 0;
    cookingProgress = 0;

    if (preparation == PreparationType.none) {
      state = requiresCooking
          ? IngredientState.prepared
          : IngredientState.ready;
    } else {
      state = IngredientState.raw;
    }
  }

  void prepare() {
    if (state != IngredientState.raw) return;

    preparationProgress++;

    if (preparationProgress >= requiredPreparationTaps) {
      state = requiresCooking
          ? IngredientState.prepared
          : IngredientState.ready;
    }
  }
}
