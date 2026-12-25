import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'recipe_model.dart';

class FavoriteModel {
  final String idMeal;
  final String nama;
  final String kategori;
  final String area;
  final String instructions;
  final List<String> ingredients;
  final String gambar;
  final String catatanModifikasi;
  final bool isSynced;

  const FavoriteModel({
    required this.idMeal,
    required this.nama,
    required this.kategori,
    this.area = '',
    this.instructions = '',
    this.ingredients = const [],
    required this.gambar,
    this.catatanModifikasi = '',
    this.isSynced = false,
  });

  RecipeModel toRecipeModel() {
    return RecipeModel(
      id: idMeal,
      name: nama,
      category: kategori,
      area: area,
      instructions: instructions,
      thumbnail: gambar,
      ingredients: List<String>.from(ingredients),
    );
  }

  factory FavoriteModel.fromRecipe(
    RecipeModel recipe, {
    String catatanModifikasi = '',
    bool isSynced = false,
  }) {
    return FavoriteModel(
      idMeal: recipe.id,
      nama: recipe.name,
      kategori: recipe.category,
      area: recipe.area,
      instructions: recipe.instructions,
      ingredients: List<String>.from(recipe.ingredients),
      gambar: recipe.thumbnail,
      catatanModifikasi: catatanModifikasi,
      isSynced: isSynced,
    );
  }

  FavoriteModel copyWith({
    String? idMeal,
    String? nama,
    String? kategori,
    String? area,
    String? instructions,
    List<String>? ingredients,
    String? gambar,
    String? catatanModifikasi,
    bool? isSynced,
  }) {
    return FavoriteModel(
      idMeal: idMeal ?? this.idMeal,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      area: area ?? this.area,
      instructions: instructions ?? this.instructions,
      ingredients: ingredients ?? this.ingredients,
      gambar: gambar ?? this.gambar,
      catatanModifikasi: catatanModifikasi ?? this.catatanModifikasi,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  static List<String> _decodeIngredients(dynamic raw) {
    if (raw == null) return const [];
    if (raw is List) {
      return raw
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList();
        }
      } catch (_) {
        return raw
            .split(RegExp(r'\n+|,'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    }
    return const [];
  }

  Map<String, dynamic> toMap() {
    return {
      'id_meal': idMeal,
      'nama': nama,
      'kategori': kategori,
      'area': area,
      'instructions': instructions,
      'ingredients_json': jsonEncode(ingredients),
      'gambar': gambar,
      'catatan_modifikasi': catatanModifikasi,
      'is_synced': isSynced ? 1 : 0,
    };
  }

  factory FavoriteModel.fromMap(Map<String, dynamic> map) {
    return FavoriteModel(
      idMeal: map['id_meal'] as String? ?? '',
      nama: map['nama'] as String? ?? '',
      kategori: map['kategori'] as String? ?? '',
      area: map['area'] as String? ?? '',
      instructions: map['instructions'] as String? ?? '',
      ingredients: _decodeIngredients(
        map['ingredients_json'] ?? map['ingredients'],
      ),
      gambar: map['gambar'] as String? ?? '',
      catatanModifikasi: map['catatan_modifikasi'] as String? ?? '',
      isSynced: (map['is_synced'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'idMeal': idMeal,
      'nama': nama,
      'kategori': kategori,
      'area': area,
      'instructions': instructions,
      'ingredients': ingredients,
      'gambar': gambar,
      'catatanModifikasi': catatanModifikasi,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory FavoriteModel.fromFirestore(
    Map<String, dynamic> data, {
    String? docId,
  }) {
    return FavoriteModel(
      idMeal: data['idMeal'] as String? ?? docId ?? '',
      nama: data['nama'] as String? ?? '',
      kategori: data['kategori'] as String? ?? '',
      area: data['area'] as String? ?? '',
      instructions: data['instructions'] as String? ?? '',
      ingredients: _decodeIngredients(
        data['ingredients'] ?? data['ingredients_json'],
      ),
      gambar: data['gambar'] as String? ?? '',
      catatanModifikasi: data['catatanModifikasi'] as String? ?? '',
      isSynced: true,
    );
  }
}