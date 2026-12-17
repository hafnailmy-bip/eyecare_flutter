
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../services/api_service.dart';
import '../../services/usage_access_service.dart';
import '../../services/screen_time_sync_service.dart';

class ScreenTimePage extends StatefulWidget {
  const ScreenTimePage({super.key});

  @override
  State<ScreenTimePage> createState() => _ScreenTimePageState();
}

class _ScreenTimePageState extends State<ScreenTimePage>
    with WidgetsBindingObserver {
  static const Color primaryGreen = Color(0xFF4F8B65);
  static const Color darkGreen = Color(0xFF263B30);

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool _isLoading = true;
  bool _hasUsageAccess = false;
  bool _isCheckingAccess = true;
  bool _isSyncing = false;

  String? _errorMessage;

  int _totalSeconds = 0;
  List<Map<String, dynamic>> _appUsages = [];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _loadScreenTime();
    _checkUsageAccess();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Memeriksa izin ketika pengguna kembali dari pengaturan Android.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkUsageAccess();
    }
  }

  // Memeriksa status Usage Access.
  Future<void> _checkUsageAccess() async {
    if (kIsWeb) {
      if (!mounted) return;

      setState(() {
        _hasUsageAccess = false;
        _isCheckingAccess = false;
      });

      return;
    }

    final hasAccess = await UsageAccessService.hasUsageAccess();

    if (!mounted) return;

    setState(() {
      _hasUsageAccess = hasAccess;
      _isCheckingAccess = false;
    });
  }

  // Membuka pengaturan Usage Access Android.
  Future<void> _openUsageAccessSettings() async {
    if (kIsWeb) return;

    await UsageAccessService.openUsageAccessSettings();
  }

  // Mengambil data Screen Time dari Laravel.
  Future<void> _loadScreenTime() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = await _storage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        throw Exception(
          'Token login tidak ditemukan. Silakan login kembali.',
        );
      }

      final response = await ApiService.get(
        'screen-time',
        token: token,
      );

      if (response is! Map || response['data'] is! List) {
        throw Exception(
          'Format data Screen Time dari server tidak sesuai.',
        );
      }

      final records = response['data'] as List;

      final today = DateTime.now();

      final todayString =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      Map<String, dynamic>? todayRecord;

      for (final item in records) {
        if (item is! Map) continue;

        final record = Map<String, dynamic>.from(item);
        final recordDate = record['record_date']?.toString() ?? '';

        if (recordDate.startsWith(todayString)) {
          todayRecord = record;
          break;
        }
      }

      int total = 0;
      List<Map<String, dynamic>> apps = [];

      if (todayRecord != null) {
        total = int.tryParse(
              todayRecord['total_seconds']?.toString() ?? '0',
            ) ??
            0;

        final appRecords = todayRecord['app_usage_records'];

        if (appRecords is List) {
          apps = appRecords
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
        }
      }

      if (!mounted) return;

      setState(() {
        _totalSeconds = total;
        _appUsages = apps;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // Sinkronisasi statistik Android ke Laravel.
  Future<void> _syncScreenTime() async {
    if (_isSyncing) return;

    if (kIsWeb) {
      _showMessage(
        'Pemantauan otomatis hanya tersedia di Android.',
        isError: true,
      );
      return;
    }

    if (!_hasUsageAccess) {
      _showMessage(
        'Aktifkan Usage Access terlebih dahulu.',
        isError: true,
      );
      return;
    }

    setState(() {
      _isSyncing = true;
    });

    try {
      await ScreenTimeSyncService.syncTodayUsage();

      await _loadScreenTime();

      if (!mounted) return;

      _showMessage(
        'Data Screen Time berhasil disinkronkan ke server.',
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : primaryGreen,
      ),
    );
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '$hours Jam $minutes Menit';
    }

    return '$minutes Menit';
  }

  String _appName(Map<String, dynamic> app) {
    return (app['app_name'] ??
            app['application_name'] ??
            app['name'] ??
            app['package_name'] ??
            'Aplikasi')
        .toString();
  }

  int _appDuration(Map<String, dynamic> app) {
    return int.tryParse(
          (app['total_seconds'] ??
                  app['usage_seconds'] ??
                  app['duration_seconds'] ??
                  app['seconds'] ??
                  0)
              .toString(),
        ) ??
        0;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: _loadScreenTime,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Screen Time',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pantau durasi penggunaan perangkatmu hari ini.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            if (!kIsWeb) ...[
              _buildUsageAccessCard(),
              const SizedBox(height: 20),
            ],

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: CircularProgressIndicator(
                    color: primaryGreen,
                  ),
                ),
              )
            else if (_errorMessage != null)
              _buildError()
            else
              _buildScreenTimeContent(),
          ],
        ),
      ),
    );
  }

  // Kartu status dan sinkronisasi Usage Access.
  Widget _buildUsageAccessCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFE2F1E6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _hasUsageAccess
                    ? Icons.check_circle
                    : Icons.info_outline,
                color: _hasUsageAccess ? primaryGreen : Colors.orange,
                size: 25,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Pemantauan Otomatis Android',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_isCheckingAccess)
            const Text(
              'Memeriksa izin Usage Access...',
              style: TextStyle(color: Colors.grey),
            )
          else if (_hasUsageAccess)
            const Text(
              'Izin Usage Access sudah aktif. EyeCare dapat membaca statistik penggunaan aplikasi.',
              style: TextStyle(
                color: darkGreen,
                height: 1.5,
              ),
            )
          else
            const Text(
              'Izin Usage Access belum aktif. Aktifkan izin melalui pengaturan Android agar EyeCare dapat membaca statistik penggunaan aplikasi.',
              style: TextStyle(
                color: darkGreen,
                height: 1.5,
              ),
            ),

          const SizedBox(height: 14),

          if (!_isCheckingAccess && !_hasUsageAccess)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _openUsageAccessSettings,
                icon: const Icon(Icons.settings),
                label: const Text('Aktifkan Usage Access'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),

          if (_hasUsageAccess) ...[
            const Row(
              children: [
                Icon(
                  Icons.verified,
                  color: primaryGreen,
                  size: 18,
                ),
                SizedBox(width: 7),
                Text(
                  'Izin berhasil diberikan',
                  style: TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSyncing ? null : _syncScreenTime,
                icon: _isSyncing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.sync),
                label: Text(
                  _isSyncing
                      ? 'Sedang Menyinkronkan...'
                      : 'Sinkronkan Sekarang',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScreenTimeContent() {
    final maxDuration = _appUsages.isEmpty
        ? 1
        : _appUsages
            .map(_appDuration)
            .reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFE2F1E6),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.timer_outlined,
                size: 45,
                color: primaryGreen,
              ),
              const SizedBox(height: 12),
              const Text(
                'Total Penggunaan Hari Ini',
                style: TextStyle(color: darkGreen),
              ),
              const SizedBox(height: 8),
              Text(
                _formatDuration(_totalSeconds),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Data diambil dari server EyeCare',
                style: TextStyle(color: darkGreen),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Penggunaan Aplikasi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),

        const SizedBox(height: 14),

        if (_appUsages.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'Belum ada data penggunaan aplikasi untuk hari ini.',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          )
        else
          ..._appUsages.map((app) {
            final duration = _appDuration(app);
            final progress = duration / maxDuration;

            return _buildAppItem(
              _appName(app),
              _formatDuration(duration),
              progress.clamp(0.0, 1.0),
            );
          }),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: primaryGreen,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Data pada halaman ini berasal dari API Laravel. '
                  'Pemantauan otomatis Android memerlukan izin '
                  'Usage Access dan proses sinkronisasi ke server.',
                  style: TextStyle(
                    color: darkGreen,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 40,
          ),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'Terjadi kesalahan.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: darkGreen),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: _loadScreenTime,
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildAppItem(
    String name,
    String duration,
    double progress,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.apps,
                color: primaryGreen,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: darkGreen,
                  ),
                ),
              ),
              Text(
                duration,
                style: const TextStyle(
                  color: darkGreen,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: const Color(0xFFE8EEE9),
            valueColor: const AlwaysStoppedAnimation<Color>(
              primaryGreen,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }
}
