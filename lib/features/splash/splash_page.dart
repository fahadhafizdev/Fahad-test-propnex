import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme.dart';
import '../products/presentation/pages/product_list_page.dart';
import '../products/presentation/providers/product_provider.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.duration = const Duration(milliseconds: 1200),
  });

  final Duration duration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, _navigateToHome);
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
    _timer?.cancel();
    super.dispose();
  }

  void _navigateToHome() {
    if (!mounted) return;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 250),
        pageBuilder: (_, _, _) => const ProductListPage(),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColor.splashBg,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(AppDimen.spaceXl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: AppDimen.splashMarkSize,
                    height: AppDimen.splashMarkSize,
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.circular(AppDimen.radiusSheet),
                      border: Border.all(color: AppColor.splashMarkBorder),
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      size: 36.r,
                      color: AppColor.white,
                    ),
                  ),
                  24.0.height,
                  Text(
                    'Product Catalog',
                    textAlign: TextAlign.center,
                    style: AppFont.splashTitle,
                  ),
                  8.0.height,
                  Text(
                    'Catalog & inventory manager',
                    textAlign: TextAlign.center,
                    style: AppFont.splashSubtitle,
                  ),
                  32.0.height,
                  SizedBox(
                    width: AppDimen.splashLoaderWidth,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppDimen.radiusPill),
                      child: LinearProgressIndicator(
                        minHeight: 3.h,
                        color: AppColor.primary,
                        backgroundColor: AppColor.splashTrackBg,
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
}
