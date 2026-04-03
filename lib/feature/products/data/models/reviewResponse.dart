class ReviewResponse {
  final int id;
  final int userId;
  final int productId;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  ReviewResponse({
    required this.id,
    required this.userId,
    required this.productId,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  factory ReviewResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['created_at']?.toString();
    return ReviewResponse(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      productId: (json['product_id'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: (json['comment'] ?? '').toString(),
      createdAt: raw == null ? null : DateTime.tryParse(raw),
    );
  }
}
