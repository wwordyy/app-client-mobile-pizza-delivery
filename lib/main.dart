import 'package:flutter/material.dart';
import 'package:flutter_application_1/feature/auth/presentation/loginScreen.dart';
import 'package:flutter_application_1/feature/auth/presentation/registerScreen.dart';
import 'package:flutter_application_1/feature/home/presentation/homeScreen.dart';
import 'package:flutter_application_1/feature/products/presentation/menuScreen.dart';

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
        HomeScreen.routeName: (_) => const HomeScreen(),
        MenuScreen.routeName: (_) => const MenuScreen(),
      },
      debugShowCheckedModeBanner: false,
      debugShowMaterialGrid: false,
    );
  }
}
