import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/theme.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import 'product_detail_page.dart';
import 'product_form_page.dart';

/// Halaman utama katalog produk dengan fitur pencarian serta state loading, kosong, error, dan daftar produk.
class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Tunda pengambilan data awal sampai setelah frame pertama agar tidak memicu notify saat build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<ProductProvider>();
      if (provider.status == ProductStatus.initial) {
        provider.loadProducts();
      }
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;

    final provider = context.read<ProductProvider>();
    if (provider.hasMore &&
        !provider.isLoadingMore &&
        !provider.isFetching &&
        provider.loadMoreError == null) {
      provider.loadMore();
    }
  }

  void _dismissSearchFocus() {
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.jumpTo(0);
    }
  }

  void _clearSearch(ProductProvider provider) {
    _searchController.clear();
    _dismissSearchFocus();
    _scrollToTop();
    provider.clearSearch();
  }

  Future<void> _openCreateForm() async {
    _dismissSearchFocus();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ProductFormPage()));
  }

  Future<void> _openDetail(Product product) async {
    _dismissSearchFocus();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ProductDetailPage(productId: product.id, initialProduct: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Products'),
            if (provider.status == ProductStatus.loaded && provider.total > 0)
              Text(
                '${provider.total} items in catalog',
                style: AppFont.labelSmall.copyWith(
                  fontWeight: FontWeight.w500,
                  fontFeatures: AppFont.tabularFigures,
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add product',
        onPressed: _openCreateForm,
        child: const Icon(Icons.add_rounded),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimen.maxContentWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        textInputAction: TextInputAction.search,
                        onTapOutside: (_) => _dismissSearchFocus(),
                        onChanged: (value) {
                          _scrollToTop();
                          provider.onSearchChanged(value);
                        },
                        onSubmitted: (value) {
                          _dismissSearchFocus();
                          _scrollToTop();
                          provider.searchNow(value);
                        },
                        decoration: InputDecoration(
                          hintText: 'Search products...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColor.inkMuted,
                          ),
                          suffixIcon: ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _searchController,
                            builder: (context, value, _) {
                              final hasText = value.text.isNotEmpty;
                              final isSearchingLoading =
                                  provider.isFetching && provider.isSearching;
                              if (!hasText && !isSearchingLoading) {
                                return const SizedBox.shrink();
                              }

                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isSearchingLoading)
                                    Padding(
                                      padding: EdgeInsets.only(right: 4.w),
                                      child: SizedBox(
                                        width: 16.r,
                                        height: 16.r,
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColor.primary,
                                        ),
                                      ),
                                    ),
                                  if (hasText)
                                    IconButton(
                                      tooltip: 'Clear search',
                                      onPressed: () => _clearSearch(provider),
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      if (provider.isSearching &&
                          provider.status == ProductStatus.loaded) ...[
                        8.0.height,
                        _SearchSummaryStrip(
                          query: provider.searchQuery,
                          total: provider.total,
                          onReset: () => _clearSearch(provider),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Expanded(child: _buildBody(context, provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProductProvider provider) {
    switch (provider.status) {
      case ProductStatus.initial:
      case ProductStatus.loading:
        return const _ProductGridSkeleton();
      case ProductStatus.error:
        return RefreshIndicator(
          onRefresh: () => provider.refreshProducts(),
          child: _CenteredScrollableState(
            child: _StatusMessageView(
              icon: Icons.cloud_off_rounded,
              iconColor: AppColor.error,
              title: 'Unable to load products',
              message: provider.errorMessage,
              action: FilledButton.icon(
                onPressed: () => provider.loadProducts(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ),
          ),
        );
      case ProductStatus.empty:
        final isSearchEmpty = provider.isSearching;
        return RefreshIndicator(
          onRefresh: () => provider.refreshProducts(),
          child: _CenteredScrollableState(
            child: _StatusMessageView(
              icon: isSearchEmpty
                  ? Icons.search_off_rounded
                  : Icons.inventory_2_outlined,
              iconColor: AppColor.inkMuted,
              title: isSearchEmpty
                  ? 'No matching products'
                  : 'No products available',
              message: isSearchEmpty
                  ? 'No products matched "${provider.searchQuery}".'
                  : 'No items were returned from the catalog.',
              action: isSearchEmpty
                  ? OutlinedButton.icon(
                      onPressed: () => _clearSearch(provider),
                      icon: const Icon(Icons.close_rounded),
                      label: const Text('Clear search'),
                    )
                  : OutlinedButton.icon(
                      onPressed: () => provider.refreshProducts(),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Refresh'),
                    ),
            ),
          ),
        );
      case ProductStatus.loaded:
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimen.maxContentWidth,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columnCount = constraints.maxWidth >= 340 ? 2 : 1;
                final rowCount = (provider.products.length / columnCount)
                    .ceil();

                return RefreshIndicator(
                  onRefresh: () => provider.refreshProducts(),
                  child: ListView.builder(
                    controller: _scrollController,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      16.w,
                      6.h,
                      16.w,
                      AppDimen.listBottomPadding,
                    ),
                    itemCount: rowCount + 1,
                    itemBuilder: (context, index) {
                      if (index == rowCount) {
                        return _PaginationFooter(
                          provider: provider,
                          columnCount: columnCount,
                        );
                      }

                      final firstIndex = index * columnCount;
                      final secondIndex = firstIndex + 1;
                      final firstProduct = provider.products[firstIndex];
                      final secondProduct =
                          columnCount > 1 &&
                              secondIndex < provider.products.length
                          ? provider.products[secondIndex]
                          : null;

                      return _ProductGridRow(
                        columnCount: columnCount,
                        first: firstProduct,
                        second: secondProduct,
                        onTap: _openDetail,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        );
    }
  }
}

class _SearchSummaryStrip extends StatelessWidget {
  const _SearchSummaryStrip({
    required this.query,
    required this.total,
    required this.onReset,
  });

  final String query;
  final int total;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final resultLabel = total == 1 ? 'result' : 'results';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColor.primaryContainer,
        borderRadius: BorderRadius.circular(AppDimen.radiusSm),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$total $resultLabel for "$query"',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFont.labelMedium.copyWith(
                color: AppColor.onPrimaryContainer,
                fontFeatures: AppFont.tabularFigures,
              ),
            ),
          ),
          8.0.width,
          TextButton(
            onPressed: onReset,
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

const List<Product> _skeletonProducts = [
  Product(
    id: -1,
    title: 'Handcrafted Ceramic Mug',
    description: 'Stoneware coffee cup with matte glaze.',
    category: 'kitchen-accessories',
    price: 28.00,
    rating: 4.8,
    stock: 14,
    thumbnail: '',
  ),
  Product(
    id: -2,
    title: 'Waxed Canvas Weekender',
    description: 'Durable everyday carry duffel bag.',
    category: 'mens-bags',
    price: 84.50,
    rating: 4.7,
    stock: 9,
    thumbnail: '',
  ),
  Product(
    id: -3,
    title: 'Linen Table Runner',
    description: 'Woven natural textile dining accent.',
    category: 'home-decoration',
    price: 36.00,
    rating: 4.6,
    stock: 22,
    thumbnail: '',
  ),
  Product(
    id: -4,
    title: 'Brass Desk Lamp',
    description: 'Warm directional studio light fixture.',
    category: 'home-decoration',
    price: 112.00,
    rating: 4.9,
    stock: 5,
    thumbnail: '',
  ),
  Product(
    id: -5,
    title: 'Walnut Valet Tray',
    description: 'Carved wooden organizer for daily essentials.',
    category: 'furniture',
    price: 42.00,
    rating: 4.5,
    stock: 18,
    thumbnail: '',
  ),
  Product(
    id: -6,
    title: 'Compact Pour Kettle',
    description: 'Gooseneck stainless brewer kettle.',
    category: 'kitchen-accessories',
    price: 68.00,
    rating: 4.8,
    stock: 11,
    thumbnail: '',
  ),
];

class _ProductGridRow extends StatelessWidget {
  const _ProductGridRow({
    required this.columnCount,
    required this.first,
    this.second,
    this.onTap,
  });

  final int columnCount;
  final Product first;
  final Product? second;
  final ValueChanged<Product>? onTap;

  @override
  Widget build(BuildContext context) {
    if (columnCount == 1) {
      return Padding(
        padding: EdgeInsets.only(bottom: AppDimen.spaceMd),
        child: ProductCard(
          product: first,
          onTap: onTap != null ? () => onTap!(first) : null,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: AppDimen.spaceMd),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ProductCard(
                product: first,
                onTap: onTap != null ? () => onTap!(first) : null,
              ),
            ),
            12.0.width,
            Expanded(
              child: second != null
                  ? ProductCard(
                      product: second!,
                      onTap: onTap != null ? () => onTap!(second!) : null,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({required this.provider, required this.columnCount});

  final ProductProvider provider;
  final int columnCount;

  @override
  Widget build(BuildContext context) {
    if (provider.isLoadingMore) {
      return Skeletonizer(
        enabled: true,
        effect: AppTheme.skeletonEffectFor(context),
        child: Padding(
          padding: EdgeInsets.only(top: AppDimen.spaceXxs),
          child: _ProductGridRow(
            columnCount: columnCount,
            first: _skeletonProducts[0],
            second: columnCount > 1 ? _skeletonProducts[1] : null,
          ),
        ),
      );
    }

    if (provider.loadMoreError != null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: AppDimen.spaceMd),
        child: Column(
          children: [
            Text(
              provider.loadMoreError!,
              textAlign: TextAlign.center,
              style: AppFont.bodySmall.copyWith(color: AppColor.error),
            ),
            8.0.height,
            OutlinedButton.icon(
              onPressed: () => provider.loadMore(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (provider.hasMore) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: AppDimen.spaceSm),
        child: Center(
          child: TextButton(
            onPressed: () => provider.loadMore(),
            style: TextButton.styleFrom(
              minimumSize: Size(120.w, AppDimen.buttonHeight),
            ),
            child: const Text('Load more'),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppDimen.spaceMd),
      child: Text(
        'Showing all ${provider.products.length} products',
        textAlign: TextAlign.center,
        style: AppFont.bodySmall.copyWith(fontFeatures: AppFont.tabularFigures),
      ),
    );
  }
}

class _ProductGridSkeleton extends StatelessWidget {
  const _ProductGridSkeleton();

  @override
  Widget build(BuildContext context) {
    final effect = AppTheme.skeletonEffectFor(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppDimen.maxContentWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columnCount = constraints.maxWidth >= 340 ? 2 : 1;
            final rowCount = (_skeletonProducts.length / columnCount).ceil();

            return Skeletonizer(
              enabled: true,
              effect: effect,
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  16.w,
                  6.h,
                  16.w,
                  AppDimen.listBottomPadding,
                ),
                itemCount: rowCount,
                itemBuilder: (context, index) {
                  final firstIndex = index * columnCount;
                  final secondIndex = firstIndex + 1;
                  final firstProduct = _skeletonProducts[firstIndex];
                  final secondProduct =
                      columnCount > 1 && secondIndex < _skeletonProducts.length
                      ? _skeletonProducts[secondIndex]
                      : null;

                  return _ProductGridRow(
                    columnCount: columnCount,
                    first: firstProduct,
                    second: secondProduct,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CenteredScrollableState extends StatelessWidget {
  const _CenteredScrollableState({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimen.maxMessageWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.all(AppDimen.spaceXl),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatusMessageView extends StatelessWidget {
  const _StatusMessageView({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final isError = iconColor == AppColor.error;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppDimen.statusBadgeSize,
          height: AppDimen.statusBadgeSize,
          decoration: BoxDecoration(
            color: isError ? AppColor.errorBg : AppColor.imageStage,
            borderRadius: BorderRadius.circular(AppDimen.radiusSheet),
          ),
          child: Icon(icon, size: 32.r, color: iconColor),
        ),
        16.0.height,
        Text(title, textAlign: TextAlign.center, style: AppFont.titleLarge),
        8.0.height,
        Text(message, textAlign: TextAlign.center, style: AppFont.bodyMedium),
        20.0.height,
        action,
      ],
    );
  }
}
