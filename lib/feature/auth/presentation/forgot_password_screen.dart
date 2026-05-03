import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/config/input_limits.dart';
import 'package:flutter_application_1/core/widgets/pizzeria_logo.dart';
import 'package:flutter_application_1/core/utils/validators.dart';
import 'package:flutter_application_1/feature/auth/api/authService.dart';
import 'package:flutter_application_1/feature/auth/presentation/loginScreen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  static const routeName = '/forgot-password';

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isSendingCode = false;
  bool _isSubmitting = false;
  bool _obscurePassword = true;
  bool _codeSentHint = false;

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
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final emailErr = Validators.email(_emailController.text);
    if (emailErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(emailErr)),
      );
      return;
    }
    setState(() => _isSendingCode = true);
    final r = await _authService.requestPasswordReset(_emailController.text.trim());
    setState(() => _isSendingCode = false);
    if (!mounted) return;
    if (!r.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(r.error ?? 'Не удалось отправить код')),
      );
      return;
    }
    setState(() => _codeSentHint = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Если этот email зарегистрирован, на почту отправлен код для сброса пароля.',
        ),
      ),
    );
  }

  Future<void> _resetPassword() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    final r = await _authService.resetPassword(
      email: _emailController.text.trim(),
      code: _codeController.text,
      password: _passwordController.text,
    );
    setState(() => _isSubmitting = false);
    if (!mounted) return;
    if (!r.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(r.error ?? 'Не удалось сменить пароль')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Пароль изменён. Войдите с новым паролём.')),
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      LoginScreen.routeName,
      (route) => false,
    );
  }

  void _goToLogin() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pill = _pillDecoration();
    final busy = _isSendingCode || _isSubmitting;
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
                    const SizedBox(height: 56),
                    const Text(
                      'ЗАБЫЛ ПАРОЛЬ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Запросите код на почту, затем введите код и новый пароль '
                      '(не короче 6 символов, заглавная буква и цифра).',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: Colors.black.withValues(alpha: 0.54),
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: 320,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            enabled: !busy,
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: busy ? null : _sendCode,
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: _isSendingCode
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Получить код на почту',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                            ),
                          ),
                          if (_codeSentHint)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                'Письмо отправлено — проверьте почту',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: const Color(0xFFFF7A2D),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          TextFormField(
                            controller: _codeController,
                            style: _fieldTextStyle,
                            cursorColor: Colors.black87,
                            maxLength: InputLimits.resetCode,
                            decoration: pill.copyWith(
                              hintText: 'Код подтверждения',
                              counterText: '',
                            ),
                            validator: Validators.resetCode,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: !busy,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passwordController,
                            style: _fieldTextStyle,
                            cursorColor: Colors.black87,
                            maxLength: InputLimits.password,
                            decoration: pill.copyWith(
                              hintText: 'Новый пароль',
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
                            enabled: !busy,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 36),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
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
                          onPressed: busy ? null : _resetPassword,
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Сбросить пароль'),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: busy ? null : _goToLogin,
                      child: const Text(
                        'Войти',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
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
