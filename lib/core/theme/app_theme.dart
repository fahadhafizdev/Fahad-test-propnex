import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'app_color.dart';
import 'app_dimen.dart';
import 'app_font.dart';

/// Tema aplikasi Material 3 yang disusun dari AppColor, AppDimen, dan AppFont.
abstract final class AppTheme {
  static final SkeletonizerConfigData skeletonConfig = SkeletonizerConfigData(
    effectResolver: (_) => const ShimmerEffect(
      baseColor: AppColor.skeletonBase,
      highlightColor: AppColor.skeletonHighlight,
    ),
  );

  static PaintingEffect skeletonEffectFor(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const SolidColorEffect(color: AppColor.skeletonBase);
    }
    return const ShimmerEffect(
      baseColor: AppColor.skeletonBase,
      highlightColor: AppColor.skeletonHighlight,
    );
  }

  static ThemeData get light {
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppDimen.radiusMd),
      borderSide: const BorderSide(color: AppColor.border),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: AppColor.lightColorScheme,
      scaffoldBackgroundColor: AppColor.surface,
      textTheme: AppFont.textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColor.surface,
        foregroundColor: AppColor.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: const Border(bottom: BorderSide(color: AppColor.border)),
        titleTextStyle: AppFont.appBarTitle,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColor.card,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimen.radiusCard),
          side: const BorderSide(color: AppColor.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColor.card,
        hintStyle: AppFont.bodyMedium,
        labelStyle: AppFont.bodyMedium,
        contentPadding: AppDimen.inputPadding,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimen.radiusMd),
          borderSide: const BorderSide(color: AppColor.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimen.radiusMd),
          borderSide: const BorderSide(color: AppColor.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimen.radiusMd),
          borderSide: const BorderSide(color: AppColor.error, width: 1.5),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColor.primary,
        foregroundColor: AppColor.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimen.radiusLg),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColor.ink,
        contentTextStyle: AppFont.snackbar,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimen.radiusMd),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: Size(120.w, AppDimen.buttonHeight),
          textStyle: AppFont.button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimen.radiusMd),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size(120.w, AppDimen.buttonHeight),
          foregroundColor: AppColor.ink,
          textStyle: AppFont.button,
          side: const BorderSide(color: AppColor.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimen.radiusMd),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColor.primary,
          textStyle: AppFont.button,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColor.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimen.radiusDialog),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColor.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimen.radiusSheet),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColor.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
