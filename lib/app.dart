import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/catalog/models/product.dart';
import 'features/catalog/product_detail_screen.dart';
import 'shared/home_shell.dart';

class TechShopApp extends StatefulWidget {
  const TechShopApp({super.key});

  @override
  State<TechShopApp> createState() => _TechShopAppState();
}

class _TechShopAppState extends State<TechShopApp> {
  GoRouter? _router;

  GoRouter _buildRouter(AuthProvider auth) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: auth,
      redirect: (context, state) {
        final location = state.matchedLocation;
        final loggedIn = auth.isAuthenticated;
        final isAuthRoute = location == '/login' || location == '/register';
        if (!loggedIn) return isAuthRoute ? null : '/login';
        if (isAuthRoute || location == '/') return '/catalog';
        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          redirect: (_, _) => auth.isAuthenticated ? '/catalog' : '/login',
        ),
        GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
        GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
        GoRoute(
          path: '/catalog',
          builder: (_, _) => const HomeShell(index: 0),
        ),
        GoRoute(
          path: '/product/:id',
          builder: (context, state) {
            final product = state.extra as Product?;
            if (product == null) {
              return const Scaffold(
                body: Center(child: Text('Produit introuvable')),
              );
            }
            return ProductDetailScreen(product: product);
          },
        ),
        GoRoute(
          path: '/cart',
          builder: (_, _) => const HomeShell(index: 1),
        ),
        GoRoute(
          path: '/orders',
          builder: (_, _) => const HomeShell(index: 2),
        ),
        GoRoute(
          path: '/profile',
          builder: (_, _) => const HomeShell(index: 3),
        ),
        GoRoute(
          path: '/admin',
          builder: (_, _) => const HomeShell(index: 4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    _router ??= _buildRouter(auth);
    return MaterialApp.router(
      title: 'TechShop',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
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
      theme: buildAppTheme(),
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
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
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
