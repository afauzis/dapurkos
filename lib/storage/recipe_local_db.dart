import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/recipe_model.dart';
import '../models/recipe_modification.dart';

class RecipeLocalDb {
  RecipeLocalDb._();
  static final RecipeLocalDb instance = RecipeLocalDb._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'dapurkos.db');

    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites (
            recipe_id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            area TEXT NOT NULL DEFAULT '-',
            instructions TEXT NOT NULL DEFAULT '',
            thumbnail TEXT NOT NULL,
            ingredients TEXT NOT NULL DEFAULT '[]',
            is_synced INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE recipe_modifications (
            recipe_id TEXT PRIMARY KEY,
            recipe_name TEXT NOT NULL,
            note TEXT NOT NULL,
            is_synced INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE favorites ADD COLUMN area TEXT NOT NULL DEFAULT '-'",
          );
          await db.execute(
            "ALTER TABLE favorites ADD COLUMN instructions TEXT NOT NULL DEFAULT ''",
          );
          await db.execute(
            "ALTER TABLE favorites ADD COLUMN ingredients TEXT NOT NULL DEFAULT '[]'",
          );
        }
      },
    );
    return _db!;
  }

  // ---------------- FAVORITES ----------------

  Future<List<RecipeModel>> getFavorites() async {
    final db = await database;
    final rows = await db.query(
      'favorites',
      orderBy: 'updated_at DESC',
    );
    return rows.map((row) {
      List<String> parsedIngredients = const [];
      final rawIngredients = row['ingredients'];
      if (rawIngredients is String && rawIngredients.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(rawIngredients);
          if (decoded is List) {
            parsedIngredients = decoded
                .map((e) => e?.toString().trim() ?? '')
                .where((e) => e.isNotEmpty)
                .toList();
          }
        } catch (_) {
          parsedIngredients = const [];
        }
      }

      return RecipeModel(
        id: row['recipe_id'] as String? ?? '',
        name: row['name'] as String? ?? 'Tanpa Nama',
        category: row['category'] as String? ?? '-',
        area: row['area'] as String? ?? '-',
        instructions: row['instructions'] as String? ?? '',
        thumbnail: row['thumbnail'] as String? ?? '',
        ingredients: parsedIngredients,
      );
    }).toList();
  }

  Future<bool> isFavorite(String recipeId) async {
    final db = await database;
    final rows = await db.query(
      'favorites',
      columns: ['recipe_id'],
      where: 'recipe_id = ?',
      whereArgs: [recipeId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> upsertFavorite(
    RecipeModel recipe, {
    bool isSynced = false,
  }) async {
    final db = await database;
    await db.insert(
      'favorites',
      {
        'recipe_id': recipe.id,
        'name': recipe.name,
        'category': recipe.category,
        'area': recipe.area,
        'instructions': recipe.instructions,
        'thumbnail': recipe.thumbnail,
        'ingredients': jsonEncode(recipe.ingredients),
        'is_synced': isSynced ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteFavorite(String recipeId) async {
    final db = await database;
    await db.delete(
      'favorites',
      where: 'recipe_id = ?',
      whereArgs: [recipeId],
    );
  }

  Future<void> markFavoriteSynced(String recipeId) async {
    final db = await database;
    await db.update(
      'favorites',
      {'is_synced': 1},
      where: 'recipe_id = ?',
      whereArgs: [recipeId],
    );
  }

  // ---------------- MODIFICATIONS ----------------

  Future getModificationsMap() async {
    final db = await database;
    final rows = await db.query(
      'recipe_modifications',
      orderBy: 'updated_at DESC',
    );
    final map = <String, RecipeModification>{};
    for (final row in rows) {
      final mod = RecipeModification.fromMap(row);
      map[mod.recipeId] = mod;
    }
    return map;
  }

  Future<void> upsertModification(RecipeModification mod) async {
    final db = await database;
    await db.insert(
      'recipe_modifications',
      mod.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteModification(String recipeId) async {
    final db = await database;
    await db.delete(
      'recipe_modifications',
      where: 'recipe_id = ?',
      whereArgs: [recipeId],
    );
  }

  Future<void> markModificationSynced(String recipeId) async {
    final db = await database;
    await db.update(
      'recipe_modifications',
      {'is_synced': 1},
      where: 'recipe_id = ?',
      whereArgs: [recipeId],
    );
  }
}