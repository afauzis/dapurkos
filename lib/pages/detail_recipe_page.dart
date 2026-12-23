import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import '../theme/app_theme.dart';
import 'history_cache_page.dart';

class DetailRecipePage extends StatelessWidget {
  final RecipeModel recipe;

  const DetailRecipePage({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          recipe.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: recipe.thumbnail.isNotEmpty
                ? Image.network(
                    recipe.thumbnail,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imageFallback(),
                  )
                : _imageFallback(),
          ),
          const SizedBox(height: 16),
          Text(
            recipe.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              Chip(
                label: Text(recipe.category),
                avatar: const Icon(Icons.category_outlined, size: 16),
              ),
              Chip(
                label: Text(recipe.area),
                avatar: const Icon(Icons.public, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Bahan-bahan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: recipe.ingredients
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              size: 16,
                              color: AppTheme.primaryGreen,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(item)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Langkah Memasak',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                recipe.instructions.isNotEmpty
                    ? recipe.instructions
                    : 'Instruksi belum tersedia.',
                style: TextStyle(
                  height: 1.5,
                  color: isDark ? Colors.white70 : AppTheme.textDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistoryCachePage(
                    recipeId: recipe.id,
                    recipeName: recipe.name,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.rate_review_outlined),
            label: const Text('Tulis Ulasan Resep'),
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      height: 220,
      width: double.infinity,
      color: AppTheme.primaryGreen.withValues(alpha: 0.15),
      child: const Icon(
        Icons.restaurant_menu_rounded,
        size: 64,
        color: AppTheme.primaryGreen,
      ),
    );
  }
}