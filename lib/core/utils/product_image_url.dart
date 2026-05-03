import 'package:flutter_application_1/core/config/app_config.dart';

/// Собирает полный URL картинки товара из поля `img_url` API.
String? resolveProductImageUrl(String imgUrl) {
  final u = imgUrl.trim();
  if (u.isEmpty) return null;

  final uri = Uri.tryParse(u);
  if (uri != null &&
      uri.hasScheme &&
      (uri.scheme == 'http' || uri.scheme == 'https')) {
    return u;
  }

  final base = AppConfig.apiBaseUrl.replaceAll(RegExp(r'/$'), '');

  if (u.startsWith('/')) {
    return '$base$u';
  }

  if (u.contains('/')) {
    return '$base/$u';
  }

  final prefix = AppConfig.productImageFilesPath.replaceAll(RegExp(r'/$'), '');
  final pfx = prefix.startsWith('/') ? prefix : '/$prefix';
  return '$base$pfx/$u';
}
