import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/core/network/dio_error_message.dart';
import 'package:flutter_application_1/feature/delivery/data/models/delivery_address_response.dart';

class DeliveryAddressesService {
  DeliveryAddressesService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  /// `null` — ошибка запроса.
  Future<List<DeliveryAddressResponse>?> getAll() async {
    try {
      final response = await _dio.get('/api/delivery-addresses');
      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => DeliveryAddressResponse.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
      if (data is Map && data['items'] is List) {
        final items = data['items'] as List;
        return items
            .whereType<Map>()
            .map((e) => DeliveryAddressResponse.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
      return const [];
    } catch (_) {
      return null;
    }
  }

  Future<({bool ok, String? error})> create({
    required String label,
    required String line,
    required bool isDefault,
  }) async {
    try {
      await _dio.post(
        '/api/delivery-addresses',
        data: {
          'label': label,
          'line': line,
          'is_default': isDefault,
        },
      );
      return (ok: true, error: null);
    } catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    }
  }

  Future<({bool ok, String? error})> update({
    required int id,
    String? label,
    String? line,
    bool? isDefault,
  }) async {
    final body = <String, dynamic>{};
    if (label != null) body['label'] = label;
    if (line != null) body['line'] = line;
    if (isDefault != null) body['is_default'] = isDefault;
    if (body.isEmpty) {
      return (ok: false, error: 'Нет данных для сохранения');
    }
    try {
      await _dio.put('/api/delivery-addresses/$id', data: body);
      return (ok: true, error: null);
    } catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    }
  }

  Future<({bool ok, String? error})> delete(int id) async {
    try {
      await _dio.delete('/api/delivery-addresses/$id');
      return (ok: true, error: null);
    } catch (e) {
      return (ok: false, error: dioErrorMessage(e));
    }
  }
}
