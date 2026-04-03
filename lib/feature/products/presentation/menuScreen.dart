import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/config/app_config.dart';
import 'package:flutter_application_1/feature/products/api/productsService.dart';
import 'package:flutter_application_1/feature/products/data/models/productResponse.dart';
import 'package:flutter_application_1/feature/products/presentation/productDetailsScreen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  static const routeName = '/menu';

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _service = ProductsService();
  bool _loading = true;
  String _type = '';
  String _sort = '';
  String _search = '';
  List<ProductResponse> _items = const [];
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final items = await _service.getAll(type: _type, search: _search, sort: _sort);
      if (mounted) setState(() => _items = items);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _setType(String type) {
    if (_type == type) return;
    setState(() => _type = type);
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFFFF7A2D),
        child: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            children: [
              Row(
                children: [
                  const Text(
                    'пиццерия',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFFF3E00),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, color: Color(0xFFFF7A2D)),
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
                    _Chip(label: 'Показать все', selected: _type.isEmpty, onTap: () => _setType('')),
                    _Chip(label: 'Пиццы', selected: _type == 'pizza', onTap: () => _setType('pizza')),
                    _Chip(label: 'Снеки', selected: _type == 'snack', onTap: () => _setType('snack')),
                    _Chip(label: 'Напитки', selected: _type == 'drink', onTap: () => _setType('drink')),
                    _Chip(label: 'Соусы', selected: _type == 'sauce', onTap: () => _setType('sauce')),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: _setSearch,
                      decoration: InputDecoration(
                        hintText: 'Поиск…',
                        filled: true,
                        fillColor: const Color(0xFFF2F2F2),
                        prefixIcon: const Icon(Icons.search),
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
                    : _items.isEmpty
                        ? const Center(child: Text('Ничего не найдено'))
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 80),
                            itemCount: _items.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 14),
                            itemBuilder: (context, idx) {
                              final p = _items[idx];
                              return _ProductRow(
                                product: p,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailsScreen(productId: p.id),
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

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product, required this.onTap});

  final ProductResponse product;
  final VoidCallback onTap;

  String? _imageUrl() {
    final u = product.imgUrl.trim();
    if (u.isEmpty) return null;
    final uri = Uri.tryParse(u);
    if (uri != null && uri.hasScheme) return u;
    final base = AppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '');
    final path = u.startsWith('/') ? u : '/$u';
    return '$base$path';
  }

  @override
  Widget build(BuildContext context) {
    final url = _imageUrl();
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
                  const SizedBox(height: 4),
                  Text(
                    product.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black45, fontSize: 12, height: 1.25),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.basePrice.toStringAsFixed(2).replaceAll('.', ','),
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
