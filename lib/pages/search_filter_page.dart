import 'package:flutter/material.dart';

import 'recommended_recipes_page.dart';

class _IngredientOption {
  final String name;
  final String group;
  final String labelId;

  const _IngredientOption({
    required this.name,
    required this.group,
    required this.labelId,
  });
}

class SearchFilterPage extends StatefulWidget {
  final String? initialIngredient;

  const SearchFilterPage({
    super.key,
    this.initialIngredient,
  });

  @override
  State<SearchFilterPage> createState() => _SearchFilterPageState();
}

class _SearchFilterPageState extends State<SearchFilterPage> {
  static const Color _bgCream = Color(0xFFF6F7F2);
  static const Color _primaryGreen = Color(0xFF237A4B);
  static const Color _darkGreen = Color(0xFF0F9D63);
  static const Color _bannerGreen = Color(0xFFE1EFE6);
  static const Color _textDark = Color(0xFF1F2923);
  static const Color _mutedText = Color(0xFF6B7770);

  static const List<_IngredientOption> _allIngredients = [
    // Protein
    _IngredientOption(name: 'Egg', group: 'Protein', labelId: 'Telur'),
    _IngredientOption(name: 'Chicken', group: 'Protein', labelId: 'Ayam'),
    _IngredientOption(name: 'Tofu', group: 'Protein', labelId: 'Tahu / Tempe'),
    _IngredientOption(name: 'Lentils', group: 'Protein', labelId: 'Kacang Lentil'),
    _IngredientOption(name: 'Beef', group: 'Protein', labelId: 'Daging Sapi'),

    // Carbohydrates
    _IngredientOption(name: 'Rice', group: 'Carbohydrates', labelId: 'Nasi'),
    _IngredientOption(
      name: 'Noodles',
      group: 'Carbohydrates',
      labelId: 'Mie Instan',
    ),
    _IngredientOption(name: 'Bread', group: 'Carbohydrates', labelId: 'Roti'),
    _IngredientOption(name: 'Potato', group: 'Carbohydrates', labelId: 'Kentang'),

    // Vegetables & Seasonings
    _IngredientOption(
      name: 'Garlic',
      group: 'Vegetables & Seasonings',
      labelId: 'Bawang Putih',
    ),
    _IngredientOption(
      name: 'Onion',
      group: 'Vegetables & Seasonings',
      labelId: 'Bawang Merah',
    ),
    _IngredientOption(
      name: 'Tomato',
      group: 'Vegetables & Seasonings',
      labelId: 'Tomat',
    ),
    _IngredientOption(
      name: 'Spinach',
      group: 'Vegetables & Seasonings',
      labelId: 'Bayam',
    ),
  ];

  final TextEditingController _searchController = TextEditingController();
  String? _selectedIngredient;
  String _query = '';

  @override
  void initState() {
    super.initState();
    final incoming = widget.initialIngredient?.trim();
    if (incoming != null && incoming.isNotEmpty) {
      if (incoming.toLowerCase() == 'tempeh') {
        _selectedIngredient = 'Tofu';
      } else {
        _selectedIngredient = incoming;
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetSelection() {
    setState(() {
      _selectedIngredient = null;
      _query = '';
      _searchController.clear();
    });
  }

  void _findRecipes() {
    final chosen = _selectedIngredient;
    if (chosen == null || chosen.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Pilih satu bahan terlebih dahulu.'),
          ),
        );
      return;
    }

    final match = _allIngredients.where(
      (item) => item.name.toLowerCase() == chosen.toLowerCase(),
    );
    final displayTitle = match.isNotEmpty
        ? 'Resep ${match.first.labelId} ($chosen)'
        : 'Resep $chosen';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecommendedRecipesPage(
          ingredient: chosen,
          title: displayTitle,
        ),
      ),
    );
  }

  Map<String, List<_IngredientOption>> _groupedIngredients() {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _allIngredients
        : _allIngredients.where((item) {
            return item.name.toLowerCase().contains(q) ||
                item.labelId.toLowerCase().contains(q) ||
                item.group.toLowerCase().contains(q);
          }).toList();

    final map = <String, List<_IngredientOption>>{};
    for (final item in filtered) {
      map.putIfAbsent(item.group, () => []).add(item);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : _bgCream;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : _textDark;
    final borderColor = isDark ? Colors.white12 : const Color(0xFFDDE5DF);
    final accentGreen = isDark ? _darkGreen : _primaryGreen;
    final hasSelection =
        _selectedIngredient != null && _selectedIngredient!.isNotEmpty;

    final grouped = _groupedIngredients();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        elevation: 0,
        title: const Text(
          'Filter Recipes by Ingredients',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                // Info banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1B3326) : _bannerGreen,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.kitchen_outlined,
                        color: accentGreen,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Choose one ingredient you have. We will find recipes that contain that ingredient.',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.white70 : _primaryGreen,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Search available ingredients
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _query = val),
                  decoration: InputDecoration(
                    hintText: 'Search available ingredients...',
                    hintStyle: const TextStyle(color: _mutedText, fontSize: 14),
                    prefixIcon: const Icon(Icons.search, color: _mutedText),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close, color: _mutedText),
                          )
                        : null,
                    filled: true,
                    fillColor: cardColor,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: accentGreen),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Header Available Ingredients + Reset
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Available Ingredients',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    TextButton(
                      onPressed: _resetSelection,
                      child: Text(
                        'Reset',
                        style: TextStyle(
                          color: accentGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const Text(
                  'Select one ingredient',
                  style: TextStyle(fontSize: 12, color: _mutedText),
                ),
                const SizedBox(height: 14),

                if (grouped.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'Bahan "$_query" tidak ditemukan.',
                        style: const TextStyle(color: _mutedText),
                      ),
                    ),
                  )
                else
                  ...grouped.entries.map((entry) {
                    final groupName = entry.key;
                    final items = entry.value;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          groupName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: accentGreen,
                          ),
                        ),
                        const SizedBox(height: 10),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 2.35,
                          ),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final selected = _selectedIngredient?.toLowerCase() ==
                                item.name.toLowerCase();

                            return InkWell(
                              onTap: () => setState(
                                () => _selectedIngredient = item.name,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? (isDark
                                          ? const Color(0xFF1B3326)
                                          : _bannerGreen)
                                      : cardColor,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected ? accentGreen : borderColor,
                                    width: selected ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      selected
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_unchecked,
                                      size: 20,
                                      color: selected ? accentGreen : _mutedText,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: selected
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          color: textColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                    );
                  }),
              ],
            ),
          ),

          // Tombol bawah Find Recipes
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _findRecipes,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hasSelection
                        ? accentGreen
                        : accentGreen.withValues(alpha: 0.55),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Find Recipes',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}