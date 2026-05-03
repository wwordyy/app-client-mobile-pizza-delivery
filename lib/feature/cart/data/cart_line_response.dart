import 'package:flutter_application_1/core/constants/stock_constants.dart';

String _firstNonEmptyString(List<dynamic> values) {
  for (final v in values) {
    if (v == null) continue;
    final s = v.toString().trim();
    if (s.isNotEmpty) return s;
  }
  return '';
}

class CartLineResponse {
  CartLineResponse({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.productName,
    required this.imgUrl,
    required this.unitPrice,
    this.optionsLine = '',
    this.stock = kUnknownStockCap,
  });

  final int id;
  final int productId;
  final int quantity;
  final String productName;
  final String imgUrl;
  final double unitPrice;
  final String optionsLine;

  /// Остаток на складе (как в `GET /api/cart`); верхняя граница количества в этой позиции.
  final int stock;

  factory CartLineResponse.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? p;
    final nested = json['product'] ?? json['Product'];
    if (nested is Map) {
      p = Map<String, dynamic>.from(nested);
    }

    final productId = (json['product_id'] as num?)?.toInt() ??
        (json['productId'] as num?)?.toInt() ??
        (p != null ? (p['id'] as num?)?.toInt() : null) ??
        0;

    final qty = (json['quantity'] as num?)?.toInt() ?? 1;

    final name = (json['product_name'] ??
            json['title'] ??
            p?['title'] ??
            p?['name'] ??
            '')
        .toString();

    final img = _firstNonEmptyString([
      json['img_url'],
      json['image_url'],
      json['ImgUrl'],
      p?['img_url'],
      p?['image_url'],
      p?['ImageUrl'],
    ]);

    double unit;
    if (json['unit_price'] != null) {
      unit = (json['unit_price'] as num).toDouble();
    } else if (p != null && p['base_price'] != null) {
      unit = (p['base_price'] as num).toDouble();
    } else if (json['line_total'] != null && qty > 0) {
      unit = (json['line_total'] as num).toDouble() / qty;
    } else if (json['price'] != null) {
      unit = (json['price'] as num).toDouble();
    } else {
      unit = 0;
    }

    final options = (json['options'] ??
            json['subtitle'] ??
            json['variant'] ??
            json['note'] ??
            '')
        .toString();

    final stockRaw = (json['stock'] as num?)?.toInt() ??
        (p != null ? (p['stock'] as num?)?.toInt() : null);

    return CartLineResponse(
      id: (json['id'] as num).toInt(),
      productId: productId,
      quantity: qty,
      productName: name,
      imgUrl: img,
      unitPrice: unit,
      optionsLine: options,
      stock: stockRaw ?? kUnknownStockCap,
    );
  }
}
