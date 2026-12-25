import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/favorite_model.dart';
import '../state/favorite_provider.dart';
import '../theme/app_theme.dart';
import 'detail_recipe_page.dart';

class OfflineRecipesPage extends StatelessWidget {
  const OfflineRecipesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    final scaffoldBg = isDark ? AppTheme.darkBg : const Color(0xFFF2F8F4);
    final surfaceBg = isDark ? AppTheme.darkCard : Colors.white;
    final accentGreen =
        isDark ? const Color(0xFF58C99A) : const Color(0xFF0F9D63);
    final mutedText =
        isDark ? const Color(0xFFA7B8AE) : const Color(0xFF6B7770);
    final borderColor =
        isDark ? const Color(0xFF345A46) : const Color(0xFFE1ECE4);

    final favProvider = context.watch<FavoriteProvider>();
    final offlineRecipes = favProvider.favorites;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: const Text('Resep Tersimpan Offline'),
        backgroundColor: scaffoldBg,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
      ),
      body: offlineRecipes.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.offline_pin_outlined,
                      size: 58,
                      color: mutedText,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada resep tersimpan offline (SQLite).',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Simpan resep ke favorit agar otomatis tersedia saat offline.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: mutedText),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: offlineRecipes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final FavoriteModel item = offlineRecipes[index];
                return Card(
                  margin: EdgeInsets.zero,
                  color: surfaceBg,
                  elevation: isDark ? 0 : 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: borderColor),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailRecipePage(
                            recipeId: item.idMeal,
                          ),
                        ),
                      );
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 108,
                          height: 112,
                          child: item.gambar.isNotEmpty
                              ? Image.network(
                                  item.gambar,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _thumbFallback(
                                    isDark: isDark,
                                    accent: accentGreen,
                                  ),
                                )
                              : _thumbFallback(
                                  isDark: isDark,
                                  accent: accentGreen,
                                ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.nama,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme.onSurface,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: item.isSynced
                                            ? (isDark
                                                ? const Color(0xFF234A37)
                                                : const Color(0xFFE1F0E5))
                                            : (isDark
                                                ? const Color(0xFF4A3D16)
                                                : const Color(0xFFFFF3CD)),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        item.isSynced ? 'Synced' : 'Lokal',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: item.isSynced
                                              ? (isDark
                                                  ? const Color(0xFF8BE0B8)
                                                  : const Color(0xFF237A4B))
                                              : (isDark
                                                  ? const Color(0xFFFFE599)
                                                  : const Color(0xFF856404)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.kategori.isEmpty
                                      ? 'Kategori tidak tersedia'
                                      : item.kategori,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: accentGreen,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.catatanModifikasi.trim().isEmpty
                                      ? 'Tersimpan di SQLite (tanpa catatan modifikasi)'
                                      : 'Catatan: ${item.catatanModifikasi}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: mutedText,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _thumbFallback({
    required bool isDark,
    required Color accent,
  }) {
    return Container(
      color: isDark ? const Color(0xFF234A37) : const Color(0xFFE1ECE4),
      alignment: Alignment.center,
      child: Icon(Icons.restaurant, color: accent, size: 32),
    );
  }
}