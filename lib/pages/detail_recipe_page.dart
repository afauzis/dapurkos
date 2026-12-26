import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/favorite_model.dart';
import '../models/recipe_model.dart';
import '../state/favorite_provider.dart';
import '../state/recipe_provider.dart';
import '../theme/app_theme.dart';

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
  bool _togglingFavorite = false;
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

  String get _effectiveRecipeId {
    final fromWidget = widget.recipeId.trim();
    if (fromWidget.isNotEmpty) return fromWidget;
    return _recipeData?.id.trim() ?? '';
  }

  String get _resolvedRecipeId {
    final id = _recipe.id.trim();
    if (id.isNotEmpty) return id;
    return _effectiveRecipeId;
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

  RecipeModel _mergeRecipe(RecipeModel? base, RecipeModel? incoming) {
    final id = (incoming?.id.trim().isNotEmpty == true)
        ? incoming!.id.trim()
        : ((base?.id.trim().isNotEmpty == true)
            ? base!.id.trim()
            : _effectiveRecipeId);

    final name = (incoming?.name.trim().isNotEmpty == true)
        ? incoming!.name.trim()
        : ((base?.name.trim().isNotEmpty == true)
            ? base!.name.trim()
            : 'Detail Resep');

    final category = (incoming?.category.trim().isNotEmpty == true &&
            incoming!.category != '-')
        ? incoming.category.trim()
        : ((base?.category.trim().isNotEmpty == true)
            ? base!.category.trim()
            : '-');

    final area =
        (incoming?.area.trim().isNotEmpty == true && incoming!.area != '-')
            ? incoming.area.trim()
            : ((base?.area.trim().isNotEmpty == true)
                ? base!.area.trim()
                : '-');

    final instructions = (incoming?.instructions.trim().isNotEmpty == true)
        ? incoming!.instructions
        : (base?.instructions ?? '');

    final thumbnail = (incoming?.thumbnail.trim().isNotEmpty == true)
        ? incoming!.thumbnail.trim()
        : (base?.thumbnail ?? '');

    final ingredients = (incoming?.ingredients.isNotEmpty == true)
        ? incoming!.ingredients
        : (base?.ingredients ?? const <String>[]);

    return RecipeModel(
      id: id,
      name: name,
      category: category,
      area: area,
      instructions: instructions,
      thumbnail: thumbnail,
      ingredients: ingredients,
    );
  }

  Future<void> _initLibraryAndNote() async {
    final favProvider = context.read<FavoriteProvider>();
    if (!mounted) return;

    final id = _effectiveRecipeId;
    if (id.isEmpty) return;

    final matches =
        favProvider.favorites.where((item) => item.idMeal.trim() == id).toList();
    if (matches.isEmpty) return;

    final fav = matches.first;
    if (!_loadedInitialNote) {
      _noteController.text = fav.catatanModifikasi;
      _loadedInitialNote = true;
    }

    setState(() {
      _recipeData = _mergeRecipe(_recipeData, fav.toRecipeModel());
    });
  }

  Future<void> _loadFullDetailIfNeeded({bool forceRefresh = false}) async {
    final id = _effectiveRecipeId;
    if (id.isEmpty) return;

    final current = _recipeData;
    final hasCompleteContent = current != null &&
        current.instructions.trim().isNotEmpty &&
        current.ingredients.isNotEmpty;

    if (!forceRefresh && hasCompleteContent) return;

    setState(() {
      _isLoadingDetail = true;
      _detailNotice = null;
    });

    final recipeProvider = context.read<RecipeProvider>();
    final fetched = await recipeProvider.loadDetail(id, fallback: current);
    if (!mounted) return;

    final merged = _mergeRecipe(current, fetched);
    final hasLocalContent = merged.instructions.trim().isNotEmpty ||
        merged.ingredients.isNotEmpty;

    setState(() {
      _recipeData = merged;
      if (recipeProvider.status == RecipeStatus.timeout ||
          recipeProvider.status == RecipeStatus.error) {
        _detailNotice = hasLocalContent
            ? 'Mode offline: menampilkan bahan & langkah dari penyimpanan lokal.'
            : (recipeProvider.errorMessage ??
                'Tidak ada koneksi internet. Periksa koneksi kamu.');
      } else {
        _detailNotice = null;
      }
      _isLoadingDetail = false;
    });

    if (hasLocalContent) {
      final favProvider = context.read<FavoriteProvider>();
      if (favProvider.isFavorite(id)) {
        try {
          await favProvider.addFavorite(
            FavoriteModel.fromRecipe(
              merged,
              catatanModifikasi: _noteController.text.trim(),
            ),
          );
        } catch (e, st) {
          debugPrint('Gagal update cache favorit ($id): $e\n$st');
        }
      }
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite() async {
    if (_togglingFavorite) return;
    final recipe = _recipe;
    final recipeId = _resolvedRecipeId;
    if (recipeId.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('ID resep tidak valid')),
        );
      return;
    }

    final favProvider = context.read<FavoriteProvider>();
    final wasFav = favProvider.isFavorite(recipeId);

    setState(() => _togglingFavorite = true);
    try {
      await favProvider.toggleFavorite(recipe);
      if (!mounted) return;
      final nowFav = favProvider.isFavorite(recipeId);
      final isAdded = nowFav != wasFav ? nowFav : !wasFav;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              isAdded ? 'Ditambahkan ke Favorit' : 'Dihapus dari Favorit',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    } catch (e, st) {
      debugPrint('Gagal toggleFavorite($recipeId): $e\n$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Gagal memperbarui favorit: $e')),
        );
    } finally {
      if (mounted) setState(() => _togglingFavorite = false);
    }
  }

  Future<void> _saveModification({String? overrideNote}) async {
    final recipe = _recipe;
    final recipeId = _resolvedRecipeId;
    if (recipeId.isEmpty) return;

    setState(() => _savingNote = true);
    try {
      final favProvider = context.read<FavoriteProvider>();
      final note = (overrideNote ?? _noteController.text).trim();

      await favProvider.addFavorite(
        FavoriteModel.fromRecipe(recipe, catatanModifikasi: note),
      );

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
    } catch (e, st) {
      debugPrint('Gagal simpan catatan($recipeId): $e\n$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Gagal menyimpan catatan: $e')),
        );
    } finally {
      if (mounted) setState(() => _savingNote = false);
    }
  }

  Future<void> _clearModification() async {
    _noteController.clear();
    await _saveModification(overrideNote: '');
  }

  Future<bool> _hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('example.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> _openReviewSheet(BuildContext context) async {
    final recipe = _recipe;
    final reviewController = TextEditingController();
    int rating = 5;
    String? feedbackText;
    bool isFeedbackError = false;
    bool isSubmitting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final theme = Theme.of(modalContext);
            final isDark = theme.brightness == Brightness.dark;
            final fieldFill = isDark
                ? AppTheme.darkBg.withValues(alpha: 0.7)
                : const Color(0xFFF6F7F2);
            final accentGreen =
                isDark ? const Color(0xFF58C99A) : const Color(0xFF1F7A4C);

            void notifyOffline(String msg) {
              if (!modalContext.mounted) return;
              setModalState(() {
                isFeedbackError = true;
                feedbackText = msg;
              });
              ScaffoldMessenger.maybeOf(context)
                ?..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(msg),
                    duration: const Duration(seconds: 2),
                  ),
                );
            }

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
                isSubmitting = true;
                isFeedbackError = false;
                feedbackText = null;
              });

              final online = await _hasInternetConnection();
              if (!modalContext.mounted) return;

              if (!online) {
                setModalState(() => isSubmitting = false);
                notifyOffline(
                  'Pengiriman gagal. Periksa koneksi internet kamu',
                );
                return;
              }

              try {
                final provider = context.read<RecipeProvider>();
                final ok = await provider
                    .submitReview(
                      recipeId: recipe.id.isNotEmpty ? recipe.id : '0',
                      recipeName: recipe.name,
                      comment: comment,
                      rating: rating,
                    )
                    .timeout(const Duration(seconds: 8));

                if (!modalContext.mounted) return;

                if (ok) {
                  reviewController.clear();
                  setModalState(() {
                    isSubmitting = false;
                    isFeedbackError = false;
                    feedbackText = provider.reviewMessage ??
                        'Ulasan berhasil dikirim (simulasi POST).';
                  });
                  ScaffoldMessenger.maybeOf(context)
                    ?..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Ulasan berhasil dikirim'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                } else {
                  final msg = provider.reviewMessage ??
                      provider.errorMessage ??
                      'Pengiriman gagal. Periksa koneksi internet kamu';
                  final isTimeoutMsg = msg.toLowerCase().contains('timeout') ||
                      msg.toLowerCase().contains('waktu');
                  setModalState(() => isSubmitting = false);
                  notifyOffline(
                    isTimeoutMsg
                        ? 'Pengiriman gagal. Periksa koneksi internet kamu'
                        : msg,
                  );
                }
              } on TimeoutException {
                if (!modalContext.mounted) return;
                setModalState(() => isSubmitting = false);
                notifyOffline(
                  'Pengiriman gagal. Periksa koneksi internet kamu',
                );
              } catch (_) {
                if (!modalContext.mounted) return;
                setModalState(() => isSubmitting = false);
                notifyOffline(
                  'Pengiriman gagal. Periksa koneksi internet kamu',
                );
              }
            }

            final bottomInset = MediaQuery.viewInsetsOf(modalContext).bottom;

            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: bottomInset + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kirim Ulasan Resep',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: rating,
                    decoration: InputDecoration(
                      labelText: 'Rating',
                      filled: true,
                      fillColor: fieldFill,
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
                        : (value) => setModalState(() => rating = value ?? 5),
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
                      fillColor: fieldFill,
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
                            : accentGreen,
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
                        backgroundColor: accentGreen,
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      reviewController.dispose();
    });
  }

  List<String> _instructionSteps(String raw) {
    final normalized = raw.replaceAll('\r\n', '\n').trim();
    if (normalized.isEmpty) return const [];
    final lines = normalized
        .split(RegExp(r'\n+|\r+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    return lines.length > 1 ? lines : [normalized];
  }

  Widget _fallbackBanner({required bool isDark, required Color accent}) {
    return Container(
      height: 220,
      width: double.infinity,
      color: isDark ? const Color(0xFF234A37) : const Color(0xFFE1ECE4),
      alignment: Alignment.center,
      child: Icon(Icons.restaurant, size: 54, color: accent),
    );
  }

  Widget _metaChip({
    required IconData icon,
    required String label,
    required bool isDark,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF234A37) : const Color(0xFFE1F0E5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Color surfaceBg,
    required Color titleColor,
    required Color accentColor,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: accentColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    final scaffoldBg = isDark ? AppTheme.darkBg : const Color(0xFFF6F7F2);
    final surfaceBg = isDark ? AppTheme.darkCard : Colors.white;
    final fieldFill = isDark
        ? AppTheme.darkBg.withValues(alpha: 0.7)
        : const Color(0xFFF6F7F2);
    final accentGreen =
        isDark ? const Color(0xFF58C99A) : const Color(0xFF1F7A4C);
    final mutedText =
        isDark ? const Color(0xFFA7B8AE) : const Color(0xFF5A655E);

    final recipe = _recipe;
    final recipeId = _resolvedRecipeId;
    final favProvider = context.watch<FavoriteProvider>();
    final isFav = recipeId.isNotEmpty && favProvider.isFavorite(recipeId);
    final favMatch = favProvider.favorites
        .where((item) => item.idMeal.trim() == recipeId)
        .toList();
    final savedMod = (favMatch.isNotEmpty &&
            favMatch.first.catatanModifikasi.trim().isNotEmpty)
        ? favMatch.first
        : null;
    final steps = _instructionSteps(recipe.instructions);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Text(recipe.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        backgroundColor: surfaceBg,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: isFav ? 'Hapus dari Favorit' : 'Simpan ke Favorit',
            onPressed: _togglingFavorite ? null : _toggleFavorite,
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? const Color(0xFFD9383A) : colorScheme.onSurface,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadFullDetailIfNeeded(forceRefresh: true),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: recipe.thumbnail.isNotEmpty
                    ? Image.network(
                        recipe.thumbnail,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _fallbackBanner(isDark: isDark, accent: accentGreen),
                      )
                    : _fallbackBanner(isDark: isDark, accent: accentGreen),
              ),
              const SizedBox(height: 14),
              if (_isLoadingDetail) ...[
                LinearProgressIndicator(color: accentGreen),
                const SizedBox(height: 10),
              ],
              if (_detailNotice != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF4A3D16)
                        : const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _detailNotice!,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFFFE599)
                          : const Color(0xFF856404),
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      recipe.name,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _togglingFavorite ? null : _toggleFavorite,
                    icon: Icon(
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFav ? const Color(0xFFD9383A) : accentGreen,
                      size: 20,
                    ),
                    label: Text(
                      isFav ? 'Favorit' : 'Simpan',
                      style: TextStyle(
                        color: isFav ? const Color(0xFFD9383A) : accentGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _metaChip(
                    icon: Icons.category_outlined,
                    label: recipe.category.isEmpty ? '-' : recipe.category,
                    isDark: isDark,
                    accent: accentGreen,
                  ),
                  _metaChip(
                    icon: Icons.public_outlined,
                    label: recipe.area.isEmpty ? '-' : recipe.area,
                    isDark: isDark,
                    accent: accentGreen,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _sectionCard(
                title: 'Bahan & Takaran',
                icon: Icons.shopping_basket_outlined,
                surfaceBg: surfaceBg,
                titleColor: colorScheme.onSurface,
                accentColor: accentGreen,
                child: recipe.ingredients.isEmpty
                    ? Text(
                        _isLoadingDetail
                            ? 'Memuat daftar bahan...'
                            : 'Daftar bahan belum tersedia.',
                        style: TextStyle(color: mutedText),
                      )
                    : Column(
                        children: recipe.ingredients
                            .map(
                              (item) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 5),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Icon(
                                        Icons.circle,
                                        size: 7,
                                        color: accentGreen,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        item,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: colorScheme.onSurface,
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
              _sectionCard(
                title: 'Langkah Pembuatan',
                icon: Icons.format_list_numbered_rounded,
                surfaceBg: surfaceBg,
                titleColor: colorScheme.onSurface,
                accentColor: accentGreen,
                child: steps.isEmpty
                    ? Text(
                        _isLoadingDetail
                            ? 'Memuat langkah pembuatan...'
                            : 'Langkah pembuatan belum tersedia.',
                        style: TextStyle(color: mutedText),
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
                                  decoration: BoxDecoration(
                                    color: accentGreen,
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
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.45,
                                      color: colorScheme.onSurface,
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
              _sectionCard(
                title: 'Modifikasi / Catatan Pribadi',
                icon: Icons.edit_note_rounded,
                surfaceBg: surfaceBg,
                titleColor: colorScheme.onSurface,
                accentColor: accentGreen,
                trailing: savedMod == null
                    ? null
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: savedMod.isSynced
                              ? (isDark
                                  ? const Color(0xFF234A37)
                                  : const Color(0xFFE1F0E5))
                              : (isDark
                                  ? const Color(0xFF4A3D16)
                                  : const Color(0xFFFFF3CD)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          savedMod.isSynced ? 'Synced' : 'Lokal',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: savedMod.isSynced
                                ? (isDark
                                    ? const Color(0xFF8BE0B8)
                                    : const Color(0xFF237A4B))
                                : (isDark
                                    ? const Color(0xFFFFE599)
                                    : const Color(0xFF856404)),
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
                        fillColor: fieldFill,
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
                            onPressed:
                                _savingNote ? null : () => _saveModification(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentGreen,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 11),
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
                                vertical: 11,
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
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openReviewSheet(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accentGreen,
                    side: BorderSide(color: accentGreen),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.rate_review_outlined, size: 18),
                  label: const Text('Tulis / Kirim Ulasan'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}