import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/feature/cart/api/cart_service.dart';
import 'package:flutter_application_1/feature/cart/data/cart_item.dart';

class CartStore extends ChangeNotifier {
  CartStore._();
  static final CartStore instance = CartStore._();

  final CartService _service = CartService();
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  double get totalRub => _items.fold<double>(0, (s, e) => s + e.lineTotal);

  int get itemCount => _items.fold<int>(0, (s, e) => s + e.quantity);

  /// Загрузка корзины с сервера (`GET /api/cart`).
  Future<void> refresh() async {
    final lines = await _service.getAll();
    if (lines == null) {
      notifyListeners();
      return;
    }
    _items.clear();
    for (final line in lines) {
      _items.add(CartItem.fromLine(line));
    }
    notifyListeners();
  }

  /// Суммарное количество в корзине по товару и строке опций (как у бэкенда для `POST /api/cart`).
  int quantityInCartFor(int productId, String subtitle) {
    final sub = subtitle.trim();
    return _items
        .where((e) => e.productId == productId && e.subtitle.trim() == sub)
        .fold<int>(0, (s, e) => s + e.quantity);
  }

  /// `POST /api/cart` — добавление позиции (обычно `quantity: 1`).
  /// Поля [title], [imgUrl], [unitPrice] не уходят в API (каталог на бэке).
  /// [stock] — остаток на складе для этого варианта товара.
  Future<({bool ok, String? error})> addOrIncrement({
    required int productId,
    required String title,
    required String imgUrl,
    required String subtitle,
    required double unitPrice,
    required int stock,
  }) async {
    final sub = subtitle.trim();
    final inCart = quantityInCartFor(productId, sub);
    if (stock <= 0) {
      return (ok: false, error: 'Нет в наличии');
    }
    if (inCart >= stock) {
      return (ok: false, error: 'На складе нет больше этого товара');
    }
    final r = await _service.addItem(
      productId: productId,
      quantity: 1,
      options: sub.isEmpty ? null : sub,
    );
    if (r.ok) await refresh();
    return r;
  }

  /// `PATCH /api/cart/:id` или `DELETE`, если [newQuantity] &lt;= 0.
  Future<({bool ok, String? error})> setQuantity(int index, int newQuantity) async {
    if (index < 0 || index >= _items.length) {
      return (ok: false, error: null);
    }
    final line = _items[index];
    final lineId = line.cartLineId;
    if (newQuantity <= 0) {
      final r = await _service.removeLine(lineId);
      if (r.ok) await refresh();
      return (ok: r.ok, error: r.error);
    }
    if (newQuantity > line.stock) {
      return (ok: false, error: 'На складе нет больше этого товара');
    }
    final r = await _service.updateQuantity(lineId, newQuantity);
    if (r.ok) await refresh();
    return (ok: r.ok, error: r.error);
  }

  void clearLocal() {
    _items.clear();
    notifyListeners();
  }
}
