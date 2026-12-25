import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart' hide FirebaseService;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'services/firebase_service.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'auth_gate.dart';
import 'state/favorite_provider.dart';

// Tambahan untuk fitur resep
import 'state/recipe_provider.dart';
import 'state/recipe_library_provider.dart';
import 'services/api_service.dart';

final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.light);

    final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint('FCM background: ${message.notification?.title}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await FirebaseService().initMessaging(
    uid: FirebaseAuth.instance.currentUser?.uid,
    onForegroundMessage: (message) {
      final title = message.notification?.title ?? 'Notifikasi DapurKos';
      final body = message.notification?.body ?? '';
      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text('$title${body.isNotEmpty ? ': $body' : ''}')),
      );
    },
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final favProvider = FavoriteProvider();
            favProvider.bindUser(FirebaseAuth.instance.currentUser?.uid);
            FirebaseAuth.instance.authStateChanges().listen((user) {
              favProvider.bindUser(user?.uid);
            });
            return favProvider;
          },
        ),

        // Provider untuk fitur resep
        ChangeNotifierProvider(
          create: (_) => RecipeProvider(ApiService()),
        ),
        ChangeNotifierProvider(
          create: (_) => RecipeLibraryProvider()..loadLocalData(),
        ),
      ],
      child: const DapurKosApp(),
    ),
  );
}

class DapurKosApp extends StatelessWidget {
  const DapurKosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'DapurKos',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: scaffoldMessengerKey,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          themeAnimationDuration: Duration.zero,
          home: const AuthGate(),
        );
      },
    );
  }
}
