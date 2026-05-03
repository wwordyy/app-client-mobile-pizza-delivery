import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/feature/products/data/models/productResponse.dart';

class ProductsService {
  ProductsService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  Future<List<ProductResponse>> getAll({
    String? type,
    String? search,
    String? sort,
    int? categoryId,
  }) async {
    final qp = <String, dynamic>{};
    if (type != null && type.isNotEmpty) qp['type'] = type;
    if (search != null && search.trim().isNotEmpty) qp['search'] = search.trim();
    if (sort != null && sort.isNotEmpty) qp['sort'] = sort;
    if (categoryId != null) qp['category_id'] = categoryId;

    final resp = await _dio.get('/api/products', queryParameters: qp);
    final data = resp.data;
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => ProductResponse.fromJson(e.cast<String, dynamic>()))
          .toList();
    }
    if (data is Map && data['items'] is List) {
      final items = data['items'] as List;
      return items
          .whereType<Map>()
          .map((e) => ProductResponse.fromJson(e.cast<String, dynamic>()))
          .toList();
    }
    return const [];
  }

  Future<ProductResponse?> getById(int id) async {
    try {
      final resp = await _dio.get('/api/products/$id');
      final data = resp.data;
      if (data is Map) {
        return ProductResponse.fromJson(data.cast<String, dynamic>());
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
