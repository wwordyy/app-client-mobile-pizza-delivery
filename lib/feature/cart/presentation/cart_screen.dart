import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/product_image_url.dart';
import 'package:flutter_application_1/core/widgets/app_drawer.dart';
import 'package:flutter_application_1/core/widgets/pizzeria_logo.dart';
import 'package:flutter_application_1/feature/cart/cart_store.dart';
import 'package:flutter_application_1/feature/checkout/presentation/checkout_screen.dart';
import 'package:flutter_application_1/feature/cart/data/cart_item.dart';
import 'package:flutter_application_1/feature/products/api/productsService.dart';
import 'package:flutter_application_1/feature/products/data/models/productResponse.dart';
import 'package:flutter_application_1/feature/products/presentation/productDetailsScreen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  static const routeName = '/cart';

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _store = CartStore.instance;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onCart);
    _loadCart();
  }

  Future<void> _loadCart() async {
    setState(() => _loading = true);
    await _store.refresh();
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _store.removeListener(_onCart);
    super.dispose();
  }

  void _onCart() => setState(() {});

  String _formatSum(double v) => v.round().toString();

  String _formatUnitPrice(double v) {
    if (v % 1 == 0) return '${v.toInt()} руб';
    return '${v.toStringAsFixed(0)} руб';
  }

  @override
  Widget build(BuildContext context) {
    final items = _store.items;
    final total = _store.totalRub;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Builder(
          builder: (scaffoldContext) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
              child: Row(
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
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  const Text(
                    'Корзина',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  Text(
                    'Сумма заказа: ${_formatSum(total)} Р',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF7A2D)))
                  : items.isEmpty
                  ? const Center(child: Text('Корзина пуста'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 20),
                      itemBuilder: (context, index) {
                        return _CartLine(
                          item: items[index],
                          unitLabel: _formatUnitPrice(items[index].unitPrice),
                          onMinus: () async {
                            final q = _store.items[index].quantity;
                            final r = await _store.setQuantity(index, q - 1);
                            if (!context.mounted) return;
                            if (!r.ok && (r.error ?? '').isNotEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(r.error!)),
                              );
                            }
                          },
                          onPlus: () async {
                            final line = _store.items[index];
                            if (!line.canIncrement) return;
                            final r = await _store.setQuantity(index, line.quantity + 1);
                            if (!context.mounted) return;
                            if (!r.ok && (r.error ?? '').isNotEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(r.error!)),
                              );
                            }
                          },
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SizedBox(
                height: 50,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: items.isEmpty
                      ? null
                      : () => Navigator.of(context).pushNamed(CheckoutScreen.routeName),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD9D9D9),
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: const Color(0xFFE0E0E0),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Оформить заказ',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine({
    required this.item,
    required this.unitLabel,
    required this.onMinus,
    required this.onPlus,
  });

  final CartItem item;
  final String unitLabel;
  final Future<void> Function() onMinus;
  final Future<void> Function() onPlus;

  void _openProduct(BuildContext context) {
    if (item.productId <= 0) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailsScreen(productId: item.productId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _openProduct(context),
            borderRadius: BorderRadius.circular(999),
            child: _CartLineThumbnail(
              productId: item.productId,
              imgUrl: item.imgUrl,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => _openProduct(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    if (item.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.subtitle,
                        style: const TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    unitLabel,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8E8E8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: onMinus,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            child: Text('-', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Opacity(
                          opacity: item.canIncrement ? 1 : 0.35,
                          child: InkWell(
                            onTap: item.canIncrement ? onPlus : null,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              child: Text('+', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Превью из строки корзины; если `img_url` пустой — подгружает товар по `product_id` (как в меню).
class _CartLineThumbnail extends StatefulWidget {
  const _CartLineThumbnail({
    required this.productId,
    required this.imgUrl,
  });

  final int productId;
  final String imgUrl;

  @override
  State<_CartLineThumbnail> createState() => _CartLineThumbnailState();
}

class _CartLineThumbnailState extends State<_CartLineThumbnail> {
  final _products = ProductsService();
  Future<ProductResponse?>? _productFuture;

  @override
  void initState() {
    super.initState();
    _scheduleFallback();
  }

  @override
  void didUpdateWidget(covariant _CartLineThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imgUrl != widget.imgUrl || oldWidget.productId != widget.productId) {
      _scheduleFallback();
    }
  }

  void _scheduleFallback() {
    final direct = resolveProductImageUrl(widget.imgUrl);
    if (direct != null) {
      _productFuture = null;
      return;
    }
    if (widget.productId > 0) {
      _productFuture = _products.getById(widget.productId);
    } else {
      _productFuture = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final direct = resolveProductImageUrl(widget.imgUrl);
    if (direct != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 72,
          height: 72,
          color: const Color(0xFFF2F2F2),
          child: Image.network(
            direct,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _fallbackPlaceholder(),
          ),
        ),
      );
    }

    final future = _productFuture;
    if (future == null) {
      return _fallbackPlaceholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        width: 72,
        height: 72,
        child: FutureBuilder<ProductResponse?>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Container(
                color: const Color(0xFFF2F2F2),
                alignment: Alignment.center,
                child: const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFFF7A2D),
                  ),
                ),
              );
            }
            final p = snapshot.data;
            final u = p != null ? resolveProductImageUrl(p.imgUrl) : null;
            if (u != null) {
              return Container(
                color: const Color(0xFFF2F2F2),
                child: Image.network(
                  u,
                  fit: BoxFit.cover,
                  width: 72,
                  height: 72,
                  errorBuilder: (_, __, ___) => _fallbackPlaceholder(),
                ),
              );
            }
            return _fallbackPlaceholder();
          },
        ),
      ),
    );
  }

  Widget _fallbackPlaceholder() {
    return Container(
      width: 72,
      height: 72,
      color: const Color(0xFFF2F2F2),
      child: const Icon(Icons.local_pizza, color: Colors.black38),
    );
  }
}
