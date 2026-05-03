import 'package:flutter/material.dart';
import 'package:flutter_application_1/feature/auth/presentation/loginScreen.dart';
import 'package:flutter_application_1/feature/auth/presentation/registerScreen.dart';
import 'package:flutter_application_1/feature/auth/presentation/forgot_password_screen.dart';
import 'package:flutter_application_1/feature/home/presentation/homeScreen.dart';
import 'package:flutter_application_1/feature/cart/presentation/cart_screen.dart';
import 'package:flutter_application_1/feature/checkout/presentation/checkout_screen.dart';
import 'package:flutter_application_1/feature/favorites/presentation/favorites_screen.dart';
import 'package:flutter_application_1/feature/products/presentation/menuScreen.dart';
import 'package:flutter_application_1/feature/delivery/presentation/delivery_addresses_screen.dart';
import 'package:flutter_application_1/feature/orders/presentation/orders_list_screen.dart';
import 'package:flutter_application_1/feature/profile/presentation/profile_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: LoginScreen.routeName,
      routes: {
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        MenuScreen.routeName: (_) => const MenuScreen(),
        CartScreen.routeName: (_) => const CartScreen(),
        CheckoutScreen.routeName: (_) => const CheckoutScreen(),
        ProfileScreen.routeName: (_) => const ProfileScreen(),
        FavoritesScreen.routeName: (_) => const FavoritesScreen(),
        OrdersListScreen.routeName: (_) => const OrdersListScreen(),
        DeliveryAddressesScreen.routeName: (_) => const DeliveryAddressesScreen(),
      },
      debugShowCheckedModeBanner: false,
      debugShowMaterialGrid: false,
    );
  }
}
