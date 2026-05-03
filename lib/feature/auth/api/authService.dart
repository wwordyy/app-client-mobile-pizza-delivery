import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/core/network/dio_error_message.dart';
import 'package:flutter_application_1/feature/auth/data/models/authResponse.dart';

class AuthService {
  AuthService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  Future<Authresponse?> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/api/auth/login',
        data: {'email': email, 'password': password},
      );
      return Authresponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      print('Ошибка логина: $e');
      return null;
    }
  }

  Future<Authresponse?> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/api/auth/register',
        data: {
          'username': username,
          'email': email,
          'password': password,
        },
      );
      return Authresponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      print('Ошибка регистрации: $e');
      return null;
    }
  }

  /// Сервер может ответить ошибкой — локальную сессию всё равно очищают снаружи.
  Future<void> logout() async {
    try {
      await _dio.post('/api/auth/logout');
    } catch (_) {}
  }

  /// `POST /api/auth/reset-request` — код уходит на почту; тело ответа с кодом не используем в UI.
  Future<({bool ok, String? error})> requestPasswordReset(String email) async {
    try {
      await _dio.post(
        '/api/auth/reset-request',
        data: {'email': email.trim()},
      );
      return (ok: true, error: null);
    } on DioException catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    } catch (e) {
      return (ok: false, error: 'Произошла ошибка');
    }
  }

  /// `POST /api/auth/reset-password` — поля как в `dto.ResetPasswordInput` на бэкенде.
  Future<({bool ok, String? error})> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    try {
      await _dio.post(
        '/api/auth/reset-password',
        data: {
          'email': email.trim(),
          'code': code.trim(),
          'new_password': password,
        },
      );
      return (ok: true, error: null);
    } on DioException catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    } catch (e) {
      return (ok: false, error: 'Произошла ошибка');
    }
  }
}
