import 'package:flutter_application_1/core/constants/stock_constants.dart';

class ProductResponse {
  final int id;
  final String title;
  final String description;
  final double basePrice;
  final String imgUrl;
  final String productType;
  final String? typeDrink;
  final String? volume;
  final String? sizePizza;
  final String? thicknessPizza;
  final int? categoryId;
  final String? categoryTitle;

  /// Остаток на складе (`GET /api/products` и карточка товара).
  final int stock;

  ProductResponse({
    required this.id,
    required this.title,
    required this.description,
    required this.basePrice,
    required this.imgUrl,
    required this.productType,
    this.typeDrink,
    this.volume,
    this.sizePizza,
    this.thicknessPizza,
    this.categoryId,
    this.categoryTitle,
    this.stock = kUnknownStockCap,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      id: (json['id'] as num).toInt(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      basePrice: (json['base_price'] as num?)?.toDouble() ?? 0,
      imgUrl: (json['img_url'] ?? '').toString(),
      productType: (json['product_type'] ?? '').toString(),
      typeDrink: json['type_drink']?.toString(),
      volume: json['volume']?.toString(),
      sizePizza: json['size_pizza']?.toString(),
      thicknessPizza: json['thickness_pizza']?.toString(),
      categoryId: (json['category_id'] as num?)?.toInt(),
      categoryTitle: json['category_title']?.toString(),
      stock: (json['stock'] as num?)?.toInt() ?? kUnknownStockCap,
    );
  }
}
