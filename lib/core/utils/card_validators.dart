class CardValidators {
  CardValidators._();

  static String? cardNumber(String? raw) {
    final digits = (raw ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Введите номер карты';
    if (digits.length < 13 || digits.length > 19) {
      return 'Номер карты: от 13 до 19 цифр';
    }
    return null;
  }

  /// Формат MM/YY, месяц 01–12.
  static String? expiryMmYy(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Введите срок действия';
    final m = RegExp(r'^(0[1-9]|1[0-2])/(\d{2})$').firstMatch(v);
    if (m == null) {
      return 'Формат MM/YY, месяц 01–12';
    }
    final month = int.parse(m.group(1)!);
    final year = 2000 + int.parse(m.group(2)!);
    final now = DateTime.now();
    final lastDayOfMonth = DateTime(year, month + 1, 0, 23, 59, 59);
    if (lastDayOfMonth.isBefore(now)) {
      return 'Срок действия карты истек';
    }
    return null;
  }

  static String? cardHolder(String? value) {
    final t = (value ?? '').trim();
    if (t.length < 2) return 'Минимум 2 символа';
    if (t.length > 50) return 'Не более 50 символов';
    if (!RegExp(r'^[a-zA-Zа-яА-ЯёЁ\s]+$').hasMatch(t)) {
      return 'Только буквы и пробелы';
    }
    final words = t.split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
    if (words.length < 2) return 'Укажите имя и фамилию';
    return null;
  }

  static String? cvc(String? raw) {
    final digits = (raw ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Введите CVC/CVV';
    if (digits.length != 3 && digits.length != 4) {
      return '3 или 4 цифры';
    }
    return null;
  }

}
