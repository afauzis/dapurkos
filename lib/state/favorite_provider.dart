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
    return _favorites.any((item) => item.idMeal == idMeal);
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
        for (final item in cloudItems) {
          await _db.insertFavorite(item.copyWith(isSynced: true));
        }
        _favorites = await _db.getFavorites();
        notifyListeners();
      },
      onError: (e) => debugPrint('Firestore stream error: $e'),
    );
  }

  Future<void> loadLocalFavorites() async {
    _isLoading = true;
    notifyListeners();
    try {
      _favorites = await _db.getFavorites();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(RecipeModel recipe) async {
    if (isFavorite(recipe.id)) {
      await removeFavorite(recipe.id);
    } else {
      await addFavorite(FavoriteModel.fromRecipe(recipe));
    }
  }

  Future<void> addFavorite(FavoriteModel favorite) async {
    // 1. Simpan dulu ke SQLite (is_synced = 0)
    final localItem = favorite.copyWith(isSynced: false);
    await _db.insertFavorite(localItem);
    _favorites = await _db.getFavorites();
    notifyListeners();

    // 2. Sinkronkan ke Firestore jika online & sudah login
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
    await _db.updateCatatanModifikasi(idMeal, catatan);
    _favorites = await _db.getFavorites();
    notifyListeners();

    final updated = _favorites.firstWhere(
      (item) => item.idMeal == idMeal,
      orElse: () => FavoriteModel(
        idMeal: idMeal,
        nama: '',
        kategori: '',
        gambar: '',
        catatanModifikasi: catatan,
      ),
    );

    if (_activeUid != null && _activeUid!.isNotEmpty && updated.nama.isNotEmpty) {
      try {
        await _firebase.upsertFavorite(_activeUid!, updated);
        await _db.markFavoriteSynced(idMeal, true);
        _favorites = await _db.getFavorites();
        notifyListeners();
      } catch (e) {
        debugPrint('Sync catatan tertunda (offline): $e');
      }
    }
  }

  Future<void> removeFavorite(String idMeal) async {
    await _db.deleteFavorite(idMeal);
    _favorites = await _db.getFavorites();
    notifyListeners();

    if (_activeUid != null && _activeUid!.isNotEmpty) {
      try {
        await _firebase.deleteFavorite(_activeUid!, idMeal);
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