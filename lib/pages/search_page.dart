import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import '../theme/app_theme.dart';
import 'detail_recipe_page.dart';

class SearchPage extends StatefulWidget {
  final String? initialIngredient;

  const SearchPage({
    super.key,
    this.initialIngredient,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    final ingredient = widget.initialIngredient?.trim();
    if (ingredient != null && ingredient.isNotEmpty) {
      _searchController.text = ingredient;
      _hasSearched = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<RecipeProvider>().searchByIngredient(ingredient);
      });
    } else {
      // Tampilkan beberapa menu awal saat halaman dibuka tanpa pilihan bahan
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<RecipeProvider>().search('Egg');
      });
    }
  }

  Future<void> _cariResep(String query) async {
    final keyword = query.trim();

    if (keyword.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Masukkan nama makanan terlebih dahulu.'),
          ),
        );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _hasSearched = true);

    await context.read<RecipeProvider>().search(keyword);
  }

  void _bukaDetail(RecipeModel resep) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailRecipePage(
          recipeId: resep.id,
          initialRecipe: resep,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildKartuResep(
    RecipeModel resep, {
    required bool isDark,
    required Color surfaceBg,
    required Color onSurface,
    required Color mutedText,
    required Color accentGreen,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: surfaceBg,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _bukaDetail(resep),
        child: Row(
          children: [
            Image.network(
              resep.thumbnail,
              width: 115,
              height: 115,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) {
                return Container(
                  width: 115,
                  height: 115,
                  color: isDark
                      ? const Color(0xFF234A37)
                      : const Color(0xFFE1ECE4),
                  child: Icon(
                    Icons.restaurant,
                    size: 35,
                    color: isDark ? const Color(0xFF8BE0B8) : accentGreen,
                  ),
                );
              },
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resep.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: onSurface,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      resep.category.isEmpty
                          ? 'Kategori tidak tersedia'
                          : resep.category,
                      style: TextStyle(
                        fontSize: 12,
                        color: accentGreen,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: 15,
                          color: accentGreen,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Lihat detail resep',
                          style: TextStyle(
                            fontSize: 11,
                            color: accentGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHasil(
    RecipeProvider provider, {
    required bool isDark,
    required Color surfaceBg,
    required Color onSurface,
    required Color mutedText,
    required Color accentGreen,
  }) {
    switch (provider.status) {
      case RecipeStatus.initial:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_rounded,
                size: 55,
                color: isDark ? const Color(0xFF5A826C) : const Color(0xFF9BB9A4),
              ),
              const SizedBox(height: 12),
              Text(
                'Cari makanan yang ingin kamu masak.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedText),
              ),
            ],
          ),
        );

      case RecipeStatus.loading:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: accentGreen,
              ),
              const SizedBox(height: 14),
              Text(
                'Sedang mencari resep...',
                style: TextStyle(color: mutedText),
              ),
            ],
          ),
        );

      case RecipeStatus.empty:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 55,
                color: mutedText,
              ),
              const SizedBox(height: 12),
              Text(
                'Resep tidak ditemukan.',
                style: TextStyle(color: mutedText),
              ),
              const SizedBox(height: 5),
              Text(
                'Coba gunakan nama makanan lainnya (misal: Chicken, Rice).',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: mutedText,
                ),
              ),
            ],
          ),
        );

      case RecipeStatus.error:
      case RecipeStatus.timeout:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.wifi_off_rounded,
                size: 50,
                color: mutedText,
              ),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage ??
                    'Terjadi kesalahan saat mencari resep.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mutedText),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  final keyword = _searchController.text.trim();
                  if (widget.initialIngredient != null &&
                      keyword == widget.initialIngredient!.trim()) {
                    context
                        .read<RecipeProvider>()
                        .searchByIngredient(keyword);
                  } else {
                    _cariResep(keyword.isEmpty ? 'Egg' : keyword);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentGreen,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        );

      case RecipeStatus.loaded:
        if (provider.recipes.isEmpty) {
          return Center(
            child: Text(
              'Resep tidak ditemukan.',
              style: TextStyle(color: mutedText),
            ),
          );
        }

        // Sebelum ditekan Cari, tampilkan maksimal 6 menu awal sebagai preview
        final items = _hasSearched
            ? provider.recipes
            : provider.recipes.take(6).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _hasSearched
                  ? '${provider.recipes.length} resep ditemukan'
                  : 'Pilihan menu awal (${items.length})',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: accentGreen,
              ),
            ),
            const SizedBox(height: 12),
            ...items.map(
              (resep) => _buildKartuResep(
                resep,
                isDark: isDark,
                surfaceBg: surfaceBg,
                onSurface: onSurface,
                mutedText: mutedText,
                accentGreen: accentGreen,
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    final scaffoldBg = isDark ? AppTheme.darkBg : const Color(0xFFF6F7F2);
    final surfaceBg = isDark ? AppTheme.darkCard : Colors.white;
    final onSurface = colorScheme.onSurface;
    final mutedText =
        isDark ? const Color(0xFFA7B8AE) : const Color(0xFF6B7770);
    final accentGreen =
        isDark ? const Color(0xFF58C99A) : const Color(0xFF237A4B);
    final borderSideColor =
        isDark ? const Color(0xFF345A46) : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        foregroundColor: onSurface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: onSurface,
          ),
        ),
        title: Text(
          'Cari Resep',
          style: TextStyle(
            color: onSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              style: TextStyle(color: onSurface),
              onChanged: (_) => setState(() {}),
              onSubmitted: _cariResep,
              decoration: InputDecoration(
                hintText: 'Search recipes (e.g. Fried Rice, Chicken)...',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: mutedText,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: accentGreen,
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          color: mutedText,
                        ),
                      ),
                    IconButton(
                      onPressed: () => _cariResep(_searchController.text),
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: accentGreen,
                      ),
                    ),
                  ],
                ),
                filled: true,
                fillColor: surfaceBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(
                    color: borderSideColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(
                    color: accentGreen,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Consumer<RecipeProvider>(
              builder: (context, provider, child) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: provider.status == RecipeStatus.loaded
                      ? ListView(
                          padding: const EdgeInsets.only(bottom: 20),
                          children: [
                            _buildHasil(
                              provider,
                              isDark: isDark,
                              surfaceBg: surfaceBg,
                              onSurface: onSurface,
                              mutedText: mutedText,
                              accentGreen: accentGreen,
                            ),
                          ],
                        )
                      : _buildHasil(
                          provider,
                          isDark: isDark,
                          surfaceBg: surfaceBg,
                          onSurface: onSurface,
                          mutedText: mutedText,
                          accentGreen: accentGreen,
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
