import 'package:flutter/material.dart';

class HasilResep {
  final String judul;
  final String gambar;

  const HasilResep({
    required this.judul,
    required this.gambar,
  });
}

class SearchFilterPage extends StatefulWidget {
  const SearchFilterPage({super.key});

  @override
  State<SearchFilterPage> createState() => _SearchFilterPageState();
}

class _SearchFilterPageState extends State<SearchFilterPage> {
  final TextEditingController _searchController = TextEditingController();

  final Map<String, Map<String, bool>> _bahanKategori = {
    'Protein': {
      'Telur Ayam': true,
      'Tempe': true,
      'Ayam Suwir': false,
      'Tahu': false,
    },
    'Karbo': {
      'Mie Instan': true,
      'Nasi Sisa': true,
      'Kentang': false,
    },
    'Bumbu & Sayur': {
      'Bawang Merah': true,
      'Cabai Rawit': true,
      'Sawi': false,
      'Kecap Manis': true,
    },
  };

  final List<HasilResep> _hasilResep = const [
    HasilResep(
      judul: 'Tumis Tempe Telur Orak Arik',
      gambar: 'assets/images/tempe_orek.jpg',
    ),
    HasilResep(
      judul: 'Mie Nyemek Anak Kos',
      gambar: 'assets/images/Mi_nyemekk.jpg',
    ),
  ];

  int get _jumlahDipilih {
    int count = 0;
    _bahanKategori.forEach((_, items) {
      items.forEach((_, selected) {
        if (selected) count++;
      });
    });
    return count;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F7F2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F2923)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Cari Resep Berdasarkan Bahan',
          style: TextStyle(
            color: Color(0xFF1F2923),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Kolom Ketik Bahan (tanpa Container border ganda)
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Ketik bahan yang tersedia di dapur...',
                      hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFF1F7A4C),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. Checklist Bahan Berdasarkan Kategori
                  const Text(
                    'Bahan yang Kamu Punya (Pilih)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1F2923),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._bahanKategori.entries.map((entry) {
                    final filteredBahan = entry.value.keys
                        .where(
                          (bahan) =>
                              query.isEmpty ||
                              bahan.toLowerCase().contains(query),
                        )
                        .toList();

                    if (filteredBahan.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF237A4B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          childAspectRatio: 3.8,
                          children: filteredBahan.map((bahan) {
                            return CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              activeColor: const Color(0xFF1F7A4C),
                              dense: true,
                              title: Text(
                                bahan,
                                style: const TextStyle(fontSize: 13),
                              ),
                              value: entry.value[bahan],
                              onChanged: (val) {
                                setState(() {
                                  _bahanKategori[entry.key]![bahan] =
                                      val ?? false;
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                      ],
                    );
                  }),

                  // 3. Ringkasan Bahan Terpilih & Kartu Resep
                  const Divider(height: 24),
                  Text(
                    '$_jumlahDipilih Bahan Terpilih - ${_hasilResep.length} Resep Ditemukan',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF1F7A4C),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 165,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _hasilResep.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final resep = _hasilResep[index];
                        return Container(
                          width: 150,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(14),
                                ),
                                child: Image.asset(
                                  resep.gambar,
                                  height: 100,
                                  width: 150,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    height: 100,
                                    width: 150,
                                    color: const Color(0xFFE1ECE4),
                                    child: const Icon(
                                      Icons.restaurant,
                                      color: Color(0xFF237A4B),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  resep.judul,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // 4. Tombol Bawah
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFFF6F7F2),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Menampilkan resep dari $_jumlahDipilih bahan terpilih',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1F7A4C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Tampilkan ${_hasilResep.length} Resep Hemat',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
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