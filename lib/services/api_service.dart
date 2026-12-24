
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/recipe_model.dart';

class ApiService {
  static const String _mealDbBaseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  static const String _jsonPlaceholderUrl =
      'https://jsonplaceholder.typicode.com/posts';

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  // ==========================================
  // GET: CARI RESEP BERDASARKAN NAMA
  // Contoh: egg, chicken, rice
  // ==========================================

  Future<List<RecipeModel>> searchRecipes(String query) async {
    final uri = Uri.parse(
      '$_mealDbBaseUrl/search.php',
    ).replace(
      queryParameters: {'s': query},
    );

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat resep (HTTP ${response.statusCode})',
      );
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic>? meals = data['meals'];

    if (meals == null || meals.isEmpty) {
      return [];
    }

    return meals
        .map(
          (item) => RecipeModel.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  // ==========================================
  // GET: CARI RESEP BERDASARKAN BAHAN
  // Contoh: egg, chicken, potato
  // ==========================================

  Future<List<RecipeModel>> searchRecipesByIngredient(
    String ingredient,
  ) async {
    final uri = Uri.parse(
      '$_mealDbBaseUrl/filter.php',
    ).replace(
      queryParameters: {'i': ingredient},
    );

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mencari resep berdasarkan bahan '
        '(HTTP ${response.statusCode})',
      );
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic>? meals = data['meals'];

    if (meals == null || meals.isEmpty) {
      return [];
    }

    return meals.map((item) {
      return RecipeModel(
        id: item['idMeal']?.toString() ?? '',
        name: item['strMeal']?.toString() ?? 'Tanpa Nama',
        category: '-',
        area: '-',
        instructions: '',
        thumbnail: item['strMealThumb']?.toString() ?? '',
        ingredients: [],
      );
    }).toList();
  }

  // ==========================================
  // GET: AMBIL DETAIL RESEP BERDASARKAN ID
  // ==========================================

  Future<RecipeModel?> getRecipeDetail(String id) async {
    final uri = Uri.parse(
      '$_mealDbBaseUrl/lookup.php',
    ).replace(
      queryParameters: {'i': id},
    );

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat detail resep (HTTP ${response.statusCode})',
      );
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic>? meals = data['meals'];

    if (meals == null || meals.isEmpty) {
      return null;
    }

    return RecipeModel.fromJson(
      meals.first as Map<String, dynamic>,
    );
  }

  // ==========================================
  // POST: SIMULASI KIRIM ULASAN RESEP
  // Menggunakan JSONPlaceholder
  // ==========================================

  Future<bool> submitReview({
    required String recipeId,
    required String recipeName,
    required String comment,
    required int rating,
  }) async {
    final uri = Uri.parse(_jsonPlaceholderUrl);

    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
          },
          body: jsonEncode({
            'recipeId': recipeId,
            'title': 'Ulasan: $recipeName (Rating $rating/5)',
            'body': comment,
            'userId': 1,
          }),
        )
        .timeout(const Duration(seconds: 10));

    return response.statusCode == 201 ||
        response.statusCode == 200;
  }

  // ==========================================
  // MENUTUP HTTP CLIENT
  // ==========================================

  void dispose() {
    _client.close();
  }
}
