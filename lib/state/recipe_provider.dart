import 'package:flutter/foundation.dart';

import '../models/recipe_model.dart';
import '../services/api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';

enum RecipeStatus { initial, loading, loaded, empty, error, timeout }

class RecipeProvider extends ChangeNotifier {
  final ApiService _apiService;
  final FirebaseService _firebaseService;

  RecipeProvider(
    this._apiService, {
    FirebaseService? firebaseService,
  }) : _firebaseService = firebaseService ?? FirebaseService();

  RecipeStatus status = RecipeStatus.initial;
  List<RecipeModel> recipes = [];
  RecipeModel? selectedRecipe;
  String lastQuery = '';
  String? errorMessage;

  bool isSubmittingReview = false;
  String? reviewMessage;
  bool reviewSuccess = false;

  // ==========================================
  // DAFTAR BAHAN DARI THEMEALDB
  // ==========================================

  List<String> ingredients = [];

  bool isLoadingIngredients = false;
  String? ingredientErrorMessage;

  int _ingredientRequestId = 0;

  Future<void> loadIngredients() async {
    // Jika daftar bahan sudah tersedia, tidak perlu
    // mengambilnya kembali setiap kali halaman dibuka.
    if (ingredients.isNotEmpty) return;

    final requestId = ++_ingredientRequestId;

    isLoadingIngredients = true;
    ingredientErrorMessage = null;
    notifyListeners();

    try {
      final results = await _apiService.getIngredients();

      if (requestId != _ingredientRequestId) return;

      ingredients = results;
    } on ApiException catch (e) {
      if (requestId != _ingredientRequestId) return;

      ingredientErrorMessage = e.message;
    } catch (e) {
      if (requestId != _ingredientRequestId) return;

      ingredientErrorMessage =
          'Terjadi kesalahan saat mengambil daftar bahan.';

      debugPrint('Load ingredients error: $e');
    } finally {
      if (requestId == _ingredientRequestId) {
        isLoadingIngredients = false;
        notifyListeners();
      }
    }
  }

  // ==========================================
  // PENCARIAN RESEP BERDASARKAN NAMA
  // ==========================================

