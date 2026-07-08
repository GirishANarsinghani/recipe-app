import 'package:recipe/features/recipes/domain/entities/recipe.dart';

class RecipeModel extends Recipe {
  const RecipeModel({
    required super.id,
    required super.name,
    required super.ingredients,
    required super.instructions,
    required super.prepTimeMinutes,
    required super.cookTimeMinutes,
    required super.servings,
    required super.difficulty,
    required super.cuisine,
    required super.mealType,
    required super.caloriesPerServing,
    required super.tags,
    required super.image,
    required super.rating,
    required super.reviewCount,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      ingredients: (json['ingredients'] as List? ?? []).cast<String>(),
      instructions: (json['instructions'] as List? ?? []).cast<String>(),
      prepTimeMinutes: (json['prepTimeMinutes'] as num?)?.toInt() ?? 0,
      cookTimeMinutes: (json['cookTimeMinutes'] as num?)?.toInt() ?? 0,
      servings: (json['servings'] as num?)?.toInt() ?? 0,
      difficulty: json['difficulty'] as String? ?? '',
      cuisine: json['cuisine'] as String? ?? 'Other',
      mealType: (json['mealType'] as List? ?? []).cast<String>(),
      caloriesPerServing: (json['caloriesPerServing'] as num?)?.toDouble() ?? 0,
      tags: (json['tags'] as List? ?? []).cast<String>(),
      image: json['image'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'ingredients': ingredients,
        'instructions': instructions,
        'prepTimeMinutes': prepTimeMinutes,
        'cookTimeMinutes': cookTimeMinutes,
        'servings': servings,
        'difficulty': difficulty,
        'cuisine': cuisine,
        'mealType': mealType,
        'caloriesPerServing': caloriesPerServing,
        'tags': tags,
        'image': image,
        'rating': rating,
        'reviewCount': reviewCount,
      };
}
