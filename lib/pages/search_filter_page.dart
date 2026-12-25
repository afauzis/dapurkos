import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import 'detail_recipe_page.dart';

class SearchFilterPage extends StatefulWidget {
  final String? initialIngredient;

  const SearchFilterPage({super.key, this.initialIngredient});

  @override
  State<SearchFilterPage> createState() => _SearchFilterPageState();
}

class _SearchFilterPageState extends State<SearchFilterPage> {
  final TextEditingController _searchController = TextEditingController();

  String? _selectedIngredient;

  bool _isSearching = false;
  bool _hasSearched = false;

  // Bahan hemat yang diprioritaskan untuk anak kos.
  // Nama bahan disesuaikan dengan TheMealDB.
  final Map<String, List<String>> _ingredientCategories = {
    'Protein': [
      'Egg',
      'Chicken',
      'Tofu',
      'Beans',
      'Lentils',
    ],
    'Carbohydrates': [
      'Rice',
      'Potato',
      'Noodles',
      'Pasta',
      'Bread',
    ],
    'Vegetables & Seasonings': [
      'Onion',
      'Garlic',
      'Tomato',
      'Carrot',
      'Cabbage',
      'Spinach',
      'Chilli',
    ],
  };

  @override
  void initState() {
    super.initState();
    _selectedIngredient = widget.initialIngredient;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final provider = context.read<RecipeProvider>();
      await provider.loadIngredients();
      if (!mounted) return;
      if (_selectedIngredient != null) {
        await _searchRecipes();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================
  // MEMILIH SATU BAHAN
  // ==========================================

  void _selectIngredient(String ingredient) {
    if (_selectedIngredient == ingredient) {
      setState(() {
        _selectedIngredient = null;
        _hasSearched = false;
      });

      context.read<RecipeProvider>().searchByIngredient('');
      return;
    }

    if (_selectedIngredient != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'You can only select one ingredient at a time. '
              'Deselect your current ingredient first.',
            ),
            duration: Duration(seconds: 3),
          ),
        );

      return;
    }

