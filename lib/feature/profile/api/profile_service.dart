import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/core/network/dio_error_message.dart';
import 'package:flutter_application_1/feature/profile/data/models/profile_response.dart';

class ProfileService {
  ProfileService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  Future<ProfileResponse?> getProfile() async {
    try {
      final response = await _dio.get('/api/profile');
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return ProfileResponse.fromJson(data);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<({bool ok, String? error})> updateProfile({
    required String username,
    required String phone,
  }) async {
    try {
      await _dio.put(
        '/api/profile',
        data: {'username': username, 'phone': phone},
      );
      return (ok: true, error: null);
    } catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    }
  }

  Future<({bool ok, String? error})> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.put(
        '/api/profile/password',
        data: {
          'old_password': oldPassword,
          'new_password': newPassword,
        },
      );
      return (ok: true, error: null);
    } catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    }
  }
}
