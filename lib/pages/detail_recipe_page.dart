import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../state/recipe_provider.dart';
import '../models/favorite_model.dart';
import '../state/favorite_provider.dart';

class DetailRecipePage extends StatefulWidget {
  final String recipeId;
  final RecipeModel? initialRecipe;

  const DetailRecipePage({
    super.key,
    required this.recipeId,
    this.initialRecipe,
  });

  @override
  State<DetailRecipePage> createState() => _DetailRecipePageState();
}

class _DetailRecipePageState extends State<DetailRecipePage> {
  late final TextEditingController _noteController;

  RecipeModel? _recipeData;
  bool _isLoadingDetail = false;
  String? _detailNotice;
  bool _savingNote = false;
  bool _loadedInitialNote = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
    _recipeData = widget.initialRecipe;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _initLibraryAndNote();
      _loadFullDetailIfNeeded();
    });
  }

  Future<void> _initLibraryAndNote() async {
    final favProvider = context.read<FavoriteProvider>();
    if (!mounted || _loadedInitialNote) return;
    final match = favProvider.favorites
        .where((item) => item.idMeal == _effectiveRecipeId)
        .toList();
    if (match.isNotEmpty) {
      _noteController.text = match.first.catatanModifikasi;
    }
    _loadedInitialNote = true;
  }

  Future<void> _loadFullDetailIfNeeded() async {
    final current = _recipeData;
    final hasCompleteContent = current != null &&
        current.instructions.trim().isNotEmpty &&
        current.ingredients.isNotEmpty;

    if (hasCompleteContent && _effectiveRecipeId.isNotEmpty) {
      return;
    }

    if (_effectiveRecipeId.isEmpty) return;

    setState(() {
      _isLoadingDetail = true;
      _detailNotice = null;
    });

    final recipeProvider = context.read<RecipeProvider>();
    final fetched = await recipeProvider.loadDetail(
      _effectiveRecipeId,
      fallback: current,
    );

    if (!mounted) return;

    setState(() {
      if (fetched != null) {
        _recipeData = RecipeModel(
          id: fetched.id.isNotEmpty ? fetched.id : _effectiveRecipeId,
          name: fetched.name.isNotEmpty
              ? fetched.name
              : (current?.name ?? 'Detail Resep'),
          category: (fetched.category.isNotEmpty && fetched.category != '-')
              ? fetched.category
              : (current?.category ?? '-'),
          area: (fetched.area.isNotEmpty && fetched.area != '-')
              ? fetched.area
              : (current?.area ?? '-'),
          instructions: fetched.instructions.isNotEmpty
              ? fetched.instructions
              : (current?.instructions ?? ''),
          thumbnail: fetched.thumbnail.isNotEmpty
              ? fetched.thumbnail
              : (current?.thumbnail ?? ''),
          ingredients: fetched.ingredients.isNotEmpty
              ? fetched.ingredients
              : (current?.ingredients ?? const []),
        );
      }

      if (recipeProvider.status == RecipeStatus.timeout ||
          recipeProvider.status == RecipeStatus.error) {
        _detailNotice = recipeProvider.errorMessage ??
            'Menampilkan data tersimpan sementara.';
      }
      _isLoadingDetail = false;
    });
  }

  String get _effectiveRecipeId {
    final fromWidget = widget.recipeId.trim();
    if (fromWidget.isNotEmpty) return fromWidget;
    return _recipeData?.id.trim() ?? '';
  }

  RecipeModel get _recipe {
    return _recipeData ??
        RecipeModel(
          id: _effectiveRecipeId,
          name: 'Detail Resep',
          category: '-',
          area: '-',
          instructions: '',
          thumbnail: '',
          ingredients: const [],
        );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite() async {
    final recipe = _recipe;
    if (recipe.id.trim().isEmpty) return;

    final favProvider = context.read<FavoriteProvider>();
    final wasFav = favProvider.isFavorite(recipe.id);
    await favProvider.toggleFavorite(recipe);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            !wasFav ? 'Ditambahkan ke Favorit' : 'Dihapus dari Favorit',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _saveModification() async {
    final recipe = _recipe;
    if (recipe.id.trim().isEmpty) return;

    setState(() => _savingNote = true);
    try {
      final favProvider = context.read<FavoriteProvider>();
      final note = _noteController.text.trim();

      if (!favProvider.isFavorite(recipe.id)) {
        await favProvider.addFavorite(
          FavoriteModel.fromRecipe(recipe).copyWith(catatanModifikasi: note),
        );
      } else {
        await favProvider.updateCatatan(recipe.id, note);
      }

      if (!mounted) return;
      FocusScope.of(context).unfocus();

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              note.isEmpty
                  ? 'Catatan modifikasi dihapus'
                  : 'Catatan modifikasi tersimpan',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    } finally {
      if (mounted) setState(() => _savingNote = false);
    }
  }

  Future<void> _clearModification() async {
    _noteController.clear();
    await _saveModification();
  }

  Future<void> _openReviewSheet(BuildContext context) async {
    final recipe = _recipe;
    final reviewController = TextEditingController();
    int rating = 5;
    String? feedbackText;
    bool isFeedbackError = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final provider = context.watch<RecipeProvider>();
            final isSubmitting = provider.isSubmittingReview;

            Future<void> submit() async {
              final comment = reviewController.text.trim();
              if (comment.isEmpty) {
                setModalState(() {
                  isFeedbackError = true;
                  feedbackText = 'Ulasan tidak boleh kosong.';
                });
                return;
              }

              setModalState(() {
                isFeedbackError = false;
                feedbackText = null;
              });

              try {
                final ok = await context.read<RecipeProvider>().submitReview(
                      recipeId: recipe.id.isNotEmpty ? recipe.id : '0',
                      recipeName: recipe.name,
                      comment: comment,
                      rating: rating,
                    );

                if (!context.mounted) return;

                if (ok) {
                  reviewController.clear();
                  setModalState(() {
                    isFeedbackError = false;
                    feedbackText = provider.reviewMessage ??
                        'Ulasan berhasil dikirim (simulasi POST).';
                  });
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Ulasan berhasil dikirim'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                } else {
                  final msg = provider.reviewMessage ??
                      provider.errorMessage ??
                      'Gagal mengirim ulasan.';
                  final isTimeoutMsg =
                      msg.toLowerCase().contains('timeout') ||
                          msg.toLowerCase().contains('waktu');
                  setModalState(() {
                    isFeedbackError = true;
                    feedbackText = isTimeoutMsg
                        ? 'Permintaan timeout. Periksa koneksi lalu coba lagi.'
                        : msg;
                  });
                }
              } on TimeoutException {
                if (!context.mounted) return;
                setModalState(() {
                  isFeedbackError = true;
                  feedbackText =
                      'Permintaan timeout. Periksa koneksi lalu coba lagi.';
                });
              } catch (_) {
                if (!context.mounted) return;
                setModalState(() {
                  isFeedbackError = true;
                  feedbackText = 'Terjadi kesalahan saat mengirim ulasan.';
                });
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kirim Ulasan Resep',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2923),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: rating,
                    decoration: InputDecoration(
                      labelText: 'Rating',
                      filled: true,
                      fillColor: const Color(0xFFF6F7F2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: [5, 4, 3, 2, 1]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text('$value / 5'),
                          ),
                        )
                        .toList(),
                    onChanged: isSubmitting
                        ? null
                        : (value) =>
                            setModalState(() => rating = value ?? 5),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: reviewController,
                    enabled: !isSubmitting,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Komentar ulasan',
                      hintText: 'Bagikan pengalaman memasak resep ini...',
                      filled: true,
                      fillColor: const Color(0xFFF6F7F2),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  if (feedbackText != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      feedbackText!,
                      style: TextStyle(
                        color: isFeedbackError
                            ? const Color(0xFFD9383A)
                            : const Color(0xFF1F7A4C),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isSubmitting ? null : submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F7A4C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        isSubmitting ? 'Mengirim...' : 'Kirim Ulasan',
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    reviewController.dispose();
  }

  List<String> _instructionSteps(String raw) {
    final normalized = raw.replaceAll('\r\n', '\n').trim();
    if (normalized.isEmpty) return const [];

    final splitLines = normalized
        .split(RegExp(r'\n+|\r+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (splitLines.length > 1) return splitLines;
    return [normalized];
  }

  @override
  Widget build(BuildContext context) {
    final recipe = _recipe;
    final favProvider = context.watch<FavoriteProvider>();
    final isFav = favProvider.isFavorite(recipe.id);
    final favMatch = favProvider.favorites
        .where((item) => item.idMeal == recipe.id)
        .toList();
    final savedMod = (favMatch.isNotEmpty &&
            favMatch.first.catatanModifikasi.trim().isNotEmpty)
        ? favMatch.first
        : null;
    final steps = _instructionSteps(recipe.instructions);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F2),
      appBar: AppBar(
        title: Text(
          recipe.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1F2923),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: isFav ? 'Hapus dari Favorit' : 'Simpan ke Favorit',
            onPressed: _toggleFavorite,
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? const Color(0xFFD9383A) : const Color(0xFF1F2923),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _recipeData = RecipeModel(
            id: recipe.id,
            name: recipe.name,
            category: recipe.category,
            area: recipe.area,
            instructions: '',
            thumbnail: recipe.thumbnail,
            ingredients: const [],
          );
          await _loadFullDetailIfNeeded();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Foto resep
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: recipe.thumbnail.isNotEmpty
                    ? Image.network(
                        recipe.thumbnail,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _fallbackBanner(),
                      )
                    : _fallbackBanner(),
              ),
              const SizedBox(height: 14),

              if (_isLoadingDetail) ...[
                const LinearProgressIndicator(color: Color(0xFF1F7A4C)),
                const SizedBox(height: 10),
              ],

              if (_detailNotice != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _detailNotice!,
                    style: const TextStyle(
                      color: Color(0xFF856404),
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Nama & tombol favorit
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      recipe.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2923),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _toggleFavorite,
                    icon: Icon(
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFav
                          ? const Color(0xFFD9383A)
                          : const Color(0xFF237A4B),
                      size: 20,
                    ),
                    label: Text(
                      isFav ? 'Favorit' : 'Simpan',
                      style: TextStyle(
                        color: isFav
                            ? const Color(0xFFD9383A)
                            : const Color(0xFF237A4B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Kategori & Asal/Area
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _metaChip(
                    icon: Icons.category_outlined,
                    label: recipe.category.isEmpty ? '-' : recipe.category,
                  ),
                  _metaChip(
                    icon: Icons.public_outlined,
                    label: recipe.area.isEmpty ? '-' : recipe.area,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Daftar bahan beserta takaran
              _sectionCard(
                title: 'Bahan & Takaran',
                icon: Icons.shopping_basket_outlined,
                child: recipe.ingredients.isEmpty
                    ? Text(
                        _isLoadingDetail
                            ? 'Memuat daftar bahan...'
                            : 'Daftar bahan belum tersedia.',
                        style: const TextStyle(color: Color(0xFF5A655E)),
                      )
                    : Column(
                        children: recipe.ingredients
                            .map(
                              (item) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 5),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding: EdgeInsets.only(top: 6),
                                      child: Icon(
                                        Icons.circle,
                                        size: 7,
                                        color: Color(0xFF1F7A4C),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        item,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF1F2923),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: 14),

              // Langkah pembuatan
              _sectionCard(
                title: 'Langkah Pembuatan',
                icon: Icons.format_list_numbered_rounded,
                child: steps.isEmpty
                    ? Text(
                        _isLoadingDetail
                            ? 'Memuat langkah pembuatan...'
                            : 'Langkah pembuatan belum tersedia.',
                        style: const TextStyle(color: Color(0xFF5A655E)),
                      )
                    : Column(
                        children: List.generate(steps.length, (index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF1F7A4C),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    steps[index],
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.45,
                                      color: Color(0xFF1F2923),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
              ),
              const SizedBox(height: 14),

              // Modifikasi / Catatan Pribadi
              _sectionCard(
                title: 'Modifikasi / Catatan Pribadi',
                icon: Icons.edit_note_rounded,
                trailing: savedMod == null
                    ? null
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: savedMod.isSynced
                              ? const Color(0xFFE1F0E5)
                              : const Color(0xFFFFF3CD),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          savedMod.isSynced ? 'Synced' : 'Lokal',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: savedMod.isSynced
                                ? const Color(0xFF237A4B)
                                : const Color(0xFF856404),
                          ),
                        ),
                      ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _noteController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText:
                            'Tulis perubahan bahan, takaran, atau tingkat pedas...',
                        filled: true,
                        fillColor: const Color(0xFFF6F7F2),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _savingNote ? null : _saveModification,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1F7A4C),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: _savingNote
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save_rounded, size: 18),
                            label: Text(
                              _savingNote ? 'Menyimpan...' : 'Simpan Catatan',
                            ),
                          ),
                        ),
                        if (savedMod != null) ...[
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: _savingNote ? null : _clearModification,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFD9383A),
                              side: const BorderSide(color: Color(0xFFD9383A)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                            ),
                            child: const Text('Hapus'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Kirim Ulasan (POST JSONPlaceholder via RecipeProvider)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openReviewSheet(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1F7A4C),
                    side: const BorderSide(color: Color(0xFF1F7A4C)),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.rate_review_outlined),
                  label: const Text(
                    'Kirim Ulasan Resep',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metaChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE1F0E5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFF237A4B)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF237A4B),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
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
          Row(
            children: [
              Icon(icon, color: const Color(0xFF1F7A4C), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2923),
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _fallbackBanner() {
    return Container(
      height: 220,
      width: double.infinity,
      color: const Color(0xFFE1ECE4),
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant,
        color: Color(0xFF237A4B),
        size: 52,
      ),
    );
  }
}