    setState(() {
      _selectedIngredient = ingredient;
      _hasSearched = false;
    });
  }

  // ==========================================
  // MENCARI RESEP
  // ==========================================

  Future<void> _searchRecipes() async {
    if (_selectedIngredient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select one ingredient first.'),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSearching = true;
      _hasSearched = true;
    });

    try {
      await context
          .read<RecipeProvider>()
          .searchByIngredient(_selectedIngredient!);
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  // ==========================================
  // RESET PILIHAN
  // ==========================================

  void _resetIngredients() {
    setState(() {
      _selectedIngredient = null;
      _searchController.clear();
      _hasSearched = false;
      _isSearching = false;
    });

    context.read<RecipeProvider>().searchByIngredient('');
  }

  // ==========================================
  // MEMBUKA DETAIL RESEP
  // ==========================================

  void _openRecipeDetail(RecipeModel recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailRecipePage(
          recipeId: recipe.id,
          initialRecipe: recipe,
        ),
      ),
    );
  }

  // ==========================================
  // KARTU PILIHAN BAHAN
  // ==========================================

  Widget _buildIngredientCard(String ingredient) {
    final selected = _selectedIngredient == ingredient;

    return InkWell(
      onTap: () => _selectIngredient(ingredient),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFD8EEDD) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF237A4B) : Colors.grey.shade300,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? const Color(0xFF237A4B) : Colors.grey,
              size: 19,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                ingredient,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: const Color(0xFF1F2923),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // KELOMPOK BAHAN
  // ==========================================

  Widget _buildIngredientSection(
    String category,
    List<String> ingredients,
    List<String> availableIngredients,
  ) {
    final query = _searchController.text.toLowerCase().trim();

    // Hanya menampilkan bahan yang tersedia di TheMealDB.
    final filteredIngredients = ingredients.where((ingredient) {
      final existsInApi = availableIngredients.any(
        (apiIngredient) =>
            apiIngredient.toLowerCase() == ingredient.toLowerCase(),
      );

      final matchesSearch = ingredient.toLowerCase().contains(query);

      return existsInApi && matchesSearch;
    }).toList();

    if (filteredIngredients.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          category,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF237A4B),
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filteredIngredients.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.7,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            return _buildIngredientCard(
              filteredIngredients[index],
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ==========================================
  // KARTU RESEP
  // ==========================================

  Widget _buildRecipeCard(RecipeModel recipe) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openRecipeDetail(recipe),
        child: Row(
          children: [
            Image.network(
              recipe.thumbnail,
              width: 105,
              height: 105,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) {
                return Container(
                  width: 105,
                  height: 105,
                  color: const Color(0xFFE1ECE4),
                  child: const Icon(
                    Icons.restaurant,
                    color: Color(0xFF237A4B),
                    size: 35,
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
                      recipe.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2923),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      recipe.category.isEmpty || recipe.category == '-'
                          ? 'Category unavailable'
                          : recipe.category,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF237A4B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'View Recipe Details →',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF237A4B),
                        fontWeight: FontWeight.w600,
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
  }

  // ==========================================
  // HASIL PENCARIAN
  // ==========================================

  Widget _buildResults(RecipeProvider provider) {
    if (!_hasSearched) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 25),
        child: Center(
          child: Text(
            'Select one ingredient and tap Find Recipes.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ),
      );
    }

    if (_isSearching || provider.status == RecipeStatus.loading) {
      return const Padding(
        padding: EdgeInsets.all(25),
        child: Center(
          child: Column(
            children: [
              CircularProgressIndicator(
                color: Color(0xFF237A4B),
              ),
              SizedBox(height: 12),
              Text(
                'Finding matching recipes...',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.status == RecipeStatus.error ||
        provider.status == RecipeStatus.timeout) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 25),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                color: Colors.grey,
                size: 40,
              ),
              const SizedBox(height: 10),
              Text(
                provider.errorMessage ?? 'Unable to load recipes.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _searchRecipes,
                child: const Text(
                  'Try Again',
                  style: TextStyle(
                    color: Color(0xFF237A4B),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.recipes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 25),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.search_off_rounded,
                color: Colors.grey,
                size: 42,
              ),
              SizedBox(height: 10),
              Text(
                'No matching recipes found.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Try choosing another ingredient.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${provider.recipes.length} recipes found',
          style: const TextStyle(
            color: Color(0xFF237A4B),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...provider.recipes.map(_buildRecipeCard),
      ],
    );
  }

  // ==========================================
  // BUILD
  // ==========================================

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
          'Filter Recipes by Ingredients',
          style: TextStyle(
            color: Color(0xFF1F2923),
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Consumer<RecipeProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    10,
                    20,
                    20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Informasi filter
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE1F0E5),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.kitchen_rounded,
                              color: Color(0xFF237A4B),
                              size: 30,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Choose one ingredient you have. '
                                'We will find recipes that contain '
                                'that ingredient.',
                                style: TextStyle(
                                  color: Color(0xFF237A4B),
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Pencarian bahan
                      TextField(
                        controller: _searchController,
                        onChanged: (_) {
                          setState(() {});
                        },
                        decoration: InputDecoration(
                          hintText: 'Search available ingredients...',
                          hintStyle: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Color(0xFF237A4B),
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close),
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Judul bahan
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Available Ingredients',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2923),
                            ),
                          ),
                          TextButton(
                            onPressed: _selectedIngredient == null &&
                                    _searchController.text.isEmpty
                                ? null
                                : _resetIngredients,
                            child: const Text(
                              'Reset',
                              style: TextStyle(
                                color: Color(0xFF237A4B),
                              ),
                            ),
                          ),
                        ],
                      ),

                      Text(
                        _selectedIngredient == null
                            ? 'Select one ingredient'
                            : 'Selected: $_selectedIngredient',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Loading bahan
                      if (provider.isLoadingIngredients)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(25),
                            child: CircularProgressIndicator(
                              color: Color(0xFF237A4B),
                            ),
                          ),
                        )

                      // Error bahan
                      else if (provider.ingredientErrorMessage != null)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.wifi_off_rounded,
                                  color: Colors.grey,
                                  size: 40,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  provider.ingredientErrorMessage!,
                                  textAlign: TextAlign.center,
                                ),
                                TextButton(
                                  onPressed: () {
                                    context
                                        .read<RecipeProvider>()
                                        .loadIngredients();
                                  },
                                  child: const Text('Try Again'),
                                ),
                              ],
                            ),
                          ),
                        )

                      // Daftar bahan
                      else if (provider.ingredients.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'No ingredients available.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      else
                        ..._ingredientCategories.entries.map(
                          (entry) => _buildIngredientSection(
                            entry.key,
                            entry.value,
                            provider.ingredients,
                          ),
                        ),

                      const Divider(height: 25),

                      const Text(
                        'Recipe Results',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2923),
                        ),
                      ),

                      const SizedBox(height: 12),

                      _buildResults(provider),
                    ],
                  ),
                ),
              ),

              // Tombol bawah
              Container(
                padding: const EdgeInsets.all(16),
                color: const Color(0xFFF6F7F2),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSearching || provider.isLoadingIngredients
                        ? null
                        : _searchRecipes,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1F7A4C),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFF9BB9A4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: Text(
                      _isSearching ? 'Searching...' : 'Find Recipes',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}