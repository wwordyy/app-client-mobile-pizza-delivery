import 'package:dio/dio.dart';

String? dioErrorMessage(Object e) {
  if (e is DioException) {
    final data = e.response?.data;
    if (data is Map) {
      final err = data['error'] ?? data['message'];
      if (err != null) return err.toString();
    }
    if (e.message != null && e.message!.isNotEmpty) return e.message;
  }
  return 'Произошла ошибка';
}
