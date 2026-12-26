import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/firebase_service.dart';
import '../models/recipe_model.dart';
import '../pages/search_page.dart';
import '../state/recipe_provider.dart';
import 'detail_recipe_page.dart';
import 'favorites_page.dart';
import 'recommended_recipes_page.dart';
import 'search_filter_page.dart';
import 'settings_page.dart';

class BahanItem {
  final String nama;
  final String mealDbIngredient;
  final String gambar;
  final Color color;

  const BahanItem({
    required this.nama,
    required this.mealDbIngredient,
    required this.gambar,
    required this.color,
  });
}

class ResepItem {
  final String id;
  final String judul;
  final String kategori;
  final String area;
  final String gambar;

  const ResepItem({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.area,
    required this.gambar,
  });

  factory ResepItem.fromRecipeModel(RecipeModel model) {
    return ResepItem(
      id: model.id,
      judul: model.name,
      kategori: model.category.isNotEmpty ? model.category : 'Resep',
      area: model.area.isNotEmpty ? model.area : 'TheMealDB',
      gambar: model.thumbnail,
    );
  }

  RecipeModel toRecipeModel() {
    return RecipeModel(
      id: id,
      name: judul,
      category: kategori,
      area: area,
      instructions: '',
      thumbnail: gambar,
      ingredients: const [],
    );
  }
}

class HomeExplorePage extends StatefulWidget {
  const HomeExplorePage({super.key});

  @override
  State<HomeExplorePage> createState() => _HomeExplorePageState();
}

class _HomeExplorePageState extends State<HomeExplorePage> {
  static const Color _bgMint = Color(0xFFF2F8F4);
  static const Color _primaryGreen = Color(0xFF0F9D63);
  static const Color _textDark = Color(0xFF1F2923);
  static const Color _textMuted = Color(0xFF6B7770);
  static const Color _softGreen = Color(0xFFE1F2EA);

  int _selectedIndex = 0;

  final List<BahanItem> _bahanList = const [
    BahanItem(
      nama: 'Telur',
      mealDbIngredient: 'Egg',
      gambar: 'assets/images/telur_icon.jpg',
      color: Color(0xFFFFECB3),
    ),
    BahanItem(
      nama: 'Mie Instan',
      mealDbIngredient: 'Noodles',
      gambar: 'assets/images/mie_icon.jpg',
      color: Color(0xFFFFE0B2),
    ),
    BahanItem(
      nama: 'Tempe',
      mealDbIngredient: 'Tofu',
      gambar: 'assets/images/tempe_icon.jpg',
      color: Color(0xFFD7CCC8),
    ),
    BahanItem(
      nama: 'Tahu',
      mealDbIngredient: 'Tofu',
      gambar: 'assets/images/tahu_icon.jpg',
      color: Color(0xFFFFF9C4),
    ),
    BahanItem(
      nama: 'Ayam',
      mealDbIngredient: 'Chicken',
      gambar: 'assets/images/ayam_icon.jpg',
      color: Color(0xFFFFCDD2),
    ),
  ];

