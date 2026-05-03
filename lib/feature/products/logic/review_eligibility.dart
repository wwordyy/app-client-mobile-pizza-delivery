import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/core/storage/review_purchase_storage.dart';
import 'package:flutter_application_1/feature/orders/api/orders_service.dart';
import 'package:flutter_application_1/feature/orders/data/models/order_response.dart';

/// Проверка: пользователь может оставить отзыв только если уже заказывал этот товар.
class ReviewEligibility {
  ReviewEligibility._();

  static final OrdersService _orders = OrdersService();
  static final Dio _dio = DioClient.instance;

  /// Сначала пробуются типичные эндпоинты бэка; если не подошли — разбор `GET /api/orders` (+ при необходимости детали заказа).
  static Future<bool> userHasOrderedProduct(int productId) async {
    if (await ReviewPurchaseStorage.instance.hasPurchasedProductId(productId)) {
      return true;
    }

    final shortcuts = <Future<Response<dynamic>> Function()>[
      () => _dio.get('/api/reviews/eligibility/$productId'),
      () => _dio.get('/api/products/$productId/review-eligibility'),
      () => _dio.get('/api/reviews/can-review', queryParameters: {'product_id': productId}),
    ];

    for (final call in shortcuts) {
      try {
        final r = await call();
        final d = r.data;
        if (d is Map) {
          final ok = d['can_review'] ?? d['eligible'] ?? d['canReview'];
          if (ok == true) return true;
          if (ok == false) return false;
        }
      } catch (_) {}
    }

    return _fromOrders(productId);
  }

  static Future<bool> _fromOrders(int productId) async {
    final list = await _orders.getAll();
    if (list == null || list.isEmpty) return false;

    for (final o in list) {
      if (_orderContainsProduct(o, productId)) return true;
    }

    for (final o in list) {
      if (o.items != null && o.items!.isNotEmpty) continue;
      final detail = await _orders.getById(o.id);
      if (detail != null && _orderContainsProduct(detail, productId)) return true;
    }

    return false;
  }

  static bool _orderContainsProduct(OrderResponse o, int productId) {
    final items = o.items;
    if (items == null || items.isEmpty) return false;
    for (final line in items) {
      final pid = _productIdFromLine(line);
      if (pid == productId) return true;
    }
    return false;
  }

  static int? _parseId(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static int? _productIdFromLine(Map<String, dynamic> line) {
    const keys = [
      'product_id',
      'productId',
      'ProductID',
      'productID',
      'pizza_id',
      'pizzaId',
      'dish_id',
    ];
    for (final k in keys) {
      final id = _parseId(line[k]);
      if (id != null) return id;
    }
    final nested = line['product'];
    if (nested is Map) {
      final m = Map<String, dynamic>.from(nested);
      for (final k in ['id', 'product_id', 'productId']) {
        final id = _parseId(m[k]);
        if (id != null) return id;
      }
    }
    return null;
  }
}
