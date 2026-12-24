import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_card.dart';
import 'favorites_page.dart';
import 'settings_page.dart';

class HomeExplorePage extends StatefulWidget {
  const HomeExplorePage({super.key});

  @override
  State<HomeExplorePage> createState() => _HomeExplorePageState();
}

class _HomeExplorePageState extends State<HomeExplorePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [
      _ExploreTab(),
      FavoritesPage(),
      SettingsPage(),
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        indicatorColor:
            isDark ? const Color(0xFF283A30) : AppTheme.softMint,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon:
                Icon(Icons.home_rounded, color: AppTheme.primaryGreen),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon:
                Icon(Icons.favorite_rounded, color: AppTheme.primaryGreen),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon:
                Icon(Icons.person_rounded, color: AppTheme.primaryGreen),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _ExploreTab extends StatefulWidget {
  const _ExploreTab();

  @override
  State<_ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<_ExploreTab> {
  final List<String> _bahanList = const [
    'Telur',
    'Mi Instan',
    'Tempe',
    'Tahu',
    'Nasi',
    'Sosis',
  ];
  String? _selectedBahan;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderCream =
        isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE3DDD1);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          // Header Sapaan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Halo, Anak Kos! 👋',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF283A30)
                          : AppTheme.softMint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Budget Hari Ini: Rp15.000',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? const Color(0xFF9CD4B2)
                            : AppTheme.primaryDarkGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor:
                      isDark ? const Color(0xFF283A30) : AppTheme.softMint,
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Search Bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Cari resep hemat (telur, mi, tempe...)',
              hintStyle: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white54 : AppTheme.textMuted,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppTheme.textMuted,
              ),
              suffixIcon: Container(
                margin: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF283A30) : AppTheme.softMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: AppTheme.primaryGreen,
                  ),
                  onPressed: () {},
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Banner Promo
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.primaryGreen, AppTheme.primaryDarkGreen],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Masak Lezat\nTanpa Bikin Kantong Jebol!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          height: 1.3,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.lightBg,
                          foregroundColor: AppTheme.primaryDarkGreen,
                          elevation: 0,
                          minimumSize: const Size(124, 38),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Lihat Resep →',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.restaurant_menu_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Pilihan Bahan Cepat
          const Text(
            'Pilih Bahan yang Ada',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _bahanList.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final bahan = _bahanList[index];
                final isSelected = _selectedBahan == bahan;
                return ChoiceChip(
                  label: Text(bahan),
                  selected: isSelected,
                  showCheckmark: false,
                  selectedColor: AppTheme.primaryGreen,
                  backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.white : AppTheme.textDark),
                  ),
                  side: BorderSide(
                    color: isSelected ? AppTheme.primaryGreen : borderCream,
                  ),
                  onSelected: (selected) {
                    setState(() {
                      _selectedBahan = selected ? bahan : null;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 22),

          // Rekomendasi Resep Hemat
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Rekomendasi Resep Hemat',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Lihat semua',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? const Color(0xFF9CD4B2)
                      : AppTheme.primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.85,
            children: const [
              RecipeCard(
                title: 'Nasi Goreng Tanggal Tua',
                subtitle: 'Rp 8.000',
                rating: '4.8',
              ),
              RecipeCard(
                title: 'Telur Dadar Krispi Sambal',
                subtitle: 'Rp 6.000',
                rating: '4.8',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