  Future<void> search(String query) async {
    final clean = query.trim();

    if (clean.isEmpty) {
      _requestId++;
      recipes = [];
      lastQuery = '';
      errorMessage = null;
      status = RecipeStatus.initial;
      notifyListeners();
      return;
    }

    final requestId = ++_requestId;

    lastQuery = clean;
    status = RecipeStatus.loading;
    errorMessage = null;
    recipes = [];
    notifyListeners();

    try {
      final results = await _apiService.searchRecipes(clean);

      if (requestId != _requestId) return;

      recipes = results;
      status = results.isEmpty
          ? RecipeStatus.empty
          : RecipeStatus.loaded;
    } on ApiException catch (e) {
      if (requestId != _requestId) return;

      errorMessage = e.message;
      status = e.isTimeout
          ? RecipeStatus.timeout
          : RecipeStatus.error;
    } catch (e) {
      if (requestId != _requestId) return;

      errorMessage = 'Terjadi kesalahan saat mencari resep.';
      status = RecipeStatus.error;

      debugPrint('Search error: $e');
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  // ==========================================
  // PENCARIAN BERDASARKAN SATU BAHAN
  // ==========================================

  Future<void> searchByIngredient(String ingredient) async {
    final clean = ingredient.trim();

    if (clean.isEmpty) {
      _requestId++;
      recipes = [];
      lastQuery = '';
      errorMessage = null;
      status = RecipeStatus.initial;
      notifyListeners();
      return;
    }

    final requestId = ++_requestId;

    lastQuery = clean;
    status = RecipeStatus.loading;
    errorMessage = null;
    recipes = [];
    notifyListeners();

    try {
      final results =
          await _apiService.searchRecipesByIngredient(clean);

      if (requestId != _requestId) return;

      recipes = results;
      status = results.isEmpty
          ? RecipeStatus.empty
          : RecipeStatus.loaded;
    } on ApiException catch (e) {
      if (requestId != _requestId) return;

      errorMessage = e.message;
      status = e.isTimeout
          ? RecipeStatus.timeout
          : RecipeStatus.error;
    } catch (e) {
      if (requestId != _requestId) return;

      errorMessage = 'Terjadi kesalahan saat mencari bahan.';
      status = RecipeStatus.error;

      debugPrint('Ingredient search error: $e');
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  // ==========================================
  // PREVIEW DASHBOARD (TANPA MENIMPA STATE UTAMA)
  // ==========================================

  Future<List<RecipeModel>> searchRecipesForPreview(String ingredient) async {
    final clean = ingredient.trim();
    if (clean.isEmpty) return const [];

    try {
      return await _apiService.searchRecipesByIngredient(clean);
    } catch (e) {
      debugPrint('Preview recipes error: $e');
      return const [];
    }
  }

  // ==========================================
  // PENCARIAN BERDASARKAN BEBERAPA BAHAN
  // DIPERTAHANKAN UNTUK KODE LAMA
  // ==========================================

  Future<void> searchByIngredients(
    List<String> ingredients,
  ) async {
    final cleanIngredients = ingredients
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList();

    if (cleanIngredients.isEmpty) {
      _requestId++;
      recipes = [];
      lastQuery = '';
      errorMessage = null;
      status = RecipeStatus.initial;
      notifyListeners();
      return;
    }

    final requestId = ++_requestId;

    lastQuery = cleanIngredients.join(', ');
    status = RecipeStatus.loading;
    errorMessage = null;
    recipes = [];
    notifyListeners();

    try {
      final results = await _apiService.searchRecipesByIngredients(
        cleanIngredients,
      );

      if (requestId != _requestId) return;

      recipes = results;

      status = results.isEmpty
          ? RecipeStatus.empty
          : RecipeStatus.loaded;
    } on ApiException catch (e) {
      if (requestId != _requestId) return;

      errorMessage = e.message;

      status = e.isTimeout
          ? RecipeStatus.timeout
          : RecipeStatus.error;
    } catch (e) {
      if (requestId != _requestId) return;

      errorMessage = 'Terjadi kesalahan saat mencari resep '
          'berdasarkan beberapa bahan.';

      status = RecipeStatus.error;

      debugPrint('Multiple ingredient search error: $e');
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  // ==========================================
  // FILTER BERDASARKAN KATEGORI
  // ==========================================

  Future<void> filterByCategory(String category) async {
    final clean = category.trim();

    if (clean.isEmpty) {
      _requestId++;
      recipes = [];
      lastQuery = '';
      errorMessage = null;
      status = RecipeStatus.initial;
      notifyListeners();
      return;
    }

    final requestId = ++_requestId;

    lastQuery = clean;
    status = RecipeStatus.loading;
    errorMessage = null;
    recipes = [];
    notifyListeners();

    try {
      final results = await _apiService.filterByCategory(clean);

      if (requestId != _requestId) return;

      recipes = results;
      status = results.isEmpty
          ? RecipeStatus.empty
          : RecipeStatus.loaded;
    } on ApiException catch (e) {
      if (requestId != _requestId) return;

      errorMessage = e.message;
      status = e.isTimeout
          ? RecipeStatus.timeout
          : RecipeStatus.error;
    } catch (e) {
      if (requestId != _requestId) return;

      errorMessage = 'Terjadi kesalahan saat memfilter resep.';
      status = RecipeStatus.error;

      debugPrint('Category filter error: $e');
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  // ==========================================
  // DETAIL RESEP
  // ==========================================

  Future<RecipeModel?> loadDetail(
    String id, {
    RecipeModel? fallback,
  }) async {
    final requestId = ++_requestId;

    selectedRecipe = fallback;

    status = RecipeStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final detail = await _apiService.getRecipeDetail(id);

      if (requestId != _requestId) return selectedRecipe;

      if (detail == null) {
        if (fallback != null) {
          selectedRecipe = fallback;
          status = RecipeStatus.loaded;
        } else {
          selectedRecipe = null;
          status = RecipeStatus.empty;
        }

        return selectedRecipe;
      }

      selectedRecipe = detail;
      status = RecipeStatus.loaded;

      return detail;
    } on ApiException catch (e) {
      if (requestId != _requestId) return selectedRecipe;

      errorMessage = e.message;
      status = e.isTimeout
          ? RecipeStatus.timeout
          : RecipeStatus.error;

      return selectedRecipe;
    } catch (e) {
      if (requestId != _requestId) return selectedRecipe;

      errorMessage = 'Terjadi kesalahan saat memuat detail resep.';
      status = RecipeStatus.error;

      debugPrint('Detail error: $e');

      return selectedRecipe;
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  // ==========================================
  // CACHE
  // ==========================================

  void hydrateFromCache(List<RecipeModel> cachedRecipes) {
    if (recipes.isEmpty && cachedRecipes.isNotEmpty) {
      _requestId++;
      recipes = cachedRecipes;
      status = RecipeStatus.loaded;
      errorMessage = null;
      notifyListeners();
    }
  }

  // ==========================================
  // KIRIM ULASAN
  // ==========================================

  Future<bool> submitReview({
    required String recipeId,
    required String recipeName,
    required String comment,
    required int rating,
    String author = 'Mahasiswa Kos',
  }) async {
    isSubmittingReview = true;
    reviewMessage = null;
    reviewSuccess = false;
    notifyListeners();

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        reviewSuccess = false;
        reviewMessage = 'Silakan login terlebih dahulu untuk mengirim ulasan.';
        return false;
      }

      final displayAuthor = (user.displayName != null &&
              user.displayName!.trim().isNotEmpty)
          ? user.displayName!.trim()
          : author;

      await _firebaseService.addReview(
        recipeId: recipeId,
        recipeName: recipeName,
        author: displayAuthor,
        rating: rating,
        comment: comment.trim(),
        userId: user.uid,
      );

      reviewSuccess = true;
      reviewMessage = 'Ulasan berhasil dikirim.';
      return true;
    } catch (e) {
      reviewSuccess = false;
      reviewMessage = 'Terjadi kesalahan saat mengirim ulasan.';
      debugPrint('Review error: $e');
      return false;
    } finally {
      isSubmittingReview = false;
      notifyListeners();
    }
  }

  // ==========================================
  // RESET PESAN ULASAN
  // ==========================================

  void clearReviewMessage() {
    reviewMessage = null;
    reviewSuccess = false;
    notifyListeners();
  }

  // Mencegah hasil request lama menimpa hasil terbaru.
  int _requestId = 0;
}