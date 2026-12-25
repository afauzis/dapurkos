import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/recipe_model.dart';

class ApiException implements Exception {
  final String message;
  final bool isTimeout;
  final bool isEmpty;
  final int? statusCode;

  const ApiException(
    this.message, {
    this.isTimeout = false,
    this.isEmpty = false,
    this.statusCode,
  });

  @override
  String toString() => message;
}

class ApiService {
  static const String _mealDbBaseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  static const String _jsonPlaceholderUrl =
      'https://jsonplaceholder.typicode.com/posts';

  final http.Client _client;
  final Duration _timeout;

  ApiService({
    http.Client? client,
    Duration? timeout,
  })  : _client = client ?? http.Client(),
        _timeout = timeout ?? const Duration(seconds: 15);

  // ==========================================
  // PENCARIAN RESEP BERDASARKAN NAMA
  // ==========================================

  Future<List<RecipeModel>> searchRecipes(String query) async {
    final clean = query.trim();

    if (clean.isEmpty) return [];

    final uri = Uri.parse('$_mealDbBaseUrl/search.php').replace(
      queryParameters: {'s': clean},
    );

    try {
      final data = await _getJsonMap(uri);
      final meals = data['meals'];

      if (meals == null || meals is! List || meals.isEmpty) {
        return [];
      }

      return meals.map<RecipeModel>((item) {
        if (item is! Map) {
          throw const ApiException('Data resep tidak valid.');
        }

        return RecipeModel.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal memproses hasil pencarian: $e');
    }
  }

  // ==========================================
  // MENGAMBIL DAFTAR BAHAN DARI THEMEALDB
  // ==========================================

  Future<List<String>> getIngredients() async {
    final uri = Uri.parse('$_mealDbBaseUrl/list.php').replace(
      queryParameters: {'i': 'list'},
    );

    try {
      final data = await _getJsonMap(uri);
      final meals = data['meals'];

      if (meals == null || meals is! List || meals.isEmpty) {
        return [];
      }

      final ingredients = meals
          .whereType()
          .map(
            (item) => item['strIngredient']?.toString().trim() ?? '',
          )
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList();

      ingredients.sort(
        (a, b) => a.toLowerCase().compareTo(b.toLowerCase()),
      );

      return ingredients;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        'Gagal mengambil daftar bahan makanan: $e',
      );
    }
  }

  // ==========================================
  // PENCARIAN RESEP BERDASARKAN SATU BAHAN
  // ==========================================

  Future<List<RecipeModel>> searchRecipesByIngredient(
    String ingredient,
  ) async {
    final clean = ingredient.trim();

    if (clean.isEmpty) return [];

    // Mengubah nama bahan menjadi format parameter TheMealDB.
    // Contoh: Chicken Breast menjadi chicken_breast.
    final apiIngredient = clean
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '_');

    final uri = Uri.parse('$_mealDbBaseUrl/filter.php').replace(
      queryParameters: {'i': apiIngredient},
    );

    try {
      final data = await _getJsonMap(uri);
      final meals = data['meals'];

      if (meals == null || meals is! List || meals.isEmpty) {
        return [];
      }

      // Mengambil ID resep dari hasil filter TheMealDB.
      final mealIds = meals
          .whereType()
          .map((item) => item['idMeal']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();

      final matchingRecipes = <RecipeModel>[];

      // Mengambil detail resep secara bertahap.
      const batchSize = 5;

      for (var i = 0; i < mealIds.length; i += batchSize) {
        final end = (i + batchSize < mealIds.length)
            ? i + batchSize
            : mealIds.length;

        final batchIds = mealIds.sublist(i, end);

        // Mengambil detail resep secara bersamaan.
        final details = await Future.wait(
          batchIds.map((id) => getRecipeDetail(id)),
        );

        for (final recipe in details) {
          if (recipe == null || recipe.ingredients.isEmpty) continue;

          // Memastikan bahan pilihan benar-benar ada
          // dalam daftar bahan resep dari detail TheMealDB.
          final hasSelectedIngredient = recipe.ingredients.any(
            (recipeIngredient) => _containsIngredient(
              recipeIngredient,
              clean,
            ),
          );

          if (hasSelectedIngredient) {
            matchingRecipes.add(recipe);
          }
        }
      }

      return matchingRecipes;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        'Gagal mencari resep berdasarkan bahan: $e',
      );
    }
  }

