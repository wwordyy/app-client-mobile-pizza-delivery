import 'package:flutter_application_1/feature/cart/data/cart_line_response.dart';

class CartItem {
  CartItem({
    required this.cartLineId,
    required this.productId,
    required this.title,
    required this.imgUrl,
    required this.subtitle,
    required this.unitPrice,
    required this.quantity,
    required this.stock,
  });

  final int cartLineId;
  final int productId;
  final String title;
  final String imgUrl;
  final String subtitle;
  final double unitPrice;
  final int quantity;

  /// Лимит количества для строки (остаток на складе с бэкенда).
  final int stock;

  double get lineTotal => unitPrice * quantity;

  bool get canIncrement => quantity < stock;

  factory CartItem.fromLine(CartLineResponse r) {
    return CartItem(
      cartLineId: r.id,
      productId: r.productId,
      title: r.productName,
      imgUrl: r.imgUrl,
      subtitle: r.optionsLine,
      unitPrice: r.unitPrice,
      quantity: r.quantity,
      stock: r.stock,
    );
  }
}
