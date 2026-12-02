import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/theme.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    this.localBytes,
    this.imageUrl = '',
    required this.semanticLabel,
    this.width,
    this.height,
    this.borderRadius,
    this.fit = BoxFit.cover,
    this.fallbackIconSize,
    this.emptyPlaceholder,
  });

  final Uint8List? localBytes;
  final String imageUrl;
  final String semanticLabel;
  final double? width;
  final double? height;
  final double? borderRadius;
  final BoxFit fit;
  final double? fallbackIconSize;
  final Widget? emptyPlaceholder;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius ?? AppDimen.radiusSm;

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(effectiveRadius),
        child: Container(
          width: width,
          height: height,
          color: AppColor.imageStage,
          child: _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (localBytes != null && localBytes!.isNotEmpty) {
      return Image.memory(
        localBytes!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }

    final trimmedUrl = imageUrl.trim();
    if (trimmedUrl.isNotEmpty) {
      final cacheWidth =
          width != null && width!.isFinite ? (width! * 2).round() : null;
      final cacheHeight =
          height != null && height!.isFinite ? (height! * 2).round() : null;

      return CachedNetworkImage(
        imageUrl: trimmedUrl,
        width: width,
        height: height,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 200),
        memCacheWidth: cacheWidth,
        memCacheHeight: cacheHeight,
        placeholder: (_, _) => Center(
          child: SizedBox(
            width: 22.r,
            height: 22.r,
            child: const CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColor.primary,
            ),
          ),
        ),
        errorWidget: (_, _, _) => _fallback(),
      );
    }

    return emptyPlaceholder ?? _fallback();
  }

  Widget _fallback() {
    return Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        size: fallbackIconSize ?? 28.r,
        color: AppColor.inkMuted,
      ),
    );
  }
}
