import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../features/admin/admin_screen.dart';
import '../features/auth/auth_provider.dart';
import '../features/cart/cart_provider.dart';
import '../features/cart/cart_screen.dart';
import '../features/catalog/catalog_screen.dart';
import '../features/orders/orders_screen.dart';
import '../features/profile/profile_screen.dart';

class HomeShell extends StatefulWidget {
  final int index;
  const HomeShell({super.key, this.index = 0});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();
    final isAdmin = auth.isAdmin;

    final pages = <Widget>[
      const CatalogScreen(),
      const CartScreen(),
      const OrdersScreen(),
      const ProfileScreen(),
      if (isAdmin) const AdminScreen(),
    ];

    final safeIndex = widget.index < pages.length ? widget.index : 0;

    final routes = <String>[
      '/catalog',
      '/cart',
      '/orders',
      '/profile',
      if (isAdmin) '/admin',
    ];

    Widget svgIcon(String src, {Color? color}) {
      return SvgPicture.asset(
        src,
        height: 24,
        colorFilter: ColorFilter.mode(
            color ?? blackColor40, BlendMode.srcIn),
      );
    }

    BottomNavigationBarItem navItem(
        String src, String label, {Widget? icon, Widget? activeIcon}) {
      return BottomNavigationBarItem(
        icon: icon ?? svgIcon(src),
        activeIcon: activeIcon ?? svgIcon(src, color: primaryColor),
        label: label,
      );
    }

    return Scaffold(
      body: IndexedStack(index: safeIndex, children: pages),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(top: defaultPadding / 2),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: blackColor5)),
        ),
        child: SafeArea(
          child: BottomNavigationBar(
            currentIndex: safeIndex,
            onTap: (i) {
              if (i != safeIndex) context.go(routes[i]);
            },
            items: [
              navItem('assets/icons/Shop.svg', 'Boutique'),
              navItem(
                'assets/icons/Bag.svg',
                'Panier',
                icon: Badge(
                  isLabelVisible: cart.itemCount > 0,
                  backgroundColor: primaryColor,
                  label: Text('${cart.itemCount}'),
                  child: svgIcon('assets/icons/Bag.svg'),
                ),
                activeIcon: Badge(
                  isLabelVisible: cart.itemCount > 0,
                  backgroundColor: primaryColor,
                  label: Text('${cart.itemCount}'),
                  child: svgIcon('assets/icons/Bag.svg', color: primaryColor),
                ),
              ),
              navItem('assets/icons/Bookmark.svg', 'Commandes'),
              navItem('assets/icons/Profile.svg', 'Profil'),
              if (isAdmin)
                const BottomNavigationBarItem(
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  activeIcon: Icon(Icons.admin_panel_settings,
                      color: primaryColor),
                  label: 'Admin',
                ),
            ],
          ),
        ),
      ),
    );
  }
}
