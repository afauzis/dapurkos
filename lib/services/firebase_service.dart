import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../models/favorite_model.dart';
import '../models/user_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore;
  final FirebaseMessaging _messaging;

  FirebaseService({
    FirebaseFirestore? firestore,
    FirebaseMessaging? messaging,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _messaging = messaging ?? FirebaseMessaging.instance;

  Future<void> saveUserProfile(UserModel user) async {
    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(user.toFirestore(), SetOptions(merge: true));
  }

  CollectionReference<Map<String, dynamic>> _favoritesRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('favorites');
  }

  Future<void> upsertFavorite(String uid, FavoriteModel favorite) async {
    await _favoritesRef(uid).doc(favorite.idMeal).set(favorite.toFirestore());
  }

  Future<void> deleteFavorite(String uid, String idMeal) async {
    await _favoritesRef(uid).doc(idMeal).delete();
  }

  Stream<List<FavoriteModel>> streamFavorites(String uid) {
    return _favoritesRef(uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FavoriteModel.fromFirestore(doc.data(), docId: doc.id))
              .toList(),
        );
  }

  Future<String?> initMessaging({
    void Function(RemoteMessage message)? onForegroundMessage,
    void Function(RemoteMessage message)? onMessageOpened,
  }) async {
    try {
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await _messaging.getToken();
      debugPrint('FCM initialized (jangan simpan token ke GitHub/laporan).');
      if (kDebugMode && token != null) {
        debugPrint('FCM Token (debug): $token');
      }

      FirebaseMessaging.onMessage.listen((message) {
        if (onForegroundMessage != null) {
          onForegroundMessage(message);
        }
      });

      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        if (onMessageOpened != null) {
          onMessageOpened(message);
        }
      });

      return token;
    } catch (e) {
      debugPrint('FCM gagal diinisialisasi: $e');
      return null;
    }
  }
}
