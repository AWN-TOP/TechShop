import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_palette.dart';
import '../core/app_strings.dart';
import '../core/constants.dart';
import '../features/admin/admin_screen.dart';
import '../features/auth/auth_provider.dart';
import '../features/cart/cart_provider.dart';
import '../features/cart/cart_screen.dart';
import '../features/catalog/catalog_screen.dart';
import '../features/orders/orders_screen.dart';
import '../features/profile/profile_screen.dart';

class HomeShell extends StatelessWidget {
  final int index;
  const HomeShell({super.key, this.index = 0});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();
    final palette = context.palette;
    final isAdmin = auth.isAdmin;

    final pages = <Widget>[
      const CatalogScreen(),
      const CartScreen(),
      const OrdersScreen(),
      const ProfileScreen(),
      if (isAdmin) const AdminScreen(),
    ];

    final safeIndex = index < pages.length ? index : 0;

    final routes = <String>[
      '/catalog',
      '/cart',
      '/orders',
      '/profile',
      if (isAdmin) '/admin',
    ];

    final items = <_NavItemData>[
      _NavItemData(
        icon: Icons.home_rounded,
        outlineIcon: Icons.home_outlined,
        label: tr(context, 'nav_shop'),
      ),
      _NavItemData(
        icon: Icons.shopping_bag_rounded,
        outlineIcon: Icons.shopping_bag_outlined,
        label: tr(context, 'nav_cart'),
        badge: cart.itemCount,
      ),
      _NavItemData(
        icon: Icons.receipt_long_rounded,
        outlineIcon: Icons.receipt_long_outlined,
        label: tr(context, 'nav_orders'),
      ),
      _NavItemData(
        icon: Icons.person_rounded,
        outlineIcon: Icons.person_outline_rounded,
        label: tr(context, 'nav_profile'),
      ),
      if (isAdmin)
        _NavItemData(
          icon: Icons.admin_panel_settings_rounded,
          outlineIcon: Icons.admin_panel_settings_outlined,
          label: tr(context, 'nav_admin'),
        ),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final slide = Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(safeIndex),
          child: pages[safeIndex],
        ),
      ),
      extendBody: true,
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 10),
        child: Center(
          heightFactor: 1,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            height: 58,
            decoration: BoxDecoration(
              color: palette.card.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: palette.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _NavButton(
                        data: items[i],
                        index: i,
                        active: i == safeIndex,
                        onTap: () {
                          if (i != safeIndex) context.go(routes[i]);
                        },
                      ),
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

class _NavItemData {
  final IconData icon;
  final IconData outlineIcon;
  final String label;
  final int badge;

  _NavItemData({
    required this.icon,
    required this.outlineIcon,
    required this.label,
    this.badge = 0,
  });
}

class _NavButton extends StatelessWidget {
  final _NavItemData data;
  final int index;
  final bool active;
  final VoidCallback onTap;

  const _NavButton({
    required this.data,
    required this.index,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final activeColor = palette.text;
    return Semantics(
      button: true,
      label: data.label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedScale(
                scale: active ? 1.0 : 0.92,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    active ? data.icon : data.outlineIcon,
                    key: ValueKey(active),
                    size: 24,
                    color: active ? activeColor : palette.faint,
                  ),
                ),
              ),
              if (data.badge > 0)
                Positioned(
                  right: -6,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4, vertical: 1),
                    decoration: const BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${data.badge}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
