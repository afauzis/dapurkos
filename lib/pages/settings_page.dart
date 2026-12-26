import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../services/auth_service.dart';
import '../state/favorite_provider.dart';
import '../state/recipe_library_provider.dart';
import 'modified_notes_page.dart';
import 'offline_recipes_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const Color _bgMint = Color(0xFFF2F8F4);
  static const Color _primaryGreen = Color(0xFF0F9D63);
  static const Color _textDark = Color(0xFF1F2923);
  static const Color _textMuted = Color(0xFF6B7770);
  static const Color _softGreen = Color(0xFFE1F2EA);

  static const String _keyNotif = 'pref_notif_enabled';
  static const String _keyOfflineMode = 'pref_offline_mode';
  static const String _keyLastSync = 'pref_last_sync';

  bool _isSyncing = false;
  bool _notifEnabled = true;
  bool _offlineMode = true;
  String _lastSyncText = 'Belum disinkronkan';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _notifEnabled = prefs.getBool(_keyNotif) ?? true;
      _offlineMode = prefs.getBool(_keyOfflineMode) ?? true;
      _lastSyncText = prefs.getString(_keyLastSync) ?? 'Belum disinkronkan';
    });
  }

  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  void _openModifiedNotesPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ModifiedNotesPage(),
      ),
    );
  }

  void _openOfflineCachePage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OfflineRecipesPage(),
      ),
    );
  }

  Future<void> _syncNow() async {
    setState(() => _isSyncing = true);
    try {
      final favProvider = context.read<FavoriteProvider>();
      final libProvider = context.read<RecipeLibraryProvider>();
      await libProvider.loadLocalData();

      await Future.delayed(const Duration(milliseconds: 600));

      final now = DateTime.now();
      final hh = now.hour.toString().padLeft(2, '0');
      final mm = now.minute.toString().padLeft(2, '0');
      final syncLabel = 'Sinkronisasi terakhir: Hari ini $hh:$mm';
      await _saveString(_keyLastSync, syncLabel);

      if (!mounted) return;
      setState(() => _lastSyncText = syncLabel);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sinkronisasi selesai (${favProvider.favorites.length} favorit diperiksa)',
          ),
          backgroundColor: _primaryGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal sinkronisasi: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _showEditNameDialog(User? user) async {
    if (user == null) return;
    final controller = TextEditingController(text: user.displayName ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah Nama Profil'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nama Lengkap',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved == true && controller.text.trim().isNotEmpty) {
      await user.updateDisplayName(controller.text.trim());
      await user.reload();
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nama profil berhasil diperbarui'),
            backgroundColor: _primaryGreen,
          ),
        );
      }
    }
  }

  Future<void> _showOfflineSettingsDialog() async {
    bool tempOffline = _offlineMode;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Pengaturan & Offline Mode'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Simpan Offline Otomatis'),
                subtitle: const Text(
                  'Resep favorit tetap bisa dibuka tanpa internet (SQLite).',
                  style: TextStyle(fontSize: 12),
                ),
                value: tempOffline,
                activeThumbColor: _primaryGreen,
                onChanged: (val) {
                  setDialogState(() => tempOffline = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;

    await _saveBool(_keyOfflineMode, tempOffline);
    if (!mounted) return;
    setState(() => _offlineMode = tempOffline);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tempOffline
              ? 'Mode offline otomatis diaktifkan'
              : 'Mode offline otomatis dinonaktifkan',
        ),
        backgroundColor: _primaryGreen,
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text('Yakin ingin keluar dari akun DapurKos?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService().signOut();
    }
  }

  Widget _buildStatItem(
    String value,
    String label,
    Color titleColor,
    Color mutedColor, {
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: mutedColor,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final favProvider = context.watch<FavoriteProvider>();
    final favoriteCount = favProvider.favorites.length;
    final modifiedNotesCount = favProvider.favorites
        .where((item) => item.catatanModifikasi.trim().isNotEmpty)
        .length;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : _bgMint;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : _textDark;
    final mutedColor = isDark ? Colors.white70 : _textMuted;
    final borderSide = BorderSide(
      color: isDark ? Colors.white12 : const Color(0xFFE1ECE4),
    );

    return Container(
      color: bgColor,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            Text(
              'Akun Saya',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 16),

            // Kartu Profil
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.fromBorderSide(borderSide),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: _primaryGreen,
                    child: Icon(Icons.person, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName?.isNotEmpty == true
                              ? user!.displayName!
                              : 'Mahasiswa',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? 'belum login@dapurkos.id',
                          style: TextStyle(
                            fontSize: 12,
                            color: mutedColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Mahasiswa • Akun Terverifikasi',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ubah Nama',
                    onPressed: () => _showEditNameDialog(user),
                    icon: Icon(Icons.edit_outlined, size: 20, color: mutedColor),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Kartu Sinkronisasi Firestore
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.fromBorderSide(borderSide),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.cloud_done_outlined,
                        color: _primaryGreen,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Sinkronisasi Firestore ',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const Text(
                        'Aktif',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _primaryGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _lastSyncText,
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: Material(
                      color: _isSyncing
                          ? _primaryGreen.withValues(alpha: 0.7)
                          : _primaryGreen,
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: _isSyncing ? null : _syncNow,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: _isSyncing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Sinkronkan Sekarang',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3 Statistik
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.fromBorderSide(borderSide),
              ),
              child: Row(
                children: [
                  _buildStatItem(
                    '$favoriteCount',
                    'Resep Favorit',
                    textColor,
                    mutedColor,
                  ),
                  Container(
                    height: 36,
                    width: 1,
                    color: borderSide.color,
                  ),
                  _buildStatItem(
                    '$modifiedNotesCount',
                    'Catatan\nModifikasi',
                    textColor,
                    mutedColor,
                    onTap: _openModifiedNotesPage,
                  ),
                  Container(
                    height: 36,
                    width: 1,
                    color: borderSide.color,
                  ),
                  _buildStatItem(
                    '$favoriteCount',
                    'Resep Tersimpan\nOffline (SQLite)',
                    textColor,
                    mutedColor,
                    onTap: _openOfflineCachePage,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Daftar Menu
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.fromBorderSide(borderSide),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    secondary:
                        Icon(Icons.dark_mode_outlined, color: textColor),
                    title: Text(
                      'Mode Gelap (Dark Mode)',
                      style: TextStyle(fontSize: 14, color: textColor),
                    ),
                    value: isDark,
                    activeThumbColor: _primaryGreen,
                    onChanged: (val) async {
                      themeModeNotifier.value =
                          val ? ThemeMode.dark : ThemeMode.light;
                      await _saveBool(kPrefDarkMode, val);
                    },
                  ),
                  Divider(height: 1, color: borderSide.color),
                  ListTile(
                    leading: Icon(Icons.edit_note_rounded, color: textColor),
                    title: Text(
                      'Resep Catatan Modifikasi',
                      style: TextStyle(fontSize: 14, color: textColor),
                    ),
                    trailing: Icon(Icons.chevron_right, color: mutedColor),
                    onTap: _openModifiedNotesPage,
                  ),
                  Divider(height: 1, color: borderSide.color),
                  ListTile(
                    leading:
                        Icon(Icons.offline_pin_outlined, color: textColor),
                    title: Text(
                      'Pengaturan & Offline Mode',
                      style: TextStyle(fontSize: 14, color: textColor),
                    ),
                    trailing: Icon(Icons.chevron_right, color: mutedColor),
                    onTap: _showOfflineSettingsDialog,
                  ),
                  Divider(height: 1, color: borderSide.color),
                  SwitchListTile(
                    secondary: Icon(
                      Icons.notifications_none_rounded,
                      color: textColor,
                    ),
                    title: Text(
                      'Notifikasi Masak Hemat',
                      style: TextStyle(fontSize: 14, color: textColor),
                    ),
                    value: _notifEnabled,
                    activeThumbColor: _primaryGreen,
                    onChanged: (val) async {
                      final messenger = ScaffoldMessenger.of(context);
                      await _saveBool(_keyNotif, val);
                      if (!mounted) return;
                      setState(() => _notifEnabled = val);
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            val
                                ? 'Notifikasi masak hemat diaktifkan'
                                : 'Notifikasi masak hemat dimatikan',
                          ),
                          backgroundColor: _primaryGreen,
                        ),
                      );
                    },
                  ),
                  Divider(height: 1, color: borderSide.color),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.redAccent),
                    title: const Text(
                      'Keluar Akun',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: _confirmLogout,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _softGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'DapurKos v1.0.0',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _primaryGreen,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
