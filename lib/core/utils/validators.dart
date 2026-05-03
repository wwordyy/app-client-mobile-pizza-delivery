import 'package:flutter_application_1/core/config/input_limits.dart';

class Validators {
  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Введите e-mail';
    if (v.length < 8) return 'E-mail должен быть не короче 8 символов';
    if (!v.contains('@')) return 'E-mail должен содержать символ @';
    return null;
  }

  static String? nickname(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Введите никнейм';
    if (v.length < 2) return 'Никнейм должен быть не короче 2 символов';
    return null;
  }

  static String? password(String? value) {
    final v = (value ?? '');
    if (v.isEmpty) return 'Введите пароль';
    if (v.length < 6) return 'Пароль должен быть не короче 6 символов';
    if (!RegExp(r'[A-ZА-Я]').hasMatch(v)) {
      return 'Пароль должен содержать хотя бы одну заглавную букву';
    }
    if (!RegExp(r'\d').hasMatch(v)) {
      return 'Пароль должен содержать хотя бы одну цифру';
    }
    return null;
  }

  /// Телефон РФ: компактно до [InputLimits.phone] символов (`+78988883322` или `89888883322`).
  static String? phoneRu(String? value) {
    final raw = (value ?? '').trim();
    if (raw.isEmpty) return 'Введите телефон';
    if (raw.length > InputLimits.phone) {
      return 'Не более ${InputLimits.phone} символов (+7 и 10 цифр)';
    }
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 11 && (digits.startsWith('7') || digits.startsWith('8'))) {
      return null;
    }
    if (digits.length == 10) {
      return null;
    }
    return 'Укажите корректный номер (10 цифр, можно +7 или 8)';
  }

  /// Код из письма при сбросе пароля.
  static String? resetCode(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Введите код из письма';
    if (v.length < 4) return 'Код должен быть не короче 4 символов';
    return null;
  }

  static String? confirmPassword({
    required String? passwordValue,
    required String? confirmValue,
  }) {
    final confirm = confirmValue ?? '';
    final pw = passwordValue ?? '';
    final base = password(confirm);
    if (base != null) return base;
    if (confirm != pw) return 'Пароли не совпадают';
    return null;
  }
}
