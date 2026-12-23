import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/recipe_model.dart';
import '../services/api_service.dart';

class RecipeProvider extends ChangeNotifier {
  final ApiService _apiService;

  RecipeProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  List<RecipeModel> _recipes = [];
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSubmittingReview = false;

  List<RecipeModel> get recipes => _recipes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => !_isLoading && _errorMessage == null && _recipes.isEmpty;
  bool get isSubmittingReview => _isSubmittingReview;

  Future<void> fetchRecipes(String query) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _recipes = await _apiService.searchRecipes(query);
    } on TimeoutException {
      _errorMessage = 'Koneksi timeout. Periksa jaringan internetmu.';
      _recipes = [];
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      _recipes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendReview({
    required String recipeId,
    required String recipeName,
    required String comment,
    required int rating,
  }) async {
    _isSubmittingReview = true;
    notifyListeners();

    try {
      return await _apiService.submitReview(
        recipeId: recipeId,
        recipeName: recipeName,
        comment: comment,
        rating: rating,
      );
    } catch (_) {
      return false;
    } finally {
      _isSubmittingReview = false;
      notifyListeners();
    }
  }
}