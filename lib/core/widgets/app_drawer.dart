import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/widgets/pizzeria_logo.dart';
import 'package:flutter_application_1/feature/cart/presentation/cart_screen.dart';
import 'package:flutter_application_1/feature/favorites/presentation/favorites_screen.dart';
import 'package:flutter_application_1/feature/profile/presentation/profile_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFFFFF2EB)),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    PizzeriaLogo.navigateToHome(context);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: const PizzeriaLogo(fontSize: 28, useInkWell: false),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline, color: Color(0xFFFF7A2D)),
              title: const Text('Профиль', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).pushNamed(ProfileScreen.routeName);
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite_border, color: Color(0xFFFF7A2D)),
              title: const Text('Избранное', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).pushNamed(FavoritesScreen.routeName);
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined, color: Color(0xFFFF7A2D)),
              title: const Text('Корзина', style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).pushNamed(CartScreen.routeName);
              },
            ),
          ],
        ),
      ),
    );
  }
}
