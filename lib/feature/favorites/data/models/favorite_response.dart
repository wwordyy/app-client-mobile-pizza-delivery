class FavoriteResponse {
  FavoriteResponse({
    required this.id,
    required this.productId,
    required this.productName,
    required this.price,
    required this.imgUrl,
  });

  final int id;
  final int productId;
  final String productName;
  final double price;
  final String imgUrl;

  factory FavoriteResponse.fromJson(Map<String, dynamic> json) {
    return FavoriteResponse(
      id: (json['id'] as num).toInt(),
      productId: (json['product_id'] as num).toInt(),
      productName: (json['product_name'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
      imgUrl: (json['img_url'] ?? '').toString(),
    );
  }
}
