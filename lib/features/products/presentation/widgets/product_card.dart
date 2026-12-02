import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/product_image.dart';
import '../../domain/entities/product.dart';

/// Menampilkan ringkasan satu produk dalam kartu galeri bergaya Atelier Retail.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
  });

  final Product product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasStock = product.stock > 0;
    final stockLabel = hasStock ? 'In stock (${product.stock})' : 'Out of stock';
    final stockColor = hasStock ? AppColor.inStockText : AppColor.error;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimen.radiusCard),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: AppDimen.cardImageHeight,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Skeleton.replace(
                        width: double.infinity,
                        height: AppDimen.cardImageHeight,
                        child: ProductImage(
                          localBytes: product.localImageBytes,
                          imageUrl: product.thumbnail,
                          semanticLabel: product.title,
                          width: double.infinity,
                          height: AppDimen.cardImageHeight,
                          borderRadius: 0,
                          fallbackIconSize: 28.r,
                        ),
                      ),
                      Positioned(
                        top: 8.r,
                        left: 8.r,
                        right: 8.r,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColor.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppDimen.radiusXs,
                                  ),
                                ),
                                child: Text(
                                  _formatCategory(product.category),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppFont.labelSmall.copyWith(
                                    color: AppColor.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ),
                            6.0.width,
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColor.card,
                                borderRadius: BorderRadius.circular(
                                  AppDimen.radiusXs,
                                ),
                                border: Border.all(color: AppColor.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 13.r,
                                    color: AppColor.rating,
                                  ),
                                  3.0.width,
                                  Text(
                                    product.rating.toStringAsFixed(1),
                                    style: AppFont.labelSmall.copyWith(
                                      color: AppColor.ink,
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: AppFont.tabularFigures,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppFont.titleSmall,
                      ),
                      if (product.description.trim().isNotEmpty) ...[
                        4.0.height,
                        Text(
                          product.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFont.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: AppFont.priceCard,
                  ),
                  4.0.height,
                  Row(
                    children: [
                      Container(
                        width: 6.r,
                        height: 6.r,
                        decoration: BoxDecoration(
                          color: stockColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      6.0.width,
                      Flexible(
                        child: Text(
                          stockLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFont.labelSmall.copyWith(
                            color: stockColor,
                            fontFeatures: AppFont.tabularFigures,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCategory(String rawCategory) {
    if (rawCategory.isEmpty) return 'General';
    return rawCategory
        .split('-')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
