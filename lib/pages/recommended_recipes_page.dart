import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import '../theme/app_theme.dart';
import 'detail_recipe_page.dart';

class RecommendedRecipesPage extends StatefulWidget {
  final String ingredient;
  final String? title;

  const RecommendedRecipesPage({
    super.key,
    this.ingredient = 'Egg',
    this.title,
  });

  @override
  State<RecommendedRecipesPage> createState() => _RecommendedRecipesPageState();
}

class _RecommendedRecipesPageState extends State<RecommendedRecipesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RecipeProvider>().searchByIngredient(widget.ingredient);
    });
  }

  String _formatHarga(int index) {
    const prices = [
      'Rp 8.000',
      'Rp 6.000',
      'Rp 10.000',
      'Rp 12.000',
      'Rp 9.000',
      'Rp 14.000',
    ];
    return prices[index % prices.length];
  }

  String _formatRating(int index) {
    const ratings = ['4.8', '4.7', '4.9', '4.6', '4.8'];
    return ratings[index % ratings.length];
  }

  String _formatWaktu(int index) {
    const times = ['10 Menit', '12 Menit', '15 Menit', '18 Menit', '20 Menit'];
    return times[index % times.length];
  }

  Widget _buildRecipeCard(
    RecipeModel recipe,
    int index, {
    required bool isDark,
    required Color surfaceBg,
    required Color onSurface,
    required Color mutedText,
    required Color accentGreen,
  }) {
    final badgeText = _formatHarga(index);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailRecipePage(
              recipeId: recipe.id,
              initialRecipe: recipe,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: surfaceBg,
          borderRadius: BorderRadius.circular(16),
          border: isDark
              ? Border.all(color: const Color(0xFF345A46).withValues(alpha: 0.6))
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: recipe.thumbnail.isNotEmpty
                      ? Image.network(
                          recipe.thumbnail,
                          height: 115,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildFallbackImage(
                            isDark: isDark,
                            accentGreen: accentGreen,
                          ),
                        )
                      : _buildFallbackImage(
                          isDark: isDark,
                          accentGreen: accentGreen,
                        ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF25845F)
                          : const Color(0xFF1F7A4C),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badgeText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      recipe.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: onSurface,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatRating(index),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: onSurface,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.timer_outlined,
                          color: mutedText,
                          size: 13,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            _formatWaktu(index),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: mutedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackImage({
    required bool isDark,
    required Color accentGreen,
  }) {
    return Container(
      height: 115,
      width: double.infinity,
      color: isDark ? const Color(0xFF234A37) : const Color(0xFFE1ECE4),
      alignment: Alignment.center,
      child: Icon(
        Icons.restaurant,
        color: isDark ? const Color(0xFF8BE0B8) : accentGreen,
        size: 32,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final onSurface = theme.colorScheme.onSurface;

    final scaffoldBg = isDark ? AppTheme.darkBg : const Color(0xFFF6F7F2);
    final surfaceBg = isDark ? AppTheme.darkCard : Colors.white;
    final accentGreen =
        isDark ? const Color(0xFF58C99A) : const Color(0xFF237A4B);
    final mutedText =
        isDark ? const Color(0xFFA7B8AE) : const Color(0xFF6B7770);

    final provider = context.watch<RecipeProvider>();
    final pageTitle = widget.title ?? 'Rekomendasi Resep';

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Text(pageTitle),
        backgroundColor: surfaceBg,
        foregroundColor: onSurface,
        elevation: 0,
      ),
      body: provider.status == RecipeStatus.loading
          ? Center(
              child: CircularProgressIndicator(color: accentGreen),
            )
          : provider.recipes.isEmpty
              ? Center(
                  child: Text(
                    'Belum ada resep untuk "${widget.ingredient}".',
                    style: TextStyle(color: mutedText),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.recipes.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.80,
                  ),
                  itemBuilder: (context, index) {
                    return _buildRecipeCard(
                      provider.recipes[index],
                      index,
                      isDark: isDark,
                      surfaceBg: surfaceBg,
                      onSurface: onSurface,
                      mutedText: mutedText,
                      accentGreen: accentGreen,
                    );
                  },
                ),
    );
  }
}