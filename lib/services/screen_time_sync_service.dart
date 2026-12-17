
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_service.dart';
import 'usage_access_service.dart';

class ScreenTimeSyncService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  // Membaca penggunaan Android dan mengirimkannya ke Laravel.
  static Future<Map<String, dynamic>> syncTodayUsage() async {
    if (kIsWeb) {
      throw Exception(
        'Pemantauan otomatis hanya tersedia pada Android.',
      );
    }

    final hasAccess =
        await UsageAccessService.hasUsageAccess();

    if (!hasAccess) {
      throw Exception(
        'Izin Usage Access belum diberikan.',
      );
    }

    final token = await _storage.read(
      key: 'auth_token',
    );

    if (token == null || token.isEmpty) {
      throw Exception(
        'Token login tidak ditemukan. Silakan login kembali.',
      );
    }

    final usageData =
        await UsageAccessService.getTodayUsageStats();

    if (usageData == null) {
      throw Exception(
        'Data penggunaan aplikasi Android tidak tersedia.',
      );
    }

    final response = await ApiService.post(
      'screen-time',
      token: token,
      body: {
        'record_date': usageData['record_date'],
        'total_seconds': usageData['total_seconds'],
        'app_count': usageData['app_count'],
        'app_usage_records': usageData['app_usage_records'],
      },
    );

    if (response is! Map ||
        response['success'] != true) {
      throw Exception(
        'Sinkronisasi Screen Time gagal.',
      );
    }

    return Map<String, dynamic>.from(response);
  }
}
