import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/favorite_model.dart';
import '../models/recipe_model.dart';
import '../state/favorite_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_card.dart';
import 'detail_recipe_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Resep Favorit',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Consumer<FavoriteProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.favorites.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 56,
                      color: AppTheme.primaryGreen,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada resep favorit',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Simpan resep hemat favoritmu agar bisa dibuka kapan saja, termasuk saat offline.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: provider.favorites.length,
            itemBuilder: (context, index) {
              final fav = provider.favorites[index];
              return Stack(
                children: [
                  RecipeCard(
                    title: fav.nama,
                    subtitle: fav.kategori,
                    imageUrl: fav.gambar,
                    rating: fav.isSynced ? 'Tersinkron' : 'Lokal',
                    onTap: () => _openDetail(context, fav),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: const CircleBorder(),
                      child: IconButton(
                        icon: const Icon(
                          Icons.edit_note_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        tooltip: 'Catatan Modifikasi',
                        onPressed: () => _showNoteSheet(context, fav),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: const CircleBorder(),
                      child: IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        tooltip: 'Hapus Favorit',
                        onPressed: () => provider.removeFavorite(fav.idMeal),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _openDetail(BuildContext context, FavoriteModel fav) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailRecipePage(
          recipeId: fav.idMeal,
          initialRecipe: RecipeModel(
            id: fav.idMeal,
            name: fav.nama,
            category: fav.kategori,
            area: '',
            instructions: '',
            thumbnail: fav.gambar,
            ingredients: const [],
          ),
        ),
      ),
    );
  }

  void _showNoteSheet(BuildContext context, FavoriteModel fav) {
    final controller = TextEditingController(text: fav.catatanModifikasi);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fav.nama,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                fav.isSynced
                    ? 'Status: Tersinkron ke Cloud (Firestore)'
                    : 'Status: Tersimpan Offline (SQLite)',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.primaryGreen,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Catatan Modifikasi Pribadi',
                  hintText: 'Contoh: Tambahkan kol sisa atau kurangi cabai...',
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () async {
                  await context
                      .read<FavoriteProvider>()
                      .updateCatatan(fav.idMeal, controller.text.trim());
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Simpan Catatan Modifikasi'),
              ),
            ],
          ),
        );
      },
    );
  }
}