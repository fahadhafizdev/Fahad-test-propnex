import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Helper jarak SizedBox responsif berbasis flutter_screenutil.
extension AppSpaceExtension on num {
  SizedBox get height => SizedBox(height: toDouble().h);
  SizedBox get width => SizedBox(width: toDouble().w);
}

/// Token spasi, radius sudut, dan dimensi responsif.
abstract final class AppDimen {
  static double get spaceXxs => 4.r;
  static double get spaceXs => 6.r;
  static double get spaceSm => 8.r;
  static double get spaceMd => 12.r;
  static double get spaceBase => 16.r;
  static double get spaceLg => 20.r;
  static double get spaceXl => 24.r;
  static double get space2xl => 32.r;

  static double get radiusXs => 6.r;
  static double get radiusSm => 8.r;
  static double get radiusMd => 12.r;
  static double get radiusCard => 14.r;
  static double get radiusLg => 16.r;
  static double get radiusDialog => 18.r;
  static double get radiusSheet => 20.r;
  static double get radiusPill => 99.r;

  static double get buttonHeight => 48.h.clamp(44.0, 56.0).toDouble();
  static double get primaryCtaHeight => 52.h.clamp(48.0, 60.0).toDouble();
  static double get cardImageHeight => 148.h;
  static double get detailHeroHeight => 260.h;
  static double get formPreviewHeight => 188.h;
  static double get splashMarkSize => 76.r;
  static double get splashLoaderWidth => 112.w;
  static double get statusBadgeSize => 68.r;

  static const double maxContentWidth = 720.0;
  static const double maxMessageWidth = 440.0;
  static double get listBottomPadding => 92.h;

  static EdgeInsets get pagePadding => EdgeInsets.all(16.r);
  static EdgeInsets get cardPadding => EdgeInsets.all(16.r);
  static EdgeInsets get inputPadding => EdgeInsets.symmetric(
        horizontal: 14.w,
        vertical: 13.h,
      );
}
