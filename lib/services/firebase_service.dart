
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../models/favorite_model.dart';
import '../models/user_model.dart';

final fcmNotificationsNotifier = ValueNotifier([]);
void addFcmNotification(RemoteMessage message) {
  final title = message.notification?.title ?? 'Notifikasi';
  final body = message.notification?.body ?? '';
  final time = TimeOfDay.now();
  final timeText =
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  fcmNotificationsNotifier.value = [
    {'title': title, 'body': body, 'time': timeText},
    ...fcmNotificationsNotifier.value,
  ];
}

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

  Future<void> upsertFavorite(
    String uid,
    FavoriteModel favorite,
  ) async {
    await _favoritesRef(uid)
        .doc(favorite.idMeal)
        .set(favorite.toFirestore());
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
              .map(
                (doc) => FavoriteModel.fromFirestore(
                  doc.data(),
                  docId: doc.id,
                ),
              )
              .toList(),
        );
  }
  Future<void> addReview({
    required String recipeId,
    required String recipeName,
    required String author,
    required int rating,
    required String comment,
    required String userId,
  }) async {
    await _firestore.collection('reviews').add({
      'recipeId': recipeId,
      'recipeName': recipeName,
      'author': author,
      'rating': rating,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
      'userId': userId,
    });
  }
  
  Future<void> saveMessagingId(String uid, String messagingId) async {
    await _firestore.collection('users').doc(uid).set(
      {
        'fcmToken': messagingId,
        'fcmUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> initMessaging({
    String? uid,
    void Function(RemoteMessage message)? onForegroundMessage,
    void Function(RemoteMessage message)? onMessageOpened,
  }) async {
    try {
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // Dengarkan Firebase Installation ID dan simpan ke Firestore.
      _messaging.onRegistered.listen(
        (installationId) async {
          debugPrint('FCM berhasil terdaftar: $installationId');
          if (uid != null && installationId.isNotEmpty) {
            await saveMessagingId(uid, installationId);
          }
        },
        onError: (error) {
          debugPrint('Gagal menerima Installation ID: $error');
        },
      );

      // Daftarkan aplikasi ke Firebase Messaging.
      await _messaging.register();

      // Tangani notifikasi saat aplikasi dalam kondisi foreground.
      FirebaseMessaging.onMessage.listen((message) {
        debugPrint('FCM foreground: ${message.notification?.title}');
        if (onForegroundMessage != null) {
          onForegroundMessage(message);
        }
      });

      // Tangani notifikasi saat aplikasi dibuka dari background.
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        debugPrint('FCM dibuka dari background: ${message.notification?.title}');
        if (onMessageOpened != null) {
          onMessageOpened(message);
        }
      });

      // Tangani notifikasi saat aplikasi dibuka dari kondisi terminated.
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint(
          'FCM dibuka dari terminated: ${initialMessage.notification?.title}',
        );
        if (onMessageOpened != null) {
          onMessageOpened(initialMessage);
        }
      }

      debugPrint('FCM berhasil diinisialisasi.');
    } catch (e) {
      debugPrint('FCM gagal diinisialisasi: $e');
    }
  }
}
