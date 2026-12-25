import 'dart:convert';

class RecipeModel {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final List<String> ingredients;

  const RecipeModel({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.ingredients,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    final parsedIngredients = <String>[];

    // 1. Format asli TheMealDB (strIngredient1..20 & strMeasure1..20)
    for (var i = 1; i <= 20; i++) {
      final rawIngredient = json['strIngredient$i'];
      final rawMeasure = json['strMeasure$i'];

      final ingredient =
          rawIngredient == null ? '' : rawIngredient.toString().trim();
      final measure = rawMeasure == null ? '' : rawMeasure.toString().trim();

      if (ingredient.isNotEmpty && ingredient.toLowerCase() != 'null') {
        if (measure.isNotEmpty && measure.toLowerCase() != 'null') {
          parsedIngredients.add('$ingredient ($measure)');
        } else {
          parsedIngredients.add(ingredient);
        }
      }
    }

    // 2. Fallback format JSON internal / cache lokal
    if (parsedIngredients.isEmpty) {
      final rawList = json['ingredients'];
      if (rawList is List) {
        for (final item in rawList) {
          final text = item?.toString().trim() ?? '';
          if (text.isNotEmpty) {
            parsedIngredients.add(text);
          }
        }
      } else if (rawList is String && rawList.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(rawList);
          if (decoded is List) {
            for (final item in decoded) {
              final text = item?.toString().trim() ?? '';
              if (text.isNotEmpty) {
                parsedIngredients.add(text);
              }
            }
          }
        } catch (_) {
          parsedIngredients.addAll(
            rawList
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty),
          );
        }
      }
    }

    String pickString(List<String> keys, {String fallback = ''}) {
      for (final key in keys) {
        final val = json[key];
        if (val != null) {
          final str = val.toString().trim();
          if (str.isNotEmpty && str.toLowerCase() != 'null') {
            return str;
          }
        }
      }
      return fallback;
    }

    return RecipeModel(
      id: pickString(['idMeal', 'id'], fallback: ''),
      name: pickString(['strMeal', 'name'], fallback: 'Tanpa Nama'),
      category: pickString(['strCategory', 'category'], fallback: '-'),
      area: pickString(['strArea', 'area'], fallback: '-'),
      instructions: pickString(['strInstructions', 'instructions'], fallback: ''),
      thumbnail: pickString(
        ['strMealThumb', 'thumbnail', 'thumbnailUrl'],
        fallback: '',
      ),
      ingredients: parsedIngredients,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'area': area,
      'instructions': instructions,
      'thumbnail': thumbnail,
      'ingredients': ingredients,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'area': area,
      'instructions': instructions,
      'thumbnail': thumbnail,
      'ingredients': jsonEncode(ingredients),
    };
  }

  factory RecipeModel.fromMap(Map<String, dynamic> map) {
    return RecipeModel.fromJson(map);
  }

  RecipeModel copyWith({
    String? id,
    String? name,
    String? category,
    String? area,
    String? instructions,
    String? thumbnail,
    List<String>? ingredients,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      area: area ?? this.area,
      instructions: instructions ?? this.instructions,
      thumbnail: thumbnail ?? this.thumbnail,
      ingredients: ingredients ?? this.ingredients,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RecipeModel) return false;
    if (ingredients.length != other.ingredients.length) return false;
    for (var i = 0; i < ingredients.length; i++) {
      if (ingredients[i] != other.ingredients[i]) return false;
    }
    return id == other.id &&
        name == other.name &&
        category == other.category &&
        area == other.area &&
        instructions == other.instructions &&
        thumbnail == other.thumbnail;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        category,
        area,
        instructions,
        thumbnail,
        Object.hashAll(ingredients),
      );
}