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
    );
  }
}
