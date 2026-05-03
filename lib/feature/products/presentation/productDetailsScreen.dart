import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/product_image_url.dart';
import 'package:flutter_application_1/feature/favorites/api/favorites_service.dart';
import 'package:flutter_application_1/feature/products/api/productsService.dart';
import 'package:flutter_application_1/feature/products/data/models/productResponse.dart';
import 'package:flutter_application_1/feature/cart/cart_store.dart';
import 'package:flutter_application_1/feature/products/logic/review_eligibility.dart';
import 'package:flutter_application_1/feature/products/presentation/reviewsScreen.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({
    super.key,
    required this.productId,
    this.variants,
  });

  /// Один из id варианта (для избранного/отзывов при загрузке по сети).
  final int productId;

  /// Несколько строк API с одним названием пиццы: размер/толщина и цена выбираются по варианту.
  final List<ProductResponse>? variants;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final _service = ProductsService();
  late Future<ProductResponse?> _future;
  late Future<bool> _reviewEligibleFuture;
  List<ProductResponse>? _prefetched;
  String _selectedSize = '';
  String _selectedThickness = '';

  @override
  void initState() {
    super.initState();
    if (widget.variants != null && widget.variants!.isNotEmpty) {
      _prefetched = widget.variants;
    } else {
      _future = _service.getById(widget.productId);
    }
    _reviewEligibleFuture = ReviewEligibility.userHasOrderedProduct(widget.productId);
  }

  List<String> _splitOptions(String? value) {
    if (value == null || value.trim().isEmpty) return const [];
    return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  String _effectiveOption(List<String> options, String current) {
    if (options.isEmpty) return '';
    if (current.isNotEmpty && options.contains(current)) return current;
    return options.first;
  }

  String _formatPrice(double price) {
    if (price % 1 == 0) return price.toInt().toString();
    return price.toStringAsFixed(2).replaceAll('.', ',');
  }

  String _cartSubtitle(String size, String thickness) {
    final parts = <String>[];
    if (size.isNotEmpty) parts.add(size);
    if (thickness.isNotEmpty) parts.add(thickness);
    return parts.join(', ');
  }

  /// Один товар или варианты из одной строки — списки из полей через запятую.
  /// Несколько строк каталога — объединение размеров/толщин по всем вариантам.
  List<String> _sizesForGroup(List<ProductResponse> group) {
    if (group.length == 1) return _splitOptions(group.first.sizePizza);
    final set = <String>{};
    for (final v in group) {
      set.addAll(_splitOptions(v.sizePizza));
    }
    return set.toList();
  }

  List<String> _thicknessesForGroup(List<ProductResponse> group) {
    if (group.length == 1) return _splitOptions(group.first.thicknessPizza);
    final set = <String>{};
    for (final v in group) {
      set.addAll(_splitOptions(v.thicknessPizza));
    }
    return set.toList();
  }

  ProductResponse _resolveVariant(List<ProductResponse> group, String size, String thickness) {
    if (group.length == 1) return group.first;
    for (final v in group) {
      final sz = _splitOptions(v.sizePizza);
      final th = _splitOptions(v.thicknessPizza);
      final sizeOk = size.isEmpty || sz.isEmpty || sz.contains(size);
      final thOk = thickness.isEmpty || th.isEmpty || th.contains(thickness);
      if (sizeOk && thOk) return v;
    }
    for (final v in group) {
      final sz = _splitOptions(v.sizePizza);
      if (size.isEmpty || sz.isEmpty || sz.contains(size)) return v;
    }
    return group.first;
  }

  @override
  Widget build(BuildContext context) {
    if (_prefetched != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF2F2F2),
        body: SafeArea(child: _buildScrollContent(context, _prefetched!)),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: FutureBuilder<ProductResponse?>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final p = snapshot.data;
            if (p == null) return const Center(child: Text('Товар не найден'));
            return _buildScrollContent(context, [p]);
          },
        ),
      ),
    );
  }

  Widget _buildScrollContent(BuildContext context, List<ProductResponse> group) {
    final display = group.first;
    final sizes = _sizesForGroup(group);
    final thicknesses = _thicknessesForGroup(group);
    final sizeSelected = _effectiveOption(sizes, _selectedSize);
    final thicknessSelected = _effectiveOption(thicknesses, _selectedThickness);
    final line = _resolveVariant(group, sizeSelected, thicknessSelected);
    final url = resolveProductImageUrl(line.imgUrl);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: FutureBuilder<bool>(
              future: _reviewEligibleFuture,
              builder: (context, snap) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReviewsScreen(productId: line.id),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D9D9),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Text('отзывы'),
                      ),
                    ),
                    if (snap.data == false) ...[
                      const SizedBox(height: 6),
                      const SizedBox(
                        width: 240,
                        child: Text(
                          'Оставить отзыв можно после заказа этого товара',
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 11, color: Colors.black45, height: 1.25),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: _ProductFavoriteHeart(productId: line.id),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              width: 280,
              height: 280,
              child: url == null
                  ? const ColoredBox(
                      color: Color(0xFFECECEC),
                      child: Icon(Icons.local_pizza, size: 96, color: Colors.black45),
                    )
                  : Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: Color(0xFFECECEC),
                        child: Icon(Icons.local_pizza, size: 96, color: Colors.black45),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Text(display.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text(
            display.description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black45, fontSize: 20, height: 1.3),
          ),
          const SizedBox(height: 12),
          if (sizes.isNotEmpty)
            _OptionPillGroup(
              options: sizes,
              selected: sizeSelected,
              onSelect: (v) => setState(() => _selectedSize = v),
            ),
          if (thicknesses.isNotEmpty) const SizedBox(height: 10),
          if (thicknesses.isNotEmpty)
            _OptionPillGroup(
              options: thicknesses,
              selected: thicknessSelected,
              onSelect: (v) => setState(() => _selectedThickness = v),
            ),
          const SizedBox(height: 52),
          ListenableBuilder(
            listenable: CartStore.instance,
            builder: (context, _) {
              final sub = _cartSubtitle(sizeSelected, thicknessSelected);
              final inCart = CartStore.instance.quantityInCartFor(line.id, sub);
              final outOfStock = line.stock <= 0;
              final atCap = !outOfStock && inCart >= line.stock;
              final canAdd = !outOfStock && !atCap;
              return SizedBox(
                width: 300,
                height: 46,
                child: ElevatedButton(
                  onPressed: canAdd
                      ? () async {
                          final r = await CartStore.instance.addOrIncrement(
                            productId: line.id,
                            title: display.title,
                            imgUrl: line.imgUrl,
                            subtitle: sub,
                            unitPrice: line.basePrice,
                            stock: line.stock,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                r.ok
                                    ? 'Добавлено в корзину'
                                    : (r.error ?? 'Не удалось добавить в корзину'),
                              ),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD9D9D9),
                    foregroundColor: Colors.black,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: Text(
                    outOfStock
                        ? 'Нет в наличии'
                        : '+${_formatPrice(line.basePrice)} руб',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProductFavoriteHeart extends StatefulWidget {
  const _ProductFavoriteHeart({required this.productId});

  final int productId;

  @override
  State<_ProductFavoriteHeart> createState() => _ProductFavoriteHeartState();
}

class _ProductFavoriteHeartState extends State<_ProductFavoriteHeart> {
  final _favorites = FavoritesService();
  bool _busy = false;
  int? _favoriteRowId;

  @override
  void initState() {
    super.initState();
    _syncFromServer();
  }

  @override
  void didUpdateWidget(covariant _ProductFavoriteHeart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId) {
      _favoriteRowId = null;
      _syncFromServer();
    }
  }

  Future<void> _syncFromServer() async {
    final list = await _favorites.getAll();
    if (!mounted) return;
    int? rowId;
    if (list != null) {
      for (final f in list) {
        if (f.productId == widget.productId) {
          rowId = f.id;
          break;
        }
      }
    }
    setState(() => _favoriteRowId = rowId);
  }

  Future<void> _toggle() async {
    if (_busy) return;
    setState(() => _busy = true);
    if (_favoriteRowId != null) {
      final r = await _favorites.remove(_favoriteRowId!);
      if (!mounted) return;
      setState(() => _busy = false);
      if (r.ok) {
        setState(() => _favoriteRowId = null);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Удалено из избранного')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(r.error ?? 'Не удалось удалить')),
        );
      }
      return;
    }

    final r = await _favorites.add(widget.productId);
    if (!mounted) return;
    setState(() => _busy = false);
    if (r.ok) {
      await _syncFromServer();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Добавлено в избранное')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(r.error ?? 'Не удалось добавить')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filled = _favoriteRowId != null;
    return IconButton(
      onPressed: _busy ? null : _toggle,
      icon: _busy
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              filled ? Icons.favorite : Icons.favorite_border,
              color: filled ? const Color(0xFFFF7A2D) : Colors.black,
            ),
    );
  }
}

class _OptionPillGroup extends StatelessWidget {
  const _OptionPillGroup({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: options.map((e) {
        final isSelected = selected == e;
        return InkWell(
          onTap: () => onSelect(e),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? Colors.black : const Color(0xFF202020),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(e, style: const TextStyle(color: Colors.white, fontSize: 14)),
          ),
        );
      }).toList(),
    );
  }
}
