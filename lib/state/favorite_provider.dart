import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/favorite_model.dart';
import '../models/recipe_model.dart';
import '../services/firebase_service.dart';
import '../storage/database_helper.dart';

class FavoriteProvider extends ChangeNotifier {
  final DatabaseHelper _db;
  final FirebaseService _firebase;

  FavoriteProvider({
    DatabaseHelper? db,
    FirebaseService? firebase,
  })  : _db = db ?? DatabaseHelper.instance,
        _firebase = firebase ?? FirebaseService();

  List<FavoriteModel> _favorites = [];
  bool _isLoading = false;
  String? _activeUid;
  StreamSubscription<List<FavoriteModel>>? _favoritesSub;

  List<FavoriteModel> get favorites => _favorites;
  bool get isLoading => _isLoading;

  bool isFavorite(String idMeal) {
    final target = idMeal.trim();
    if (target.isEmpty) return false;
    return _favorites.any((item) => item.idMeal.trim() == target);
  }

  FavoriteModel? findById(String idMeal) {
    final target = idMeal.trim();
    if (target.isEmpty) return null;
    for (final item in _favorites) {
      if (item.idMeal.trim() == target) return item;
    }
    return null;
  }

  FavoriteModel _mergeFavorite(FavoriteModel? existing, FavoriteModel incoming) {
    if (existing == null) return incoming;

    final mergedIngredients = incoming.ingredients.isNotEmpty
        ? incoming.ingredients
        : existing.ingredients;

    return incoming.copyWith(
      nama: incoming.nama.trim().isNotEmpty ? incoming.nama : existing.nama,
      kategori: incoming.kategori.trim().isNotEmpty
          ? incoming.kategori
          : existing.kategori,
      area: incoming.area.trim().isNotEmpty ? incoming.area : existing.area,
      instructions: incoming.instructions.trim().isNotEmpty
          ? incoming.instructions
          : existing.instructions,
      ingredients: mergedIngredients,
      gambar:
          incoming.gambar.trim().isNotEmpty ? incoming.gambar : existing.gambar,
      catatanModifikasi: incoming.catatanModifikasi.trim().isNotEmpty
          ? incoming.catatanModifikasi
          : existing.catatanModifikasi,
      isSynced: incoming.isSynced || existing.isSynced,
    );
  }

  /// Muat favorit dari SQLite dulu (offline-first), lalu dengarkan Firestore
  Future<void> bindUser(String? uid) async {
    if (_activeUid == uid && _favoritesSub != null) return;
    _activeUid = uid;
    await _favoritesSub?.cancel();
    _favoritesSub = null;

    await loadLocalFavorites();

    if (uid == null || uid.isEmpty) return;

    _favoritesSub = _firebase.streamFavorites(uid).listen(
      (cloudItems) async {
        try {
          final currentById = {
            for (final item in _favorites) item.idMeal.trim(): item,
          };

          for (final item in cloudItems) {
            final key = item.idMeal.trim();
            if (key.isEmpty) continue;
            final merged = _mergeFavorite(
              currentById[key],
              item.copyWith(idMeal: key, isSynced: true),
            );
            await _db.insertFavorite(merged);
          }
          _favorites = await _db.getFavorites();
          notifyListeners();
        } catch (e, st) {
          debugPrint('Gagal sinkron stream Firestore ke SQLite: $e\n$st');
        }
      },
      onError: (e) => debugPrint('Firestore stream error: $e'),
    );
  }

  Future<void> loadLocalFavorites() async {
    _isLoading = true;
    notifyListeners();
    try {
      _favorites = await _db.getFavorites();
    } catch (e, st) {
      debugPrint('Gagal loadLocalFavorites: $e\n$st');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(RecipeModel recipe) async {
    final id = recipe.id.trim();
    if (id.isEmpty) {
      throw ArgumentError('recipe.id kosong');
    }
    if (isFavorite(id)) {
      await removeFavorite(id);
    } else {
      final existing = findById(id);
      await addFavorite(
        FavoriteModel.fromRecipe(
          recipe,
          catatanModifikasi: existing?.catatanModifikasi ?? '',
        ),
      );
    }
  }

  Future<void> addFavorite(FavoriteModel favorite) async {
    final id = favorite.idMeal.trim();
    final existing = findById(id);
    final localItem = _mergeFavorite(
      existing,
      favorite.copyWith(idMeal: id, isSynced: false),
    );

    try {
      await _db.insertFavorite(localItem);
      _favorites = await _db.getFavorites();
      notifyListeners();
    } catch (e, st) {
      debugPrint('SQLite insertFavorite gagal (${localItem.idMeal}): $e\n$st');
      rethrow;
    }

    if (_activeUid != null && _activeUid!.isNotEmpty) {
      try {
        await _firebase.upsertFavorite(_activeUid!, localItem);
        await _db.markFavoriteSynced(localItem.idMeal, true);
        _favorites = await _db.getFavorites();
        notifyListeners();
      } catch (e) {
        debugPrint('Sync tambah favorit tertunda (offline): $e');
      }
    }
  }

  Future<void> updateCatatan(String idMeal, String catatan) async {
    final id = idMeal.trim();
    await _db.updateCatatanModifikasi(id, catatan);
    _favorites = await _db.getFavorites();
    notifyListeners();

    final updated = findById(id);
    if (_activeUid != null &&
        _activeUid!.isNotEmpty &&
        updated != null &&
        updated.nama.isNotEmpty) {
      try {
        await _firebase.upsertFavorite(_activeUid!, updated);
        await _db.markFavoriteSynced(id, true);
        _favorites = await _db.getFavorites();
        notifyListeners();
      } catch (e) {
        debugPrint('Sync catatan tertunda (offline): $e');
      }
    }
  }

  Future<void> removeFavorite(String idMeal) async {
    final id = idMeal.trim();
    try {
      await _db.deleteFavorite(id);
      _favorites = await _db.getFavorites();
      notifyListeners();
    } catch (e, st) {
      debugPrint('SQLite deleteFavorite gagal ($id): $e\n$st');
      rethrow;
    }

    if (_activeUid != null && _activeUid!.isNotEmpty) {
      try {
        await _firebase.deleteFavorite(_activeUid!, id);
      } catch (e) {
        debugPrint('Sync hapus favorit tertunda (offline): $e');
      }
    }
  }

  @override
  void dispose() {
    _favoritesSub?.cancel();
    super.dispose();
  }
}