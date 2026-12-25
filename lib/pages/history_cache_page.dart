import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class HistoryCachePage extends StatefulWidget {
  final String recipeId;
  final String recipeName;

  const HistoryCachePage({
    super.key,
    required this.recipeId,
    required this.recipeName,
  });

  @override
  State<HistoryCachePage> createState() => _HistoryCachePageState();
}

class _HistoryCachePageState extends State<HistoryCachePage> {
  final _apiService = ApiService();
  final _commentController = TextEditingController();
  int _rating = 5;
  bool _isSending = false;

  @override
  void dispose() {
    _commentController.dispose();
    _apiService.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tulis ulasanmu terlebih dahulu')),
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      final success = await _apiService.submitReview(
        recipeId: widget.recipeId,
        recipeName: widget.recipeName,
        comment: comment,
        rating: _rating,
      );
      if (!mounted) return;
      if (success) {
        _commentController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ulasan berhasil dikirim (simulasi POST API)!'),
            backgroundColor: AppTheme.primaryGreen,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengirim ulasan.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ulasan Resep')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.recipeName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text('Rating', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (index) {
              final starValue = index + 1;
              return IconButton(
                onPressed: _isSending
                    ? null
                    : () => setState(() => _rating = starValue),
                icon: Icon(
                  starValue <= _rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: Colors.amber,
                  size: 32,
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          const Text(
            'Catatan / Ulasan',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _commentController,
            enabled: !_isSending,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Bagaimana rasa dan estimasi biayanya?',
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isSending ? null : _submitReview,
            child: _isSending
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Kirim Ulasan'),
          ),
        ],
      ),
    );
  }
}