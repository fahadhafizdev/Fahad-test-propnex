import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/product_image.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_product_by_id.dart';
import '../helpers/product_share_helper.dart';
import '../providers/product_detail_provider.dart';
import '../providers/product_provider.dart';
import 'product_form_page.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({
    super.key,
    required this.productId,
    this.initialProduct,
  });

  final int productId;
  final Product? initialProduct;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProductDetailProvider>(
      create: (ctx) => ProductDetailProvider(
        getProductById: ctx.read<GetProductById>(),
      ),
      child: _ProductDetailView(
        productId: productId,
        initialProduct: initialProduct,
      ),
    );
  }
}

class _ProductDetailView extends StatefulWidget {
  const _ProductDetailView({
    required this.productId,
    this.initialProduct,
  });

  final int productId;
  final Product? initialProduct;

  @override
  State<_ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<_ProductDetailView> {
  static const Product _skeletonProduct = Product(
    id: -1,
    title: 'Handcrafted Atelier Product Title',
    description:
        'Detailed product overview describing materials, craftsmanship, and everyday utility.',
    category: 'home-decoration',
    price: 89.00,
    rating: 4.8,
    stock: 16,
    thumbnail: '',
  );

  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    // Tunggu frame pertama selesai sebelum memuat detail produk.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductDetailProvider>().loadDetail(
            widget.productId,
            initialProduct: widget.initialProduct,
          );
    });
  }

  Future<void> _openEdit(Product product) async {
    final detailProvider = context.read<ProductDetailProvider>();
    final updated = await Navigator.of(context).push<Product>(
      MaterialPageRoute<Product>(
        builder: (_) => ProductFormPage(product: product),
      ),
    );
    if (updated != null && mounted) {
      detailProvider.applyUpdatedProduct(updated);
    }
  }

  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete product?'),
          content: Text('Remove "${product.title}" from the product list?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColor.error,
                foregroundColor: AppColor.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final detailProvider = context.read<ProductDetailProvider>();
    final listProvider = context.read<ProductProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      await detailProvider.deleteCurrent(listProvider);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Product deleted')),
      );
      navigator.pop();
    } on AppException catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Failed to delete product.')),
      );
    }
  }

  Rect? _shareOriginFromContext(BuildContext shareContext) {
    final renderObject = shareContext.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return null;
    }
    final size = renderObject.size;
    final offset = renderObject.localToGlobal(Offset.zero);
    if (size.isEmpty ||
        !offset.dx.isFinite ||
        !offset.dy.isFinite ||
        !size.width.isFinite ||
        !size.height.isFinite) {
      return null;
    }
    return offset & size;
  }

  Future<void> _copyShareTextFallback(
    ScaffoldMessengerState messenger,
    String text,
    String successMessage,
  ) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal membagikan produk saat ini.')),
      );
    }
  }

  Future<void> _shareProduct(BuildContext shareContext, Product product) async {
    if (_isSharing) return;
    final messenger = ScaffoldMessenger.of(context);
    final shareText = ProductShareHelper.buildShareText(product);
    final sharePositionOrigin = _shareOriginFromContext(shareContext);

    setState(() => _isSharing = true);
    try {
      await ProductShareHelper.shareProduct(
        product,
        sharePositionOrigin: sharePositionOrigin,
      );
    } on MissingPluginException catch (e) {
      debugPrint('Plugin share belum terdaftar pada build native: $e');
      if (!mounted) return;
      await _copyShareTextFallback(
        messenger,
        shareText,
        'Detail produk disalin ke clipboard. Hentikan lalu jalankan ulang aplikasi untuk mengaktifkan native share.',
      );
    } on PlatformException catch (e) {
      debugPrint('Native share gagal (${e.code}): ${e.message}');
      if (!mounted) return;
      await _copyShareTextFallback(
        messenger,
        shareText,
        'Native share tidak tersedia. Detail produk disalin ke clipboard.',
      );
    } catch (e) {
      debugPrint('Gagal membagikan produk: $e');
      if (!mounted) return;
      await _copyShareTextFallback(
        messenger,
        shareText,
        'Native share tidak tersedia. Detail produk disalin ke clipboard.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductDetailProvider>();
    final isSkeletonLoading = provider.status == ProductDetailStatus.initial ||
        provider.status == ProductDetailStatus.loading;
    final loadedProduct =
        provider.status == ProductDetailStatus.loaded ? provider.product : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Detail'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: Builder(
              builder: (shareContext) {
                final canShare =
                    loadedProduct != null && !provider.isDeleting && !_isSharing;
                return IconButton(
                  tooltip: 'Share product',
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColor.primaryContainer,
                    foregroundColor: AppColor.onPrimaryContainer,
                    disabledBackgroundColor: AppColor.imageStage,
                    disabledForegroundColor: AppColor.inkMuted,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppDimen.radiusMd),
                      side: const BorderSide(color: AppColor.border),
                    ),
                  ),
                  onPressed: canShare
                      ? () => _shareProduct(shareContext, loadedProduct)
                      : null,
                  icon: _isSharing
                      ? SizedBox(
                          width: 18.r,
                          height: 18.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColor.onPrimaryContainer,
                          ),
                        )
                      : Icon(Icons.share_rounded, size: 22.r),
                );
              },
            ),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(context, provider)),
      bottomNavigationBar: loadedProduct != null
          ? _buildBottomActionBar(provider, loadedProduct)
          : isSkeletonLoading
              ? Skeletonizer(
                  enabled: true,
                  effect: AppTheme.skeletonEffectFor(context),
                  child: _buildBottomActionBar(
                    provider,
                    _skeletonProduct,
                    disabled: true,
                  ),
                )
              : null,
    );
  }

  Widget _buildBottomActionBar(
    ProductDetailProvider provider,
    Product product, {
    bool disabled = false,
  }) {
    final actionsDisabled = disabled || provider.isDeleting;

    return Container(
      decoration: const BoxDecoration(
        color: AppColor.card,
        border: Border(top: BorderSide(color: AppColor.border)),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.center,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimen.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          actionsDisabled ? null : () => _openEdit(product),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                  12.0.width,
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColor.error,
                        foregroundColor: AppColor.onError,
                      ),
                      onPressed: actionsDisabled
                          ? null
                          : () => _confirmDelete(product),
                      icon: provider.isDeleting
                          ? SizedBox(
                              width: 18.r,
                              height: 18.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColor.onError,
                              ),
                            )
                          : const Icon(Icons.delete_outline_rounded),
                      label: Text(
                        provider.isDeleting ? 'Deleting...' : 'Delete',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProductDetailProvider provider) {
    switch (provider.status) {
      case ProductDetailStatus.initial:
      case ProductDetailStatus.loading:
        return Skeletonizer(
          enabled: true,
          effect: AppTheme.skeletonEffectFor(context),
          child: _buildLoadedContent(_skeletonProduct),
        );
      case ProductDetailStatus.error:
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimen.maxMessageWidth,
            ),
            child: Padding(
              padding: EdgeInsets.all(AppDimen.spaceXl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 48.r,
                    color: AppColor.error,
                  ),
                  16.0.height,
                  Text(
                    'Unable to load product',
                    textAlign: TextAlign.center,
                    style: AppFont.titleLarge,
                  ),
                  8.0.height,
                  Text(
                    provider.errorMessage,
                    textAlign: TextAlign.center,
                    style: AppFont.bodyMedium,
                  ),
                  20.0.height,
                  FilledButton.icon(
                    onPressed: () => provider.loadDetail(
                      widget.productId,
                      initialProduct: widget.initialProduct,
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        );
      case ProductDetailStatus.loaded:
        return _buildLoadedContent(provider.product!);
    }
  }

  Widget _buildLoadedContent(Product product) {
    final hasStock = product.stock > 0;
    final stockText =
        hasStock ? 'In stock (${product.stock})' : 'Out of stock';
    final stockBg = hasStock ? AppColor.inStockBg : AppColor.errorBg;
    final stockFg = hasStock ? AppColor.inStockText : AppColor.error;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimen.maxContentWidth,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppDimen.radiusLg),
                  border: Border.all(color: AppColor.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimen.radiusLg - 1),
                  child: Skeleton.replace(
                    width: double.infinity,
                    height: AppDimen.detailHeroHeight,
                    child: ProductImage(
                      localBytes: product.localImageBytes,
                      imageUrl: product.thumbnail,
                      semanticLabel: product.title,
                      width: double.infinity,
                      height: AppDimen.detailHeroHeight,
                      borderRadius: 0,
                      fallbackIconSize: 44.r,
                    ),
                  ),
                ),
              ),
                  16.0.height,
                  Wrap(
                    spacing: AppDimen.spaceSm,
                    runSpacing: AppDimen.spaceSm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.primaryContainer,
                          borderRadius: BorderRadius.circular(
                            AppDimen.radiusSm,
                          ),
                        ),
                        child: Text(
                          ProductShareHelper.formatCategory(product.category),
                          style: AppFont.labelMedium.copyWith(
                            color: AppColor.onPrimaryContainer,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: stockBg,
                          borderRadius: BorderRadius.circular(
                            AppDimen.radiusSm,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6.r,
                              height: 6.r,
                              decoration: BoxDecoration(
                                color: stockFg,
                                shape: BoxShape.circle,
                              ),
                            ),
                            6.0.width,
                            Text(
                              stockText,
                              style: AppFont.labelMedium.copyWith(
                                color: stockFg,
                                fontFeatures: AppFont.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  12.0.height,
                  Text(product.title, style: AppFont.headline),
                  16.0.height,
                  Card(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('PRICE', style: AppFont.overline),
                                4.0.height,
                                Text(
                                  '\$${product.price.toStringAsFixed(2)}',
                                  style: AppFont.priceDetail,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40.h,
                            color: AppColor.border,
                            margin: EdgeInsets.symmetric(horizontal: 16.w),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('RATING', style: AppFont.overline),
                              6.0.height,
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 20.r,
                                    color: AppColor.rating,
                                  ),
                                  4.0.width,
                                  Text(
                                    product.rating.toStringAsFixed(1),
                                    style: AppFont.titleMedium.copyWith(
                                      fontFeatures: AppFont.tabularFigures,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  14.0.height,
                  Card(
                    child: SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: AppDimen.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Description', style: AppFont.sectionHeader),
                            8.0.height,
                            Text(
                              product.description.isEmpty
                                  ? 'No description provided.'
                                  : product.description,
                              style: AppFont.bodyLarge,
                            ),
                          ],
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
