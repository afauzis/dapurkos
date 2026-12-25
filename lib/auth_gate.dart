import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'pages/home_explore_page.dart';
import 'pages/login_page.dart';
import 'services/firebase_service.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final FirebaseService _firebaseService = FirebaseService();
  String? _initializedUid;

  Future<void> _onUserAuthenticated(User user) async {
    try {
      // Buat / perbarui dokumen user di Firestore begitu login/register berhasil
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
        {
          'uid': user.uid,
          'email': user.email ?? '',
          'displayName': user.displayName ?? '',
          'lastLoginAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      // Minta izin notifikasi dan simpan fcmToken ke users/{uid}
      await _firebaseService.initMessaging(
        uid: user.uid,
        onForegroundMessage: addFcmNotification,
        onMessageOpened: addFcmNotification,
      );
    } catch (e) {
      debugPrint('Gagal inisialisasi user/FCM: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user != null) {
          if (_initializedUid != user.uid) {
            _initializedUid = user.uid;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _onUserAuthenticated(user);
            });
          }
          return const HomeExplorePage();
        }

        _initializedUid = null;
        return const LoginPage();
      },
    );
  }
}