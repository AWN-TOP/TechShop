import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/auth/auth_provider.dart';
import 'features/cart/cart_provider.dart';
import 'features/notifications/push_notification_service.dart';
import 'features/wishlist/wishlist_provider.dart';
import 'core/settings_provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Configuration Firebase invalide : l'écran de configuration s'affiche.
  }
  if (Firebase.apps.isEmpty) {
    runApp(const SetupRequiredApp());
    return;
  }
  if (!kIsWeb) {
    try {
      FirebaseFirestore.instance.settings =
          const Settings(persistenceEnabled: true, cacheSizeBytes: 100 * 1024 * 1024);
    } catch (_) {}
  }
  var onboardingDone = false;
  try {
    final prefs = await SharedPreferences.getInstance();
    onboardingDone = prefs.getBool('onboarding_done') ?? false;
  } catch (_) {}
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ProxyProvider2<AuthProvider, SettingsProvider, PushNotificationService>(
          create: (_) => PushNotificationService()..initialize(),
          update: (_, auth, settings, service) {
            final notifications =
                service ?? (PushNotificationService()..initialize());
            notifications.updateUser(auth.user, settings);
            return notifications;
          },
        ),
      ],
      child: AWNApp(showOnboarding: !onboardingDone),
    ),
  );
}
