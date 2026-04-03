import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_client.dart';
import 'package:flutter_application_1/feature/products/data/models/reviewResponse.dart';

class CreateReviewResult {
  const CreateReviewResult({required this.ok, this.errorMessage});

  final bool ok;
  final String? errorMessage;
}

class ReviewsService {
  ReviewsService({Dio? dio}) : _dio = dio ?? DioClient.instance;

  final Dio _dio;

  Future<List<ReviewResponse>> getByProductId(int productId) async {
    final tries = [
      () => _dio.get('/api/reviews/product/$productId'),
      () => _dio.get('/api/products/$productId/reviews'),
      () => _dio.get('/api/reviews', queryParameters: {'product_id': productId}),
    ];

    for (final call in tries) {
      try {
        final response = await call();
        final data = response.data;
        if (data is List) {
          return data
              .whereType<Map>()
              .map((e) => ReviewResponse.fromJson(e.cast<String, dynamic>()))
              .toList();
        }
        if (data is Map && data['items'] is List) {
          final items = data['items'] as List;
          return items
              .whereType<Map>()
              .map((e) => ReviewResponse.fromJson(e.cast<String, dynamic>()))
              .toList();
        }
      } catch (_) {}
    }
    return const [];
  }

  Future<CreateReviewResult> create({
    required int productId,
    required int rating,
    required String comment,
  }) async {
    final tries = [
      () => _dio.post(
            '/api/reviews',
            data: {
              'product_id': productId,
              'rating': rating,
              'comment': comment,
            },
          ),
      () => _dio.post(
            '/api/products/$productId/reviews',
            data: {'rating': rating, 'comment': comment},
          ),
    ];

    for (final call in tries) {
      try {
        await call();
        return const CreateReviewResult(ok: true);
      } on DioException catch (e) {
        final msg = _parseError(e);
        if (e.response?.statusCode == 404) continue;
        return CreateReviewResult(ok: false, errorMessage: msg);
      } catch (e) {
        return CreateReviewResult(ok: false, errorMessage: e.toString());
      }
    }
    return const CreateReviewResult(ok: false, errorMessage: 'Не удалось отправить отзыв');
  }

  String? _parseError(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['error'] != null) {
      return data['error'].toString();
    }
    return e.message;
  }
}
