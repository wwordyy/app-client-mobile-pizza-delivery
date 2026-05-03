import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/core/network/dio_error_message.dart';
import 'package:flutter_application_1/feature/orders/data/models/order_response.dart';

class OrdersService {
  OrdersService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  /// `null` — ошибка запроса.
  Future<List<OrderResponse>?> getAll() async {
    try {
      final response = await _dio.get('/api/orders');
      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => OrderResponse.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
      if (data is Map && data['items'] is List) {
        final items = data['items'] as List;
        return items
            .whereType<Map>()
            .map((e) => OrderResponse.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
      return const [];
    } catch (_) {
      return null;
    }
  }

  Future<OrderResponse?> getById(int id) async {
    try {
      final response = await _dio.get('/api/orders/$id');
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return OrderResponse.fromJson(data);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<({bool ok, OrderResponse? order, String? error})> create({
    required String deliveryDate,
    required String addresses,
    required int paymentMethodId,
  }) async {
    try {
      final response = await _dio.post(
        '/api/orders',
        data: {
          'delivery_date': deliveryDate,
          'addresses': addresses,
          'payment_method_id': paymentMethodId,
        },
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return (
          ok: true,
          order: OrderResponse.fromJson(data),
          error: null,
        );
      }
      return (ok: true, order: null, error: null);
    } catch (e) {
      return (
        ok: false,
        order: null,
        error: dioErrorMessage(e),
      );
    }
  }
}
