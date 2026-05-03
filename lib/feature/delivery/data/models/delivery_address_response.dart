class DeliveryAddressResponse {
  DeliveryAddressResponse({
    required this.id,
    required this.userId,
    required this.label,
    required this.line,
    required this.isDefault,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int userId;
  final String label;
  final String line;
  final bool isDefault;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  static DateTime? _parse(dynamic v) {
    if (v == null) return null;
    final s = v.toString();
    if (s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  factory DeliveryAddressResponse.fromJson(Map<String, dynamic> json) {
    return DeliveryAddressResponse(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      label: (json['label'] ?? '').toString(),
      line: (json['line'] ?? '').toString(),
      isDefault: json['is_default'] == true,
      createdAt: _parse(json['created_at']),
      updatedAt: _parse(json['updated_at']),
    );
  }
}
