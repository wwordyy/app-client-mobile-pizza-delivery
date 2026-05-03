class OrderResponse {
  OrderResponse({
    required this.id,
    this.userId = 0,
    this.dateOfOrder,
    this.deliveryDate,
    required this.sumOrder,
    this.addresses = '',
    this.paymentMethod = '',
    this.statusOrder = '',
    this.createdAt,
    this.items,
  });

  final int id;
  final int userId;
  final DateTime? dateOfOrder;
  final DateTime? deliveryDate;
  final double sumOrder;
  final String addresses;
  final String paymentMethod;
  final String statusOrder;
  final DateTime? createdAt;
  final List<Map<String, dynamic>>? items;

  /// Для списка/деталей: дата создания заказа.
  DateTime? get displayCreatedAt => createdAt ?? dateOfOrder;

  /// Совместимость со старыми обращениями.
  String get status => statusOrder;

  double get total => sumOrder;

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    final s = v.toString();
    if (s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  static List<Map<String, dynamic>>? _itemLinesFromJson(Map<String, dynamic> json) {
    const keys = [
      'items',
      'order_items',
      'orderItems',
      'lines',
      'order_lines',
      'cart_items',
      'products',
    ];
    final out = <Map<String, dynamic>>[];
    for (final k in keys) {
      final raw = json[k];
      if (raw is! List) continue;
      for (final e in raw) {
        if (e is Map) out.add(Map<String, dynamic>.from(e));
      }
    }
    return out.isEmpty ? null : out;
  }

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    final totalRaw =
        json['sum_order'] ?? json['total'] ?? json['total_amount'] ?? json['sum'] ?? json['amount'];
    final items = _itemLinesFromJson(json);
    return OrderResponse(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      dateOfOrder: _parseDate(json['date_of_order']),
      deliveryDate: _parseDate(json['delivery_date']),
      sumOrder: (totalRaw as num?)?.toDouble() ?? 0,
      addresses: (json['addresses'] ?? '').toString(),
      paymentMethod: (json['payment_method'] ?? '').toString(),
      statusOrder: (json['status_order'] ?? json['status'] ?? '').toString(),
      createdAt: _parseDate(json['created_at']),
      items: items,
    );
  }
}
