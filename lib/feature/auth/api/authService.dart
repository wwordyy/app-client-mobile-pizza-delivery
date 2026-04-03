import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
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
}
