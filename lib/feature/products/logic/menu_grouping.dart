import 'package:flutter_application_1/feature/products/data/models/productResponse.dart';

/// Одна строка каталога: один товар или несколько вариантов одной пиццы (одинаковое название).
class MenuCatalogEntry {
  MenuCatalogEntry({required this.variants}) : assert(variants.isNotEmpty);

  final List<ProductResponse> variants;

  ProductResponse get representative => variants.first;

  String get title => representative.title;
}

/// Приводит название к одному виду для сравнения (дубли в API: пробелы, ё/е, NBSP).
String normalizeMenuTitleKey(String raw) {
  var s = raw.replaceAll('\u00A0', ' ').trim();
  s = s.toLowerCase();
  s = s.replaceAll(RegExp(r'\s+'), ' ');
  s = s.replaceAll('ё', 'е');
  return s;
}

bool _isPizzaType(String productType) {
  final x = productType.trim().toLowerCase();
  if (x.isEmpty) return false;
  const pizza = {'pizza', 'пицца', 'pizzas'};
  return pizza.contains(x);
}

bool _allVariantsPizzaLike(Iterable<ProductResponse> variants) {
  return variants.every(
    (v) => _isPizzaType(v.productType) || v.productType.trim().isEmpty,
  );
}

/// Непицца — по одной строке; пиццы с одним нормализованным названием — одна строка.
/// Порядок как в API (первое вхождение названия задаёт позицию группы).
List<MenuCatalogEntry> groupProductsForMenu(List<ProductResponse> items) {
  final seenPizzaKeys = <String>{};
  final out = <MenuCatalogEntry>[];

  for (final p in items) {
    if (!_isPizzaType(p.productType)) {
      out.add(MenuCatalogEntry(variants: [p]));
      continue;
    }
    final key = normalizeMenuTitleKey(p.title);
    if (seenPizzaKeys.contains(key)) continue;
    seenPizzaKeys.add(key);

    final group = items
        .where(
          (x) =>
              _isPizzaType(x.productType) &&
              normalizeMenuTitleKey(x.title) == key,
        )
        .toList()
      ..sort((a, b) => a.basePrice.compareTo(b.basePrice));

    out.add(MenuCatalogEntry(variants: group));
  }

  return _mergePizzaRowsWithSameTitle(out);
}

/// Сливает несколько строк каталога с одинаковым названием (например, если тип в API отличался).
List<MenuCatalogEntry> _mergePizzaRowsWithSameTitle(List<MenuCatalogEntry> catalog) {
  final buckets = <String, List<MenuCatalogEntry>>{};
  final keyOrder = <String>[];

  for (final e in catalog) {
    final k = normalizeMenuTitleKey(e.title);
    if (!buckets.containsKey(k)) {
      keyOrder.add(k);
      buckets[k] = [];
    }
    buckets[k]!.add(e);
  }

  final merged = <MenuCatalogEntry>[];
  for (final k in keyOrder) {
    final bucket = buckets[k]!;
    if (bucket.length == 1) {
      merged.add(bucket.first);
      continue;
    }

    final allVariants = bucket.expand((e) => e.variants).toList();
    if (!_allVariantsPizzaLike(allVariants)) {
      for (final e in bucket) {
        merged.add(e);
      }
      continue;
    }

    final byId = <int, ProductResponse>{};
    for (final v in allVariants) {
      byId[v.id] = v;
    }
    final list = byId.values.toList()
      ..sort((a, b) => a.basePrice.compareTo(b.basePrice));
    merged.add(MenuCatalogEntry(variants: list));
  }
  return merged;
}
