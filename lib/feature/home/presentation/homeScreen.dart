import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/widgets/app_drawer.dart';
import 'package:flutter_application_1/core/widgets/pizzeria_logo.dart';
import 'package:flutter_application_1/feature/cart/presentation/cart_screen.dart';
import 'package:flutter_application_1/feature/products/presentation/menuScreen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final imageWidth = math.min(446.0, screenWidth - 28);
    final imageHeight = imageWidth * (573 / 446);
    final logoFontSize = screenWidth < 420 ? 32.0 : 54.0;
    final titleFontSize = screenWidth < 420 ? 24.0 : 54.0;
    final iconSize = screenWidth < 420 ? 22.0 : 46.0;
    final descriptionFontSize = screenWidth < 420 ? 18.0 : 19.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Builder(
          builder: (scaffoldContext) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  PizzeriaLogo(fontSize: logoFontSize),
                  const Spacer(),
                  InkWell(
                    onTap: () => Navigator.of(context).pushNamed(CartScreen.routeName),
                    customBorder: const CircleBorder(),
                    child: const CircleAvatar(
                      radius: 16,
                      backgroundColor: Color(0xFFFF7A2D),
                      child: Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
                    icon: const Icon(Icons.menu, color: Color(0xFFFF7A2D), size: 32),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: SizedBox(
                  width: imageWidth,
                  height: imageHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: _HeroImage(),
                  ),
                ),
              ),
              const SizedBox(height: 26),
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                    height: 1.02,
                  ),
                  children: [
                    const TextSpan(text: 'Самая Быстрая\nДоставка '),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Icon(Icons.location_on, color: const Color(0xFFFF8A1D), size: iconSize),
                      ),
                    ),
                    const TextSpan(text: 'Пиццы'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Доставим сочную пиццу для вашей семьи\nза 30 минут, если курьер опаздывает -\nпицца бесплатно!',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: descriptionFontSize,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 190,
                height: 54,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pushNamed(MenuScreen.routeName),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD9D9D9),
                    foregroundColor: const Color(0xFFFF8A1D),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: const Text('Меню', style: TextStyle(fontSize: 22)),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {

  static const _assetPath = 'assets/images/main-content.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      _assetPath,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: const Color(0xFFFF7A2D),
        alignment: Alignment.center,
        child: const Icon(Icons.local_pizza, size: 120, color: Colors.white70),
      ),
    );
  }
}
