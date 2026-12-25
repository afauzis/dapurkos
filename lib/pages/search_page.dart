import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import 'detail_recipe_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    // Tampilkan beberapa menu awal saat halaman dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RecipeProvider>().search('Egg');
    });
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

  Widget _buildKartuResep(RecipeModel resep) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: Colors.white,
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
                  color: const Color(0xFFE1ECE4),
                  child: const Icon(
                    Icons.restaurant,
                    size: 35,
                    color: Color(0xFF237A4B),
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
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2923),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      resep.category.isEmpty
                          ? 'Kategori tidak tersedia'
                          : resep.category,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF237A4B),
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Row(
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: 15,
                          color: Color(0xFF237A4B),
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Lihat detail resep',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF237A4B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHasil(RecipeProvider provider) {
    switch (provider.status) {
      case RecipeStatus.initial:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_rounded,
                size: 55,
                color: Color(0xFF9BB9A4),
              ),
              SizedBox(height: 12),
              Text(
                'Cari makanan yang ingin kamu masak.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        );

      case RecipeStatus.loading:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                color: Color(0xFF237A4B),
              ),
              SizedBox(height: 14),
              Text(
                'Sedang mencari resep...',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        );

      case RecipeStatus.empty:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 55,
                color: Colors.grey,
              ),
              SizedBox(height: 12),
              Text(
                'Resep tidak ditemukan.',
                style: TextStyle(color: Colors.grey),
              ),
              SizedBox(height: 5),
              Text(
                'Coba gunakan nama makanan lainnya (misal: Chicken, Rice).',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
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
              const Icon(
                Icons.wifi_off_rounded,
                size: 50,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage ??
                    'Terjadi kesalahan saat mencari resep.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _cariResep(
                  _searchController.text.isEmpty ? 'Egg' : _searchController.text,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF237A4B),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        );

      case RecipeStatus.loaded:
        if (provider.recipes.isEmpty) {
          return const Center(
            child: Text(
              'Resep tidak ditemukan.',
              style: TextStyle(color: Colors.grey),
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
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF237A4B),
              ),
            ),
            const SizedBox(height: 12),
            ...items.map(_buildKartuResep),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F7F2),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: Color(0xFF1F2923),
          ),
        ),
        title: const Text(
          'Cari Resep',
          style: TextStyle(
            color: Color(0xFF1F2923),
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
              onChanged: (_) => setState(() {}),
              onSubmitted: _cariResep,
              decoration: InputDecoration(
                hintText: 'Search recipes (e.g. Fried Rice, Chicken)...',
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF237A4B),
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
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.grey,
                        ),
                      ),
                    IconButton(
                      onPressed: () => _cariResep(_searchController.text),
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFF237A4B),
                      ),
                    ),
                  ],
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(
                    color: Colors.grey.shade200,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: Color(0xFF237A4B),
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
                          children: [_buildHasil(provider)],
                        )
                      : _buildHasil(provider),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}