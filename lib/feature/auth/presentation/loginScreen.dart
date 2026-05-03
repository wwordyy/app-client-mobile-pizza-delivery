import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/config/input_limits.dart';
import 'package:flutter_application_1/core/storage/session_storage.dart';
import 'package:flutter_application_1/core/widgets/pizzeria_logo.dart';
import 'package:flutter_application_1/core/utils/validators.dart';
import 'package:flutter_application_1/feature/auth/api/authService.dart';
import 'package:flutter_application_1/feature/auth/presentation/registerScreen.dart';
import 'package:flutter_application_1/feature/auth/presentation/forgot_password_screen.dart';
import 'package:flutter_application_1/feature/home/presentation/homeScreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  final _session = SessionStorage();
  bool _isLoading = false;
  bool _obscurePassword = true;

  static const _fieldTextStyle = TextStyle(
    color: Color(0xFF212121),
    fontSize: 16,
  );

  InputDecoration _pillDecoration() {
    return const InputDecoration(
      filled: true,
      fillColor: Color(0xFFD9D9D9),
      contentPadding: EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      hintStyle: TextStyle(color: Colors.black45),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
        borderSide: BorderSide(width: 1, color: Color(0xFFBDBDBD)),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
        borderSide: BorderSide(width: 1, color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
        borderSide: BorderSide(width: 1, color: Colors.red),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    final response = await _authService.login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    setState(() => _isLoading = false);
    if (!mounted) return;
    if (response != null) {
      await _session.saveToken(response.token);
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Неверный логин или пароль!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pill = _pillDecoration();
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 18),
                    const PizzeriaLogo(fontSize: 22),
                    const SizedBox(height: 84),
                    const Text(
                      'АВТОРИЗАЦИЯ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 320,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _emailController,
                            style: _fieldTextStyle,
                            cursorColor: Colors.black87,
                            maxLength: InputLimits.email,
                            decoration: pill.copyWith(
                              hintText: 'Email',
                              counterText: '',
                            ),
                            validator: Validators.email,
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordController,
                            style: _fieldTextStyle,
                            cursorColor: Colors.black87,
                            maxLength: InputLimits.password,
                            decoration: pill.copyWith(
                              hintText: 'Пароль',
                              counterText: '',
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            obscureText: _obscurePassword,
                            validator: Validators.password,
                            textInputAction: TextInputAction.done,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'нет аккаунта?',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.of(context).pushNamed(
                                RegisterScreen.routeName,
                              ),
                      child: const Text(
                        'зарегистрироваться',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.of(context).pushNamed(
                                ForgotPasswordScreen.routeName,
                              ),
                      child: const Text(
                        'забыл пароль?',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 120),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 22),
                      child: SizedBox(
                        width: 340,
                        height: 44,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD9D9D9),
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: const StadiumBorder(),
                          ),
                          onPressed: _isLoading ? null : _login,
                          child: _isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Войти'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