  List<RecipeModel> _dashboardRecipes = const [];
  bool _isLoadingDashboard = false;
  bool _requestedDashboard = false;
  String? _dashboardError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadDashboardRecipes();
    });
  }

  Future<void> _loadDashboardRecipes({bool force = false}) async {
    if (!force && _requestedDashboard && _dashboardRecipes.isNotEmpty) return;
    _requestedDashboard = true;

    setState(() {
      _isLoadingDashboard = true;
      _dashboardError = null;
    });

    try {
      final provider = context.read<RecipeProvider>();
      if (!force) {
        final existing = provider.recipes.take(2).toList();
        if (existing.length == 2) {
          if (!mounted) return;
          setState(() => _dashboardRecipes = existing);
          return;
        }
      }

      final fetched = await provider.searchRecipesForPreview('Chicken');
      if (!mounted) return;
      setState(() {
        _dashboardRecipes = fetched.take(2).toList();
        if (_dashboardRecipes.isEmpty) {
          _dashboardError = 'Belum ada resep dari TheMealDB.';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _dashboardError = 'Gagal memuat rekomendasi dari TheMealDB.';
      });
    } finally {
      if (mounted) setState(() => _isLoadingDashboard = false);
    }
  }

  void _bukaHalamanCari() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchPage()),
    );
  }

  void _cariResepDariBahan(String ingredient) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchPage(initialIngredient: ingredient),
      ),
    );
  }

  void _bukaFilterBahan({String? initialIngredient}) {
    final ingredient =
        (initialIngredient == null || initialIngredient.trim().isEmpty)
            ? null
            : initialIngredient.trim();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchFilterPage(initialIngredient: ingredient),
      ),
    );
  }

  void _bukaRekomendasiResep() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RecommendedRecipesPage()),
    );
  }

  void _bukaDetailResep(ResepItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailRecipePage(
          recipeId: item.id,
          initialRecipe: item.toRecipeModel(),
        ),
      ),
    );
  }

  void _showNotificationsSheet(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: ValueListenableBuilder(
              valueListenable: fcmNotificationsNotifier,
              builder: (context, notifications, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Notifikasi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : _textDark,
                          ),
                        ),
                        if (notifications.isNotEmpty)
                          TextButton(
                            onPressed: () => fcmNotificationsNotifier.value = [],
                            child: const Text('Hapus semua'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (notifications.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Column(
                            children: [
                              Icon(
                                Icons.notifications_off_outlined,
                                size: 40,
                                color: isDark ? Colors.white38 : Colors.grey,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Belum ada notifikasi baru',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 240),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: notifications.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final item = notifications[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.notifications_active_outlined,
                                color: _primaryGreen,
                              ),
                              title: Text(
                                item['title'] ?? '',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : _textDark,
                                ),
                              ),
                              subtitle: Text(
                                item['body'] ?? '',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[700],
                                ),
                              ),
                              trailing: Text(
                                item['time'] ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryGreen,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          setState(() => _selectedIndex = 2);
                        },
                        child: const Text('Atur Notifikasi di Akun Saya'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _gambarResep(
    String path, {
    double? width,
    double? height,
    BoxShape shape = BoxShape.rectangle,
    BorderRadius? borderRadius,
    double iconSize = 32,
  }) {
    final isNetwork = path.startsWith('http://') || path.startsWith('https://');
    final fallback = Container(
      width: width,
      height: height,
      color: _softGreen,
      alignment: Alignment.center,
      child: Icon(
        Icons.restaurant,
        color: _primaryGreen,
        size: iconSize,
      ),
    );

    final image = isNetwork
        ? Image.network(
            path,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
          )
        : Image.asset(
            path,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
          );

    if (shape == BoxShape.circle) {
      return ClipOval(child: image);
    }
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: image,
    );
  }

  Widget _buildBannerPromo() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: double.infinity,
        height: 158,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.62,
                heightFactor: 1,
                child: Image.asset(
                  'assets/images/nasi_goreng.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: _primaryGreen,
                  ),
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [0.0, 0.42, 0.68, 1.0],
                  colors: [
                    Color(0xFF0A8754),
                    Color(0xFF0F9D63),
                    Color(0x8C0F9D63),
                    Color(0x000F9D63),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Masak Lezat\nTanpa Bikin\nKantong Jebol! 🔥',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: _bukaRekomendasiResep,
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Text(
                          'Lihat Resep',
                          style: TextStyle(
                            color: _primaryGreen,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRekomendasiSection(List<ResepItem> previewRekomendasi) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final titleColor = isDark ? Colors.white : _textDark;

    if (_isLoadingDashboard && previewRekomendasi.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: CircularProgressIndicator(color: _primaryGreen),
        ),
      );
    }

    if (previewRekomendasi.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              _dashboardError ?? 'Belum ada rekomendasi dari TheMealDB.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _textMuted, fontSize: 13),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _loadDashboardRecipes(force: true),
              style: OutlinedButton.styleFrom(
                foregroundColor: _primaryGreen,
                side: const BorderSide(color: _primaryGreen),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: previewRekomendasi.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.80,
      ),
      itemBuilder: (context, index) {
        final resep = previewRekomendasi[index];
        return GestureDetector(
          onTap: () => _bukaDetailResep(resep),
          child: Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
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
                    _gambarResep(
                      resep.gambar,
                      height: 115,
                      width: double.infinity,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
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
                          color: _primaryGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          resep.kategori,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resep.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.public_outlined,
                            color: _primaryGreen,
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              resep.area,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: _textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBerandaContent(List<ResepItem> previewRekomendasi) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : _textDark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final userName = FirebaseAuth.instance.currentUser?.displayName;
    final displayName =
        (userName != null && userName.trim().isNotEmpty) ? userName : 'Sobat Kos';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, $displayName! 👋',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _softGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '💰 Budget Hari Ini: Rp15.000',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _primaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    ValueListenableBuilder(
                      valueListenable: fcmNotificationsNotifier,
                      builder: (context, notifications, _) {
                        final count = notifications.length;
                        return IconButton(
                          onPressed: () => _showNotificationsSheet(isDark),
                          icon: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                Icons.notifications_none_rounded,
                                color: isDark ? Colors.white70 : _textDark,
                              ),
                              if (count > 0)
                                Positioned(
                                  right: -3,
                                  top: -3,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 16,
                                      minHeight: 16,
                                    ),
                                    child: Text(
                                      count > 9 ? '9+' : '$count',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _selectedIndex = 2),
                      child: const CircleAvatar(
                        radius: 20,
                        backgroundColor: _softGreen,
                        child: Icon(Icons.person, color: _primaryGreen),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? Colors.white12 : const Color(0xFFE1ECE4),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _bukaHalamanCari,
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded, color: _textMuted),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Cari resep hemat (telur, mi, tem...)',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _textMuted,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => _bukaFilterBahan(),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _softGreen,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: _primaryGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _buildBannerPromo(),
            const SizedBox(height: 24),

            Text(
              'Pilih Bahan yang Ada',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 86,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _bahanList.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final item = _bahanList[index];
                  return GestureDetector(
                    onTap: () => _cariResepDariBahan(item.mealDbIngredient),
                    child: Column(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: item.color,
                            shape: BoxShape.circle,
                          ),
                          child: _gambarResep(
                            item.gambar,
                            width: 58,
                            height: 58,
                            shape: BoxShape.circle,
                            iconSize: 24,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.nama,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: titleColor,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rekomendasi Resep Hemat',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
                TextButton(
                  onPressed: _bukaRekomendasiResep,
                  child: const Text(
                    'Lihat Semua >',
                    style: TextStyle(
                      color: _primaryGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            _buildRekomendasiSection(previewRekomendasi),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final providerRecipes = context.watch<RecipeProvider>().recipes;
    final sourceModels = _dashboardRecipes.isNotEmpty
        ? _dashboardRecipes
        : providerRecipes;

    final previewRekomendasi =
        sourceModels.take(2).map(ResepItem.fromRecipeModel).toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : _bgMint,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildBerandaContent(previewRekomendasi),
          const FavoritesPage(),
          const SettingsPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: _primaryGreen,
        unselectedItemColor: const Color(0xFF8A948E),
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border_rounded),
            label: 'Favorit',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
