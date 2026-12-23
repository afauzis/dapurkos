import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/favorite_model.dart';
import '../models/recipe_model.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'dapurkos.db';
  static const int _dbVersion = 1;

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
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableCachedRecipes (
        id_meal TEXT PRIMARY KEY,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        bahan TEXT NOT NULL,
        langkah TEXT NOT NULL,
        gambar TEXT NOT NULL,
        cached_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableFavorites (
        id_meal TEXT PRIMARY KEY,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        gambar TEXT NOT NULL,
        catatan_modifikasi TEXT NOT NULL DEFAULT '',
        is_synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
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

  Future<List<RecipeModel>> getCachedRecipes({int limit = 20}) async {
    final db = await database;
    final rows = await db.query(
      tableCachedRecipes,
      orderBy: 'cached_at DESC',
      limit: limit,
    );

    return rows.map((row) {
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
        area: '-',
        instructions: row['langkah'] as String? ?? '',
        thumbnail: row['gambar'] as String? ?? '',
        ingredients: parsedIngredients,
      );
    }).toList();
  }

  // ==================== FAVORITES ====================

  Future<void> insertFavorite(FavoriteModel favorite) async {
    final db = await database;
    await db.insert(
      tableFavorites,
      favorite.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FavoriteModel>> getFavorites() async {
    final db = await database;
    final rows = await db.query(tableFavorites);
    return rows.map(FavoriteModel.fromMap).toList();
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
    final db = await database;
    return db.delete(
      tableFavorites,
      where: 'id_meal = ?',
      whereArgs: [idMeal],
    );
  }
}