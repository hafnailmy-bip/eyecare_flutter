
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class UsageAccessService {
  static const MethodChannel _channel =
      MethodChannel('eyecare/usage_access');

  // Memeriksa izin Usage Access.
  static Future<bool> hasUsageAccess() async {
    if (kIsWeb) return false;

    try {
      final result = await _channel.invokeMethod<bool>(
        'hasUsageAccess',
      );

      return result ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  // Membuka pengaturan Usage Access.
  static Future<bool> openUsageAccessSettings() async {
    if (kIsWeb) return false;

    try {
      final result = await _channel.invokeMethod<bool>(
        'openUsageAccessSettings',
      );

      return result ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  // Mengambil statistik penggunaan aplikasi Android hari ini.
  static Future<Map<String, dynamic>?> getTodayUsageStats() async {
    if (kIsWeb) return null;

    try {
      final result = await _channel.invokeMethod<dynamic>(
        'getTodayUsageStats',
      );

      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }

      return null;
    } on PlatformException catch (e) {
      throw Exception(
        e.message ?? 'Gagal membaca penggunaan aplikasi Android.',
      );
    } on MissingPluginException {
      throw Exception(
        'Penghubung Android belum tersedia. Jalankan ulang aplikasi.',
      );
    }
  }
}
