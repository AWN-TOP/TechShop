import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/settings_provider.dart';
import 'core/theme.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/complete_profile_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/catalog/models/product.dart';
import 'features/catalog/product_detail_screen.dart';
import 'features/checkout/checkout_screen.dart';
import 'features/notifications/notification_settings_screen.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/notifications/push_notification_service.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/profile/addresses_screen.dart';
import 'features/profile/profile_info_screen.dart';
import 'features/profile/profile_screens.dart';
import 'features/profile/returns_screen.dart';
import 'features/profile/wallet_screen.dart';
import 'features/wishlist/wishlist_screen.dart';
import 'features/contact/contact_screen.dart';
import 'features/configurator/configurator_screen.dart';
import 'features/services/services_screen.dart';
import 'shared/home_shell.dart';

class AWNApp extends StatefulWidget {
  final bool showOnboarding;
  const AWNApp({super.key, this.showOnboarding = false});

  @override
  State<AWNApp> createState() => _AWNAppState();
}

class _AWNAppState extends State<AWNApp> {
  GoRouter? _router;

  Page<void> _fadePage(GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.035, 0.015),
              end: Offset.zero,
            ).animate(curved),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.992, end: 1).animate(curved),
              child: child,
            ),
          ),
        );
      },
    );
  }

  GoRouter _buildRouter(AuthProvider auth) {
    return GoRouter(
      initialLocation: widget.showOnboarding ? '/onboarding' : '/',
      refreshListenable: auth,
      redirect: (context, state) {
        final location = state.matchedLocation;
        final loggedIn = auth.isAuthenticated;
        final isAuthRoute = location == '/login' || location == '/register';
        final isOnboarding = location == '/onboarding';
        if (isOnboarding) return null;
        if (!loggedIn) return isAuthRoute ? null : '/login';
        if (auth.profileLoading) return location == '/' ? null : '/';
        if (auth.needsProfileCompletion) {
          return location == '/complete-profile' ? null : '/complete-profile';
        }
        if (location == '/complete-profile') return '/catalog';
        if (isAuthRoute || location == '/') return '/catalog';
        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
        ),
        GoRoute(
          path: '/onboarding',
          pageBuilder: (context, state) =>
              _fadePage(state, const OnboardingScreen()),
        ),
        GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
        GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
        GoRoute(
          path: '/complete-profile',
          builder: (_, _) => const CompleteProfileScreen(),
        ),
        GoRoute(path: '/catalog', builder: (_, _) => const HomeShell(index: 0)),
        GoRoute(
          path: '/product/:id',
          pageBuilder: (context, state) {
            final product = state.extra as Product?;
            if (product == null) {
              return _fadePage(
                state,
                const Scaffold(
                  body: Center(child: Text('Produit introuvable')),
                ),
              );
            }
            return _fadePage(state, ProductDetailScreen(product: product));
          },
        ),
        GoRoute(path: '/cart', builder: (_, _) => const HomeShell(index: 1)),
        GoRoute(path: '/orders', builder: (_, _) => const HomeShell(index: 2)),
        GoRoute(
          path: '/checkout',
          pageBuilder: (context, state) =>
              _fadePage(state, const CheckoutScreen()),
        ),
        GoRoute(
          path: '/wishlist',
          pageBuilder: (context, state) =>
              _fadePage(state, const WishlistScreen()),
        ),
        GoRoute(path: '/profile', builder: (_, _) => const HomeShell(index: 3)),
        GoRoute(
          path: '/profile/info',
          pageBuilder: (context, state) =>
              _fadePage(state, const ProfileInfoScreen()),
        ),
        GoRoute(
          path: '/services',
          pageBuilder: (context, state) =>
              _fadePage(state, const ServicesScreen()),
        ),
        GoRoute(
          path: '/configurator',
          pageBuilder: (context, state) =>
              _fadePage(state, const ConfiguratorScreen()),
        ),
        GoRoute(
          path: '/contact',
          pageBuilder: (context, state) =>
              _fadePage(state, const ContactScreen()),
        ),
        GoRoute(
          path: '/profile/payment',
          pageBuilder: (context, state) =>
              _fadePage(state, const PaymentMethodsScreen()),
        ),
        GoRoute(
          path: '/profile/wallet',
          pageBuilder: (context, state) =>
              _fadePage(state, const WalletScreen()),
        ),
        GoRoute(
          path: '/profile/addresses',
          pageBuilder: (context, state) =>
              _fadePage(state, const AddressesScreen()),
        ),
        GoRoute(
          path: '/profile/returns',
          pageBuilder: (context, state) =>
              _fadePage(state, const ReturnsScreen()),
        ),
        GoRoute(
          path: '/notifications',
          pageBuilder: (context, state) =>
              _fadePage(state, const NotificationsScreen()),
        ),
        GoRoute(
          path: '/profile/notifications',
          pageBuilder: (context, state) =>
              _fadePage(state, const NotificationSettingsScreen()),
        ),
        GoRoute(
          path: '/profile/preferences',
          pageBuilder: (context, state) =>
              _fadePage(state, const PreferencesScreen()),
        ),
        GoRoute(
          path: '/profile/language',
          pageBuilder: (context, state) =>
              _fadePage(state, const LanguageScreen()),
        ),
        GoRoute(
          path: '/profile/location',
          pageBuilder: (context, state) =>
              _fadePage(state, const LocationScreen()),
        ),
        GoRoute(
          path: '/profile/help',
          pageBuilder: (context, state) => _fadePage(state, const HelpScreen()),
        ),
        GoRoute(
          path: '/profile/faq',
          pageBuilder: (context, state) => _fadePage(state, const FaqScreen()),
        ),
        GoRoute(path: '/admin', builder: (_, _) => const HomeShell(index: 4)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    context.watch<PushNotificationService>();
    _router ??= _buildRouter(auth);
    return MaterialApp.router(
      title: 'AWN',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: settings.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 350),
      themeAnimationCurve: Curves.easeInOut,
      locale: settings.locale,
      supportedLocales: const [Locale('fr'), Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: _router,
    );
  }
}

class SetupRequiredApp extends StatelessWidget {
  const SetupRequiredApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 56,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Configuration Firebase requise',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Pour activer l\'authentification et la base de données :',
                  ),
                  const SizedBox(height: 12),
                  const SelectableText(
                    '1. Créer un projet sur console.firebase.google.com\n'
                    '2. Activer Authentication (Email/Mot de passe)\n'
                    '3. Activer Cloud Firestore\n'
                    '4. Installer FlutterFire CLI :\n'
                    '   dart pub global activate flutterfire_cli\n'
                    '5. Générer la configuration :\n'
                    '   flutterfire configure',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
