enum RecipeSortOption {
  none('Default'),
  ratingHighToLow('Rating (high to low)'),
  nameAToZ('Name (A-Z)'),
  timeLowToHigh('Cooking time (fastest first)');

  final String label;

  const RecipeSortOption(this.label);
}
