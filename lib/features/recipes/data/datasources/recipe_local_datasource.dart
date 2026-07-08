import 'package:recipe/core/error/exceptions.dart';
import 'package:recipe/core/storage/hive_service.dart';
import 'package:recipe/features/recipes/data/models/recipe_model.dart';

abstract class RecipeLocalDataSource {
  Future<List<RecipeModel>> getCachedRecipes();

  Future<void> cacheRecipes(List<RecipeModel> recipes);

  bool get hasCache;
}

class RecipeLocalDataSourceImpl implements RecipeLocalDataSource {
  final HiveService hiveService;

  RecipeLocalDataSourceImpl(this.hiveService);

  @override
  Future<List<RecipeModel>> getCachedRecipes() async {
    final cached = hiveService.getCachedRecipes();
    if (cached == null) throw CacheException();
    return cached.map(RecipeModel.fromJson).toList();
  }

  @override
  Future<void> cacheRecipes(List<RecipeModel> recipes) {
    return hiveService.cacheRecipes(recipes.map((r) => r.toJson()).toList());
  }

  @override
  bool get hasCache => hiveService.hasCache;
}
