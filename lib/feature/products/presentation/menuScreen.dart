import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/config/input_limits.dart';
import 'package:flutter_application_1/core/utils/product_image_url.dart';
import 'package:flutter_application_1/core/widgets/app_drawer.dart';
import 'package:flutter_application_1/core/widgets/pizzeria_logo.dart';
import 'package:flutter_application_1/feature/products/api/productsService.dart';
import 'package:flutter_application_1/feature/products/data/models/productResponse.dart';
import 'package:flutter_application_1/feature/products/logic/menu_grouping.dart';
import 'package:flutter_application_1/feature/cart/presentation/cart_screen.dart';
import 'package:flutter_application_1/feature/products/presentation/productDetailsScreen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  static const routeName = '/menu';

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _ExtraCategoryOption {
  const _ExtraCategoryOption({required this.id, required this.title});

  final int id;
  final String title;
}

class _MenuScreenState extends State<MenuScreen> {
  final _service = ProductsService();
  bool _loading = true;
  /// '' — всё меню; иначе `pizza` | `drink` | `extra` (допы, см. бэкенд `type=extra`).
  String _filterType = '';
  /// Только при `_filterType == 'extra'`: `null` — все допы, иначе фильтр `category_id`.
  int? _extraCategoryId;
  String _sort = '';
  String _search = '';
  List<MenuCatalogEntry> _catalog = const [];
  List<_ExtraCategoryOption> _extraCategories = const [];
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadExtraCategoryChips();
    _load();
  }

  /// Список категорий допов из каталога (публичного отдельного URL нет).
  Future<void> _loadExtraCategoryChips() async {
    try {
      final items = await _service.getAll(type: 'extra');
      final titles = <int, String>{};
      for (final p in items) {
        final id = p.categoryId;
        if (id == null) continue;
        final t = (p.categoryTitle ?? '').trim();
        if (!titles.containsKey(id) || (titles[id]!.isEmpty && t.isNotEmpty)) {
          titles[id] = t;
        }
      }
      final list = titles.entries
          .map(
            (e) => _ExtraCategoryOption(
              id: e.key,
              title: e.value.isEmpty ? 'Категория ${e.key}' : e.value,
            ),
          )
          .toList()
        ..sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      if (mounted) setState(() => _extraCategories = list);
    } catch (_) {
      if (mounted) setState(() => _extraCategories = const []);
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final items = await _service.getAll(
        type: _filterType.isEmpty ? null : _filterType,
        search: _search,
        sort: _sort,
        categoryId: _filterType == 'extra' ? _extraCategoryId : null,
      );
      if (mounted) setState(() => _catalog = groupProductsForMenu(items));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _selectFilter({
    required String filterType,
    int? extraCategoryId,
  }) {
    if (_filterType == filterType && _extraCategoryId == extraCategoryId) return;
    setState(() {
      _filterType = filterType;
      _extraCategoryId = filterType == 'extra' ? extraCategoryId : null;
    });
    _load();
  }

  void _setSort(String sort) {
    if (_sort == sort) return;
    setState(() => _sort = sort);
    _load();
  }

  void _setSearch(String value) {
    _search = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _load);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed(CartScreen.routeName),
        backgroundColor: const Color(0xFFFF7A2D),
        child: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
      ),
      body: SafeArea(
        child: Builder(
          builder: (scaffoldContext) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            children: [
              Row(
                children: [
                  const PizzeriaLogo(fontSize: 18),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
                    icon: const Icon(Icons.menu, color: Color(0xFFFF7A2D)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Меню', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _Chip(
                      label: 'Показать все',
                      selected: _filterType.isEmpty,
                      onTap: () => _selectFilter(filterType: ''),
                    ),
                    _Chip(
                      label: 'Пиццы',
                      selected: _filterType == 'pizza',
                      onTap: () => _selectFilter(filterType: 'pizza'),
                    ),
                    _Chip(
                      label: 'Напитки',
                      selected: _filterType == 'drink',
                      onTap: () => _selectFilter(filterType: 'drink'),
                    ),
                    _Chip(
                      label: 'Все допы',
                      selected: _filterType == 'extra' && _extraCategoryId == null,
                      onTap: () => _selectFilter(filterType: 'extra', extraCategoryId: null),
                    ),
                    ..._extraCategories.map(
                      (c) => _Chip(
                        label: c.title,
                        selected: _filterType == 'extra' && _extraCategoryId == c.id,
                        onTap: () => _selectFilter(filterType: 'extra', extraCategoryId: c.id),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: _setSearch,
                      maxLength: InputLimits.menuSearch,
                      decoration: InputDecoration(
                        hintText: 'Поиск…',
                        filled: true,
                        fillColor: const Color(0xFFF2F2F2),
                        prefixIcon: const Icon(Icons.search),
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  PopupMenuButton<String>(
                    onSelected: _setSort,
                    icon: const Icon(Icons.swap_vert, color: Color(0xFFFF7A2D)),
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: '', child: Text('Без сортировки')),
                      PopupMenuItem(value: 'price_asc', child: Text('Сначала дешевле')),
                      PopupMenuItem(value: 'price_desc', child: Text('Сначала дороже')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _catalog.isEmpty
                        ? const Center(child: Text('Ничего не найдено'))
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 80),
                            itemCount: _catalog.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 14),
                            itemBuilder: (context, idx) {
                              final entry = _catalog[idx];
                              return _ProductRow(
                                entry: entry,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailsScreen(
                                        productId: entry.representative.id,
                                        variants: entry.variants.length > 1
                                            ? entry.variants
                                            : null,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFF7A2D) : Colors.black,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ),
      ),
    );
  }
}

String? _categorySubtitleForMenu(ProductResponse product) {
  final t = product.productType.trim().toLowerCase();
  const extraLike = {'extra', 'extras', 'snack', 'sauce'};
  if (!extraLike.contains(t)) return null;
  final c = product.categoryTitle?.trim() ?? '';
  return c.isEmpty ? null : c;
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.entry, required this.onTap});

  final MenuCatalogEntry entry;
  final VoidCallback onTap;

  String _priceLabel() {
    final v = entry.variants;
    if (v.length == 1) {
      return v.first.basePrice.toStringAsFixed(2).replaceAll('.', ',');
    }
    final minP = v.map((e) => e.basePrice).reduce((a, b) => a < b ? a : b);
    return 'от ${minP.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    final product = entry.representative;
    final categoryLine = _categorySubtitleForMenu(product);
    final url = resolveProductImageUrl(product.imgUrl);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 84,
                height: 84,
                color: const Color(0xFFF2F2F2),
                child: url == null
                    ? const Icon(Icons.local_pizza, color: Colors.black45)
                    : Image.network(
                        url,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.local_pizza, color: Colors.black45),
                      ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  if (categoryLine != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      categoryLine,
                      style: const TextStyle(color: Colors.black38, fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    product.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black45, fontSize: 12, height: 1.25),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _priceLabel(),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
