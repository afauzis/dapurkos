import 'package:flutter/material.dart';
import '../pages/search_page.dart';
import 'favorites_page.dart';

class BahanItem {
  final String nama;
  final String gambar;
  final Color color;

  const BahanItem({
    required this.nama,
    required this.gambar,
    required this.color,
  });
}

class ResepItem {
  final String judul;
  final String harga;
  final String rating;
  final String waktu;
  final String gambar;

  const ResepItem({
    required this.judul,
    required this.harga,
    required this.rating,
    required this.waktu,
    required this.gambar,
  });
}

class HomeExplorePage extends StatefulWidget {
  const HomeExplorePage({super.key});

  @override
  State<HomeExplorePage> createState() => _HomeExplorePageState();
}

class _HomeExplorePageState extends State<HomeExplorePage> {
  int _selectedIndex = 0;

  final List<BahanItem> _bahanList = const [
    BahanItem(
      nama: 'Telur',
      gambar: 'assets/images/telur_icon.jpg',
      color: Color(0xFFFFECB3),
    ),
    BahanItem(
      nama: 'Mie Instan',
      gambar: 'assets/images/mie_icon.jpg',
      color: Color(0xFFFFE0B2),
    ),
    BahanItem(
      nama: 'Tempe',
      gambar: 'assets/images/tempe_icon.jpg',
      color: Color(0xFFD7CCC8),
    ),
    BahanItem(
      nama: 'Tahu',
      gambar: 'assets/images/tahu_icon.jpg',
      color: Color(0xFFFFF9C4),
    ),
    BahanItem(
      nama: 'Ayam',
      gambar: 'assets/images/ayam_icon.jpg',
      color: Color(0xFFFFCDD2),
    ),
  ];

  final List<ResepItem> _resepRekomendasi = const [
    ResepItem(
      judul: 'Nasi Goreng Tanggal Tua',
      harga: 'Rp 8.000',
      rating: '4.8',
      waktu: '10 Menit',
      gambar: 'assets/images/nasi_goreng.jpg',
    ),
    ResepItem(
      judul: 'Telur Dadar Krispi Sambal',
      harga: 'Rp 6.000',
      rating: '4.8',
      waktu: '12 Menit',
      gambar: 'assets/images/telur_dadar.png',
    ),
  ];

  void _bukaHalamanPencarian() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SearchFilterPage()),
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
    final image = Image.asset(
      path,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        color: const Color(0xFFE1ECE4),
        alignment: Alignment.center,
        child: Icon(
          Icons.restaurant,
          color: const Color(0xFF237A4B),
          size: iconSize,
        ),
      ),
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
            // Foto nasi goreng memenuhi sisi kanan banner
            Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.62,
                heightFactor: 1,
                child: Image.asset(
                  'assets/images/nasi_goreng.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFF1F7A4C),
                  ),
                ),
              ),
            ),

            // Gradasi hijau pekat di kiri, memudar halus ke kanan
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [0.0, 0.42, 0.68, 1.0],
                  colors: [
                    Color(0xFF0E7A48),
                    Color(0xFF138B53),
                    Color(0x8C18985C),
                    Color(0x0018985C),
                  ],
                ),
              ),
            ),

            // Teks & tombol di sisi kiri
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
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
                  ElevatedButton(
                    onPressed: _bukaHalamanPencarian,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF128A52),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Lihat Resep',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Halo, Rika Aprilia! 👋',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2923),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE1F0E5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '💰 Budget Hari Ini: Rp15.000',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF237A4B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: Color(0xFF2D5E40),
                        ),
                      ),
                      const CircleAvatar(
                        radius: 20,
                        backgroundColor: Color(0xFFD5E8DA),
                        child: Icon(Icons.person, color: Color(0xFF237A4B)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              GestureDetector(
                onTap: _bukaHalamanPencarian,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, color: Colors.grey),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Cari resep hemat (telur, mi, tem...)',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE1F0E5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: Color(0xFF237A4B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              _buildBannerPromo(),
              const SizedBox(height: 24),

              const Text(
                'Pilih Bahan yang Ada',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2923),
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
                      onTap: _bukaHalamanPencarian,
                      child: Column(
                        children: [
                          // Full gambar lingkaran tanpa padding/ring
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
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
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
                  const Text(
                    'Rekomendasi Resep Hemat',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2923),
                    ),
                  ),
                  TextButton(
                    onPressed: _bukaHalamanPencarian,
                    child: const Text(
                      'Lihat Semua >',
                      style: TextStyle(
                        color: Color(0xFF237A4B),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _resepRekomendasi.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.80,
                ),
                itemBuilder: (context, index) {
                  final resep = _resepRekomendasi[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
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
                                  color: const Color(0xFF1F7A4C),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  resep.harga,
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
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    resep.rating,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.timer_outlined,
                                    color: Colors.grey,
                                    size: 13,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    resep.waktu,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesPage()),
            );
            return;
          }
          setState(() => _selectedIndex = index);
        },
        selectedItemColor: const Color(0xFF1F7A4C),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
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