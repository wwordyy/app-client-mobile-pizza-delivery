/// Верхние границы длины полей ввода (UI и согласование с типичными лимитами API).
abstract final class InputLimits {
  static const int email = 254;
  static const int password = 128;
  static const int username = 50;
  /// Компактная запись РФ: `+7` и 10 цифр (например `+78988883322`) — всего 12 символов.
  static const int phone = 12;
  static const int resetCode = 16;
  static const int deliveryDateDisplay = 10;
  static const int orderAddress = 500;
  static const int orderComment = 500;
  static const int deliveryLabel = 120;
  static const int deliveryLine = 500;
  static const int menuSearch = 200;
  static const int reviewComment = 200;

  static const int cardNumberDigits = 19;
  static const int cardExpiryMmYy = 5;
  static const int cardHolder = 50;
  static const int cardCvc = 4;
}
