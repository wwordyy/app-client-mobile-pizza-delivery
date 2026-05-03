import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/core/network/dio_error_message.dart';
import 'package:flutter_application_1/feature/favorites/data/models/favorite_response.dart';

class FavoritesService {
  FavoritesService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  /// `null` — ошибка сети или ответа; пустой список — избранное пусто.
  Future<List<FavoriteResponse>?> getAll() async {
    try {
      final response = await _dio.get('/api/favorites');
      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => FavoriteResponse.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
      if (data is Map && data['items'] is List) {
        final items = data['items'] as List;
        return items
            .whereType<Map>()
            .map((e) => FavoriteResponse.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
      return const [];
    } catch (_) {
      return null;
    }
  }

  Future<({bool ok, String? error})> add(int productId) async {
    try {
      await _dio.post('/api/favorites', data: {'product_id': productId});
      return (ok: true, error: null);
    } catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    }
  }

  Future<({bool ok, String? error})> remove(int favoriteId) async {
    try {
      await _dio.delete('/api/favorites/$favoriteId');
      return (ok: true, error: null);
    } catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    }
  }
}
