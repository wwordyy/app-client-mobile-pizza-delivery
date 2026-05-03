import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/core/network/dio_error_message.dart';
import 'package:flutter_application_1/feature/cart/data/cart_line_response.dart';

class CartService {
  CartService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  /// `null` — ошибка сети/ответа.
  Future<List<CartLineResponse>?> getAll() async {
    try {
      final response = await _dio.get('/api/cart');
      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => CartLineResponse.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
      if (data is Map && data['items'] is List) {
        final items = data['items'] as List;
        return items
            .whereType<Map>()
            .map((e) => CartLineResponse.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
      return const [];
    } catch (_) {
      return null;
    }
  }

  Future<({bool ok, String? error})> addItem({
    required int productId,
    int quantity = 1,
    String? options,
  }) async {
    try {
      final body = <String, dynamic>{
        'product_id': productId,
        'quantity': quantity,
      };
      if (options != null && options.trim().isNotEmpty) {
        body['options'] = options.trim();
      }
      await _dio.post('/api/cart', data: body);
      return (ok: true, error: null);
    } catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    }
  }

  Future<({bool ok, String? error})> updateQuantity(int cartLineId, int quantity) async {
    try {
      await _dio.patch(
        '/api/cart/$cartLineId',
        data: {'quantity': quantity},
      );
      return (ok: true, error: null);
    } catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    }
  }

  Future<({bool ok, String? error})> removeLine(int cartLineId) async {
    try {
      await _dio.delete('/api/cart/$cartLineId');
      return (ok: true, error: null);
    } catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    }
  }
}