  // ==========================================
  // PENCARIAN RESEP BERDASARKAN BEBERAPA BAHAN
  // DIPERTAHANKAN UNTUK KOMPATIBILITAS KODE LAMA
  // ==========================================

  Future<List<RecipeModel>> searchRecipesByIngredients(
    List<String> ingredients,
  ) async {
    final selectedIngredients = ingredients
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList();

    if (selectedIngredients.isEmpty) {
      return [];
    }

    try {
      final ingredientResults = await Future.wait(
        selectedIngredients.map(
          (ingredient) => searchRecipesByIngredient(ingredient),
        ),
      );

      if (ingredientResults.any((result) => result.isEmpty)) {
        return [];
      }

      final matchingIds = ingredientResults.first
          .map((recipe) => recipe.id)
          .where((id) => id.isNotEmpty)
          .toSet();

      for (final results in ingredientResults.skip(1)) {
        final ids = results
            .map((recipe) => recipe.id)
            .where((id) => id.isNotEmpty)
            .toSet();

        matchingIds.retainAll(ids);

        if (matchingIds.isEmpty) {
          return [];
        }
      }

      final detailResults = await Future.wait(
        matchingIds.map((id) => getRecipeDetail(id)),
      );

      final matchedRecipes = <RecipeModel>[];

      for (final recipe in detailResults) {
        if (recipe == null || recipe.ingredients.isEmpty) continue;

        final containsAllIngredients = selectedIngredients.every(
          (selectedIngredient) {
            return recipe.ingredients.any(
              (recipeIngredient) => _containsIngredient(
                recipeIngredient,
                selectedIngredient,
              ),
            );
          },
        );

        if (containsAllIngredients) {
          matchedRecipes.add(recipe);
        }
      }

      return matchedRecipes;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        'Gagal mencari resep berdasarkan semua bahan: $e',
      );
    }
  }

  // ==========================================
  // NORMALISASI NAMA BAHAN (TOLERAN JAMAK & EJAAN)
  // ==========================================

  String _normalizeIngredient(String value) {
    var normalized = value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    normalized = normalized
        .replaceAll('chilies', 'chilli')
        .replaceAll('chilis', 'chilli')
        .replaceAll('chili', 'chilli');

    final words = normalized.split(' ').map((word) {
      if (word.length > 4 && word.endsWith('ies')) {
        return '${word.substring(0, word.length - 3)}y';
      }
      if (word.length > 4 && word.endsWith('oes')) {
        return word.substring(0, word.length - 2);
      }
      if (word.length > 3 && word.endsWith('es')) {
        return word.substring(0, word.length - 2);
      }
      if (word.length > 3 && word.endsWith('s')) {
        return word.substring(0, word.length - 1);
      }
      return word;
    });

    return words.join(' ').trim();
  }

  // ==========================================
  // MEMERIKSA KECOCOKAN NAMA BAHAN
  // ==========================================

  bool _containsIngredient(
    String recipeIngredient,
    String selectedIngredient,
  ) {
    // Menghilangkan takaran bahan.
    // Contoh: Chicken (500g) menjadi Chicken.
    final ingredientName = recipeIngredient.split('(').first.trim();

    final recipeName = _normalizeIngredient(ingredientName);
    final selectedName = _normalizeIngredient(selectedIngredient);

    if (recipeName.isEmpty || selectedName.isEmpty) {
      return false;
    }

    // Cegah false positive umum.
    if (selectedName == 'egg' && recipeName.contains('eggplant')) {
      return false;
    }
    if (selectedName == 'bread' &&
        (recipeName.contains('crumb') || recipeName.contains('gingerbread'))) {
      return false;
    }

    final pattern = RegExp(
      r'(^|\s)' + RegExp.escape(selectedName) + r'(\s|$)',
    );

    return pattern.hasMatch(recipeName);
  }

  // ==========================================
  // FILTER RESEP BERDASARKAN KATEGORI
  // ==========================================

  Future<List<RecipeModel>> filterByCategory(
    String category,
  ) async {
    final clean = category.trim();

    if (clean.isEmpty) return [];

    final uri = Uri.parse('$_mealDbBaseUrl/filter.php').replace(
      queryParameters: {'c': clean},
    );

    try {
      final data = await _getJsonMap(uri);
      final meals = data['meals'];

      if (meals == null || meals is! List || meals.isEmpty) {
        return [];
      }

      return meals.map<RecipeModel>((item) {
        if (item is! Map) {
          throw const ApiException(
            'Data kategori resep tidak valid.',
          );
        }

        final map = Map<String, dynamic>.from(item);

        return RecipeModel(
          id: map['idMeal']?.toString() ?? '',
          name: map['strMeal']?.toString() ?? 'Tanpa Nama',
          category: clean,
          area: '-',
          instructions: '',
          thumbnail: map['strMealThumb']?.toString() ?? '',
          ingredients: const [],
        );
      }).toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        'Gagal memfilter resep berdasarkan kategori: $e',
      );
    }
  }

  // ==========================================
  // DETAIL RESEP
  // ==========================================

  Future<RecipeModel?> getRecipeDetail(String id) async {
    final clean = id.trim();

    if (clean.isEmpty) return null;

    final uri = Uri.parse('$_mealDbBaseUrl/lookup.php').replace(
      queryParameters: {'i': clean},
    );

    try {
      final data = await _getJsonMap(uri);
      final meals = data['meals'];

      if (meals == null || meals is! List || meals.isEmpty) {
        return null;
      }

      final firstMeal = meals.first;

      if (firstMeal is! Map) {
        throw const ApiException(
          'Data detail resep tidak valid.',
        );
      }

      return RecipeModel.fromJson(
        Map<String, dynamic>.from(firstMeal),
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Gagal memuat detail resep: $e');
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
    try {
      final response = await _client
          .post(
            Uri.parse(_jsonPlaceholderUrl),
            headers: const {
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode({
              'recipeId': recipeId,
              'author': author.trim().isEmpty
                  ? 'Mahasiswa Kos'
                  : author.trim(),
              'title': 'Ulasan: $recipeName (Rating $rating/5)',
              'body': comment.trim(),
              'rating': rating,
              'userId': 1,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode != 200 &&
          response.statusCode != 201) {
        throw ApiException(
          'Gagal mengirim ulasan (HTTP ${response.statusCode})',
          statusCode: response.statusCode,
        );
      }

      return true;
    } on TimeoutException {
      throw const ApiException(
        'Waktu habis saat mengirim ulasan. Coba lagi.',
        isTimeout: true,
      );
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet saat mengirim ulasan.',
      );
    } on FormatException {
      throw const ApiException(
        'Format respons ulasan tidak valid.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Kesalahan saat mengirim ulasan: $e');
    }
  }

  // ==========================================
  // FUNGSI UTAMA REQUEST API
  // ==========================================

  Future _getJsonMap(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Gagal memuat resep (HTTP ${response.statusCode})',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const ApiException(
          'Format data API tidak sesuai.',
        );
      }

      return decoded;
    } on TimeoutException {
      throw const ApiException(
        'Koneksi timeout saat memuat data resep.',
        isTimeout: true,
      );
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet. Periksa koneksi kamu.',
      );
    } on FormatException {
      throw const ApiException(
        'Gagal memproses JSON dari server.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Kesalahan jaringan: $e');
    }
  }

  // ==========================================
  // MENUTUP HTTP CLIENT
  // ==========================================

  void dispose() {
    _client.close();
  }
}