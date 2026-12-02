import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/product.dart';

/// Helper untuk menyusun dan membagikan konten produk menggunakan plugin share_plus.
abstract final class ProductShareHelper {
  /// Menyusun ringkasan teks produk yang rapi untuk dibagikan.
  static String buildShareText(Product product) {
    final stockText =
        product.stock > 0 ? 'In stock (${product.stock})' : 'Out of stock';
    final lines = <String>[
      product.title,
      'Category: ${formatCategory(product.category)}',
      'Price: \$${product.price.toStringAsFixed(2)}',
      'Rating: ${product.rating.toStringAsFixed(1)} / 5',
      'Availability: $stockText',
    ];

    final description = product.description.trim();
    if (description.isNotEmpty) {
      lines
        ..add('')
        ..add(description);
    }

    if (!product.isLocalOnly && product.id > 0) {
      lines
        ..add('')
        ..add(
          '${ApiConstants.baseUrl}${ApiConstants.productsEndpoint}/${product.id}',
        );
    }

    return lines.join('\n');
  }

  /// Memformat slug kategori menjadi label yang mudah dibaca.
  static String formatCategory(String rawCategory) {
    if (rawCategory.isEmpty) return 'General';
    return rawCategory
        .split('-')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  /// Membuka native share sheet melalui share_plus untuk membagikan teks dan foto lokal produk.
  static Future<ShareResult> shareProduct(
    Product product, {
    Rect? sharePositionOrigin,
  }) {
    final shareText = buildShareText(product);
    final trimmedTitle = product.title.trim();
    final subject = trimmedTitle.isEmpty ? null : trimmedTitle;

    final localBytes = product.localImageBytes;
    List<XFile>? files;
    if (localBytes != null && localBytes.isNotEmpty) {
      final meta = _detectImageMeta(localBytes);
      files = [
        XFile.fromData(
          localBytes,
          mimeType: meta.mimeType,
          name: 'product_${product.id}.${meta.extension}',
        ),
      ];
    }

    return SharePlus.instance.share(
      ShareParams(
        text: shareText,
        subject: subject,
        title: subject,
        files: files,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }

  static ({String mimeType, String extension}) _detectImageMeta(
    Uint8List bytes,
  ) {
    if (bytes.length >= 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return (mimeType: 'image/png', extension: 'png');
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return (mimeType: 'image/webp', extension: 'webp');
    }
    return (mimeType: 'image/jpeg', extension: 'jpg');
  }
}
