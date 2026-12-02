import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Hasil pengecekan dan permintaan izin runtime pada perangkat.
enum AppPermissionResult {
  granted,
  denied,
  permanentlyDenied,
}

/// Layanan terpusat untuk memeriksa dan meminta izin runtime Android memakai permission_handler.
class AppPermissionService {
  const AppPermissionService();

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Memeriksa lalu meminta izin kamera khusus perangkat Android.
  Future<AppPermissionResult> requestCameraPermission() async {
    if (!_isAndroid) {
      return AppPermissionResult.granted;
    }

    try {
      var status = await Permission.camera.status;
      if (status.isGranted || status.isLimited) {
        return AppPermissionResult.granted;
      }
      if (status.isPermanentlyDenied || status.isRestricted) {
        return AppPermissionResult.permanentlyDenied;
      }

      status = await Permission.camera.request();
      if (status.isGranted || status.isLimited) {
        return AppPermissionResult.granted;
      }
      if (status.isPermanentlyDenied || status.isRestricted) {
        return AppPermissionResult.permanentlyDenied;
      }
      return AppPermissionResult.denied;
    } on MissingPluginException catch (e) {
      debugPrint(
        'Plugin permission_handler belum terdaftar di build native: $e',
      );
      return AppPermissionResult.granted;
    } on UnsupportedError catch (e) {
      debugPrint('Izin kamera tidak didukung pada platform ini: $e');
      return AppPermissionResult.granted;
    }
  }

  /// Membuka halaman pengaturan aplikasi Android agar pengguna dapat mengaktifkan izin manual.
  Future<bool> openSystemSettings() async {
    if (!_isAndroid) {
      return false;
    }

    try {
      return await openAppSettings();
    } on MissingPluginException catch (e) {
      debugPrint('Gagal membuka pengaturan aplikasi: $e');
      return false;
    } on UnsupportedError {
      return false;
    }
  }
}
