import 'package:flutter/foundation.dart';

import '../models/recipe_modification.dart';
import '../models/recipe_model.dart';
import '../storage/recipe_local_db.dart';

typedef FavoriteSyncCallback = Future<void> Function(
  RecipeModel recipe, {
  required bool isFavorite,
});

typedef ModificationSyncCallback = Future<void> Function(
  RecipeModification modification,
);

class RecipeLibraryProvider extends ChangeNotifier {
  final RecipeLocalDb _db;
  final FavoriteSyncCallback? onSyncFavorite;
  final ModificationSyncCallback? onSyncModification;

  RecipeLibraryProvider({
    RecipeLocalDb? db,
    this.onSyncFavorite,
    this.onSyncModification,
  }) : _db = db ?? RecipeLocalDb.instance;

  List<RecipeModel> _favorites = [];
  Map<String, RecipeModification> _modifications = {};
  bool _initialized = false;

  List<RecipeModel> get favorites => List.unmodifiable(_favorites);
  Map<String, RecipeModification> get modifications =>
      Map.unmodifiable(_modifications);
  bool get isInitialized => _initialized;

  Future<void> loadLocalData() async {
    _favorites = await _db.getFavorites();
    _modifications = await _db.getModificationsMap();
    _initialized = true;
    notifyListeners();
  }

  bool isFavorite(String recipeId) {
    return _favorites.any((item) => item.id == recipeId);
  }

  Future<bool> toggleFavorite(RecipeModel recipe) async {
    final currentlyFav = isFavorite(recipe.id);
    final nextFav = !currentlyFav;

    if (nextFav) {
      await _db.upsertFavorite(recipe, isSynced: false);
      _favorites = [
        recipe,
        ..._favorites.where((item) => item.id != recipe.id),
      ];
    } else {
      await _db.deleteFavorite(recipe.id);
      _favorites = _favorites.where((item) => item.id != recipe.id).toList();
    }
    notifyListeners();

    if (onSyncFavorite != null) {
      try {
        await onSyncFavorite!(recipe, isFavorite: nextFav);
        if (nextFav) {
          await _db.markFavoriteSynced(recipe.id);
        }
      } catch (_) {
        // Tetap aman secara offline; data lokal sudah tersimpan.
      }
    }

    return nextFav;
  }

  String modificationNote(String recipeId) {
    return _modifications[recipeId]?.note ?? '';
  }

  RecipeModification? modificationOf(String recipeId) {
    return _modifications[recipeId];
  }

  Future<void> saveModification(RecipeModel recipe, String rawNote) async {
    final trimmed = rawNote.trim();

    if (trimmed.isEmpty) {
      await _db.deleteModification(recipe.id);
      _modifications = Map.of(_modifications)..remove(recipe.id);
      notifyListeners();
      return;
    }

    final mod = RecipeModification(
      recipeId: recipe.id,
      recipeName: recipe.name,
      note: trimmed,
      updatedAt: DateTime.now(),
      isSynced: false,
    );

    await _db.upsertModification(mod);
    _modifications = Map.of(_modifications)..[recipe.id] = mod;
    notifyListeners();

    if (onSyncModification != null) {
      try {
        await onSyncModification!(mod);
        final synced = mod.copyWith(isSynced: true);
        await _db.upsertModification(synced);
        _modifications = Map.of(_modifications)..[recipe.id] = synced;
        notifyListeners();
      } catch (_) {
        // Tetap tersimpan lokal (isSynced: false) untuk disinkronkan nanti.
      }
    }
  }
}