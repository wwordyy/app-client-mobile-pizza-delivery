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
