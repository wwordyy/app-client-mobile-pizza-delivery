import 'package:shared_preferences/shared_preferences.dart';

/// Локально запоминаем товары из успешно оформленных заказов, чтобы разрешить отзыв,
/// если в ответе `GET /api/orders` нет позиций (`items`).
class ReviewPurchaseStorage {
  ReviewPurchaseStorage._();
  static final ReviewPurchaseStorage instance = ReviewPurchaseStorage._();

  static const _key = 'review_eligibility_purchased_product_ids';

  Future<void> addPurchasedProductIds(Iterable<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_key) ?? [];
    final merged = <int>{};
    for (final s in existing) {
      final v = int.tryParse(s);
      if (v != null) merged.add(v);
    }
    merged.addAll(ids);
    await prefs.setStringList(_key, merged.map((e) => e.toString()).toList());
  }

  Future<bool> hasPurchasedProductId(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    return list.contains(productId.toString());
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
