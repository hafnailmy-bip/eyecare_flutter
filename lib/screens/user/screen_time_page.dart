
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../services/api_service.dart';

class ScreenTimePage extends StatefulWidget {
  const ScreenTimePage({super.key});

  @override
  State<ScreenTimePage> createState() => _ScreenTimePageState();
}

class _ScreenTimePageState extends State<ScreenTimePage> {
  static const Color primaryGreen = Color(0xFF4F8B65);
  static const Color darkGreen = Color(0xFF263B30);

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool _isLoading = true;
  String? _errorMessage;

  int _totalSeconds = 0;
  List<Map<String, dynamic>> _appUsages = [];

  @override
  void initState() {
    super.initState();
    _loadScreenTime();
  }

  Future<void> _loadScreenTime() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = await _storage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        throw Exception('Token login tidak ditemukan. Silakan login kembali.');
      }

      final response = await ApiService.get(
        'screen-time',
        token: token,
      );

      final records = response['data'];

      if (records is! List) {
        throw Exception('Format data Screen Time dari server tidak sesuai.');
      }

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

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: CircularProgressIndicator(color: primaryGreen),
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
              Icon(Icons.info_outline, color: primaryGreen),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Data pada halaman ini berasal dari API Laravel. '
                  'Pemantauan otomatis penggunaan aplikasi Android '
                  'akan diintegrasikan melalui fitur Usage Access.',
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
          const Icon(Icons.error_outline, color: Colors.red, size: 40),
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
            valueColor: const AlwaysStoppedAnimation<Color>(primaryGreen),
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }
}
