import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/config/app_config.dart';
import 'package:flutter_application_1/feature/products/api/productsService.dart';
import 'package:flutter_application_1/feature/products/data/models/productResponse.dart';
import 'package:flutter_application_1/feature/products/presentation/reviewsScreen.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final int productId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final _service = ProductsService();
  late Future<ProductResponse?> _future;
  String _selectedSize = '';
  String _selectedThickness = '';

  @override
  void initState() {
    super.initState();
    _future = _service.getById(widget.productId);
  }

  String? _imageUrl(String imgUrl) {
    final u = imgUrl.trim();
    if (u.isEmpty) return null;
    final uri = Uri.tryParse(u);
    if (uri != null && uri.hasScheme) return u;
    final base = AppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '');
    final path = u.startsWith('/') ? u : '/$u';
    return '$base$path';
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

  @override
  Widget build(BuildContext context) {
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

            final sizes = _splitOptions(p.sizePizza);
            final thicknesses = _splitOptions(p.thicknessPizza);
            final sizeSelected = _effectiveOption(sizes, _selectedSize);
            final thicknessSelected = _effectiveOption(thicknesses, _selectedThickness);

            final url = _imageUrl(p.imgUrl);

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
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReviewsScreen(productId: widget.productId),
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
                  ),
                  const SizedBox(height: 16),
                  const Align(alignment: Alignment.centerLeft, child: Icon(Icons.favorite, color: Colors.black)),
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
                  Text(p.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),
                  Text(
                    p.description,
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
                  SizedBox(
                    width: 300,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD9D9D9),
                        foregroundColor: Colors.black,
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      child: Text('+${_formatPrice(p.basePrice)} руб'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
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
