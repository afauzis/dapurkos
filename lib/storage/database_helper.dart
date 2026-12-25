import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/favorite_model.dart';
import '../models/recipe_model.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'dapurkos.db';
  static const int _dbVersion = 5;

  static const String tableCachedRecipes = 'cached_recipes';
  static const String tableFavorites = 'favorites';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createCachedRecipesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableCachedRecipes (
        id_meal TEXT PRIMARY KEY,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        area TEXT NOT NULL DEFAULT '-',
        bahan TEXT NOT NULL,
        langkah TEXT NOT NULL,
        gambar TEXT NOT NULL,
        cached_at INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _createFavoritesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableFavorites (
        id_meal TEXT PRIMARY KEY,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        area TEXT NOT NULL DEFAULT '',
        instructions TEXT NOT NULL DEFAULT '',
        ingredients_json TEXT NOT NULL DEFAULT '[]',
        gambar TEXT NOT NULL,
        catatan_modifikasi TEXT NOT NULL DEFAULT '',
        is_synced INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  Future<void> _createRecipeModificationsTable(Database db) async {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS recipe_modifications (
          recipe_id TEXT PRIMARY KEY,
          recipe_name TEXT NOT NULL,
          note TEXT NOT NULL,
          is_synced INTEGER NOT NULL DEFAULT 0,
          updated_at TEXT NOT NULL
        )
      ''');
    }

  Future<void> _onCreate(Database db, int version) async {
    await _createCachedRecipesTable(db);
    await _createFavoritesTable(db);
    await _createRecipeModificationsTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createCachedRecipesTable(db);
      await db.execute('DROP TABLE IF EXISTS $tableFavorites');
      await _createFavoritesTable(db);
    }

    if (oldVersion < 3) {
      await _createCachedRecipesTable(db);
      await _createFavoritesTable(db);

      await _addColumnIfMissing(
        db,
        tableCachedRecipes,
        'area',
        "TEXT NOT NULL DEFAULT '-'",
      );
      await _addColumnIfMissing(
        db,
        tableFavorites,
        'area',
        "TEXT NOT NULL DEFAULT ''",
      );
      await _addColumnIfMissing(
        db,
        tableFavorites,
        'instructions',
        "TEXT NOT NULL DEFAULT ''",
      );
      await _addColumnIfMissing(
        db,
        tableFavorites,
        'ingredients_json',
        "TEXT NOT NULL DEFAULT '[]'",
      );
    }

    if (oldVersion < 5) {
      await _addColumnIfMissing(
        db,
        tableFavorites,
        'updated_at',
        "TEXT NOT NULL DEFAULT ''",
      );
      await _createRecipeModificationsTable(db);
    }
  }

  Future<bool> _tableExists(Database db, String table) async {
    final rows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name = ?",
      [table],
    );
    return rows.isNotEmpty;
  }

  Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    if (!await _tableExists(db, table)) return;
    final info = await db.rawQuery('PRAGMA table_info($table)');
    final exists = info.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  // ==================== CACHED RECIPES ====================

  Future<void> cacheRecipes(List<RecipeModel> recipes) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = db.batch();

    for (final recipe in recipes) {
      batch.insert(
        tableCachedRecipes,
        {
          'id_meal': recipe.id,
          'nama': recipe.name,
          'kategori': recipe.category,
          'area': recipe.area.isNotEmpty ? recipe.area : '-',
          'bahan': jsonEncode(recipe.ingredients),
          'langkah': recipe.instructions,
          'gambar': recipe.thumbnail,
          'cached_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<RecipeModel?> getCachedRecipeById(String idMeal) async {
    final db = await database;
    final rows = await db.query(
      tableCachedRecipes,
      where: 'id_meal = ?',
      whereArgs: [idMeal],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _mapRowToRecipeModel(rows.first);
  }

  Future<List<RecipeModel>> getCachedRecipes({int limit = 20}) async {
    final db = await database;
    final rows = await db.query(
      tableCachedRecipes,
      orderBy: 'cached_at DESC',
      limit: limit,
    );
    return rows.map(_mapRowToRecipeModel).toList();
  }

  RecipeModel _mapRowToRecipeModel(Map<String, dynamic> row) {
    final rawBahan = row['bahan'] as String? ?? '[]';
    List<String> parsedIngredients = [];
    try {
      final decoded = jsonDecode(rawBahan);
      if (decoded is List) {
        parsedIngredients = decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}

    return RecipeModel(
      id: row['id_meal'] as String? ?? '',
      name: row['nama'] as String? ?? '',
      category: row['kategori'] as String? ?? '-',
      area: row['area'] as String? ?? '-',
      instructions: row['langkah'] as String? ?? '',
      thumbnail: row['gambar'] as String? ?? '',
      ingredients: parsedIngredients,
    );
  }

  // ==================== FAVORITES ====================

  Future<void> insertFavorite(FavoriteModel favorite) async {
    try {
      final db = await database;
      await db.insert(
        tableFavorites,
        favorite.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e, st) {
      debugPrint('DB insertFavorite error: $e\n$st');
      rethrow;
    }
  }

  Future<List<FavoriteModel>> getFavorites() async {
    try {
      final db = await database;
      final rows = await db.query(tableFavorites);
      return rows.map(FavoriteModel.fromMap).toList();
    } catch (e, st) {
      debugPrint('DB getFavorites error: $e\n$st');
      rethrow;
    }
  }

  Future<int> updateCatatanModifikasi(String idMeal, String catatan) async {
    final db = await database;
    return db.update(
      tableFavorites,
      {
        'catatan_modifikasi': catatan,
        'is_synced': 0,
      },
      where: 'id_meal = ?',
      whereArgs: [idMeal],
    );
  }

  Future<int> markFavoriteSynced(String idMeal, bool synced) async {
    final db = await database;
    return db.update(
      tableFavorites,
      {'is_synced': synced ? 1 : 0},
      where: 'id_meal = ?',
      whereArgs: [idMeal],
    );
  }

  Future<int> deleteFavorite(String idMeal) async {
    try {
      final db = await database;
      return await db.delete(
        tableFavorites,
        where: 'id_meal = ?',
        whereArgs: [idMeal],
      );
    } catch (e, st) {
      debugPrint('DB deleteFavorite error: $e\n$st');
      rethrow;
    }
  }
}