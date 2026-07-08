import 'dart:convert';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:recipe/core/constants/storage_constants.dart';

/// Offline cache for recipes. Recipes are stored as a single JSON-encoded
/// string keyed by [StorageConstants.recipesCacheKey] so the raw API
/// response shape can be reused as-is (no code-generated adapters needed).
class HiveService {
  late final Box<String> _recipesBox;
  late final Box<bool> _favoritesBox;
  late final Box<String> _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _recipesBox = await Hive.openBox<String>(StorageConstants.recipesBox);
    _favoritesBox = await Hive.openBox<bool>(StorageConstants.favoritesBox);
    _settingsBox = await Hive.openBox<String>(StorageConstants.settingsBox);
  }

  // --- Favorites ---

  Set<int> getFavoriteIds() =>
      _favoritesBox.keys.map((k) => int.parse(k as String)).toSet();

  bool isFavorite(int recipeId) => _favoritesBox.get(recipeId.toString()) ?? false;

  Future<void> toggleFavorite(int recipeId) async {
    final key = recipeId.toString();
    if (_favoritesBox.containsKey(key)) {
      await _favoritesBox.delete(key);
    } else {
      await _favoritesBox.put(key, true);
    }
  }

  // --- Settings (theme) ---

  String? getThemeMode() => _settingsBox.get(StorageConstants.themeModeKey);

  Future<void> saveThemeMode(String mode) => _settingsBox.put(StorageConstants.themeModeKey, mode);

  Future<void> cacheRecipes(List<Map<String, dynamic>> recipes) async {
    await _recipesBox.put(StorageConstants.recipesCacheKey, jsonEncode(recipes));
    await _recipesBox.put(
      StorageConstants.recipesCachedAtKey,
      DateTime.now().toIso8601String(),
    );
  }

  List<Map<String, dynamic>>? getCachedRecipes() {
    final raw = _recipesBox.get(StorageConstants.recipesCacheKey);
    if (raw == null) return null;
    final decoded = jsonDecode(raw) as List;
    return decoded.cast<Map<String, dynamic>>();
  }

  DateTime? getCachedAt() {
    final raw = _recipesBox.get(StorageConstants.recipesCachedAtKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  bool get hasCache => _recipesBox.containsKey(StorageConstants.recipesCacheKey);

  Future<void> clear() => _recipesBox.clear();
}
