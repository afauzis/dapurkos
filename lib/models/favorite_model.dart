import 'package:cloud_firestore/cloud_firestore.dart';
import 'recipe_model.dart';

class FavoriteModel {
  final String idMeal;
  final String nama;
  final String kategori;
  final String gambar;
  final String catatanModifikasi;
  final bool isSynced;

  const FavoriteModel({
    required this.idMeal,
    required this.nama,
    required this.kategori,
    required this.gambar,
    this.catatanModifikasi = '',
    this.isSynced = false,
  });

  factory FavoriteModel.fromRecipe(
    RecipeModel recipe, {
    String catatanModifikasi = '',
  }) {
    return FavoriteModel(
      idMeal: recipe.id,
      nama: recipe.name,
      kategori: recipe.category,
      gambar: recipe.thumbnail,
      catatanModifikasi: catatanModifikasi,
      isSynced: false,
    );
  }

  FavoriteModel copyWith({
    String? idMeal,
    String? nama,
    String? kategori,
    String? gambar,
    String? catatanModifikasi,
    bool? isSynced,
  }) {
    return FavoriteModel(
      idMeal: idMeal ?? this.idMeal,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      gambar: gambar ?? this.gambar,
      catatanModifikasi: catatanModifikasi ?? this.catatanModifikasi,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id_meal': idMeal,
      'nama': nama,
      'kategori': kategori,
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
      gambar: data['gambar'] as String? ?? '',
      catatanModifikasi: data['catatanModifikasi'] as String? ?? '',
      isSynced: true,
    );
  }
}