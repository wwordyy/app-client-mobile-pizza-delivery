import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/config/input_limits.dart';
import 'package:flutter_application_1/feature/products/api/reviewsService.dart';
import 'package:flutter_application_1/feature/products/data/models/reviewResponse.dart';
import 'package:flutter_application_1/feature/products/logic/review_eligibility.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key, required this.productId});

  final int productId;

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  final _service = ReviewsService();
  bool _loading = true;
  List<ReviewResponse> _reviews = const [];
  bool _canLeaveReview = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await _service.getByProductId(widget.productId);
    final canReview = await ReviewEligibility.userHasOrderedProduct(widget.productId);
    if (!mounted) return;
    setState(() {
      _reviews = data;
      _canLeaveReview = canReview;
      _loading = false;
    });
  }

  Future<void> _openCreateDialog() async {
    if (!_canLeaveReview) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Отзыв можно оставить только после заказа этого товара'),
        ),
      );
      return;
    }
    int rating = 5;
    final controller = TextEditingController();
    final submit = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Оставить отзыв'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final starIndex = i + 1;
                      return IconButton(
                        onPressed: () => setStateDialog(() => rating = starIndex),
                        icon: Icon(
                          starIndex <= rating ? Icons.star : Icons.star_border,
                          color: const Color(0xFFFFB300),
                        ),
                      );
                    }),
                  ),
                  TextField(
                    controller: controller,
                    maxLength: InputLimits.reviewComment,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Комментарий (необязательно)',
                      border: OutlineInputBorder(),
                      counterText: '',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Отмена'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Отправить'),
                ),
              ],
            );
          },
        );
      },
    );

    if (submit != true) {
      controller.dispose();
      return;
    }

    final result = await _service.create(
      productId: widget.productId,
      rating: rating,
      comment: controller.text.trim(),
    );
    controller.dispose();

    if (!mounted) return;

    if (result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Отзыв отправлен')),
      );
      _load();
    } else {
      final msg = result.errorMessage ?? 'Не удалось отправить отзыв';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12),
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
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.only(left: 18),
                child: Text('ОТЗЫВЫ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: Colors.black45),
              const SizedBox(height: 18),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _reviews.isEmpty
                        ? const Center(child: Text('Пока нет отзывов'))
                        : ListView.separated(
                            itemCount: _reviews.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 28),
                            itemBuilder: (_, index) {
                              final item = _reviews[index];
                              return Padding(
                                padding: const EdgeInsets.only(left: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.comment.isEmpty ? 'Без комментария' : item.comment,
                                      style: const TextStyle(fontSize: 17, color: Colors.black87),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: List.generate(5, (i) {
                                        final filled = i < item.rating;
                                        return Padding(
                                          padding: const EdgeInsets.only(right: 6),
                                          child: Icon(
                                            filled ? Icons.star : Icons.star_border,
                                            color: const Color(0xFFBDBDBD),
                                            size: 28,
                                          ),
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
              Center(
                child: _canLeaveReview
                    ? SizedBox(
                        width: 240,
                        height: 42,
                        child: ElevatedButton(
                          onPressed: _openCreateDialog,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD9D9D9),
                            foregroundColor: Colors.black,
                            shape: const StadiumBorder(),
                            elevation: 0,
                          ),
                          child: const Text('Оставить отзыв'),
                        ),
                      )
                    : const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Отзыв можно оставить только после оформления заказа с этим товаром',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.35),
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
