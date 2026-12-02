import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_color.dart';

/// Token tipografi responsif untuk gaya Atelier Retail.
abstract final class AppFont {
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle get splashTitle => TextStyle(
        fontSize: 26.sp,
        fontWeight: FontWeight.w700,
        color: AppColor.white,
        letterSpacing: -0.5,
      );

  static TextStyle get splashSubtitle => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: AppColor.splashSubtitle,
        letterSpacing: 0.2,
      );

  static TextStyle get appBarTitle => TextStyle(
        fontSize: 22.sp,
        fontWeight: FontWeight.w700,
        color: AppColor.ink,
        letterSpacing: -0.4,
      );

  static TextStyle get headline => TextStyle(
        fontSize: 24.sp,
        fontWeight: FontWeight.w700,
        color: AppColor.ink,
        letterSpacing: -0.4,
        height: 1.2,
      );

  static TextStyle get titleLarge => TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: AppColor.ink,
      );

  static TextStyle get titleMedium => TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
        color: AppColor.ink,
      );

  static TextStyle get titleSmall => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: AppColor.ink,
        height: 1.25,
      );

  static TextStyle get sectionHeader => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w700,
        color: AppColor.ink,
      );

  static TextStyle get bodyLarge => TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.w400,
        color: AppColor.inkMuted,
        height: 1.55,
      );

  static TextStyle get bodyMedium => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: AppColor.inkMuted,
        height: 1.4,
      );

  static TextStyle get bodySmall => TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
        color: AppColor.inkMuted,
        height: 1.35,
      );

  static TextStyle get labelMedium => TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: AppColor.ink,
      );

  static TextStyle get labelSmall => TextStyle(
        fontSize: 11.sp,
        fontWeight: FontWeight.w600,
        color: AppColor.inkMuted,
      );

  static TextStyle get overline => TextStyle(
        fontSize: 11.sp,
        fontWeight: FontWeight.w600,
        color: AppColor.inkMuted,
        letterSpacing: 0.8,
      );

  static TextStyle get priceCard => TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
        color: AppColor.primary,
        fontFeatures: tabularFigures,
      );

  static TextStyle get priceDetail => TextStyle(
        fontSize: 24.sp,
        fontWeight: FontWeight.w700,
        color: AppColor.primary,
        fontFeatures: tabularFigures,
      );

  static TextStyle get button => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get snackbar => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: AppColor.white,
      );

  static TextTheme get textTheme => TextTheme(
        headlineSmall: headline,
        titleLarge: titleLarge,
        titleMedium: titleMedium,
        titleSmall: titleSmall,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: button,
        labelMedium: labelMedium,
        labelSmall: labelSmall,
      );
}
