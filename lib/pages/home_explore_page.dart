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

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        indicatorColor: AppTheme.primaryGreen.withValues(alpha: 0.18),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppTheme.primaryGreen),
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

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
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
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Budget Hari Ini: Rp15.000',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? Colors.amber.shade300
                          : Colors.orange.shade800,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const CircleAvatar(
                backgroundColor: AppTheme.primaryGreen,
                child: Icon(Icons.person, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Search Bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Cari resep hemat (telur, mi, tempe...)',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.tune, color: AppTheme.primaryGreen),
                onPressed: () {},
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Banner Promo
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryGreen, AppTheme.primaryDarkGreen],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Masak Lezat\nTanpa Bikin Kantong Jebol!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryGreen,
                    minimumSize: const Size(120, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: const Text('Lihat Resep →'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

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
                  selectedColor: AppTheme.primaryGreen,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.white : AppTheme.textDark),
                  ),
                  backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
                  side: BorderSide(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.4),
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
          const SizedBox(height: 20),

          // Rekomendasi Resep Hemat
          const Text(
            'Rekomendasi Resep Hemat',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
