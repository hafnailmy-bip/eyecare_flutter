
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../services/api_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const Color primaryGreen = Color(0xFF4F8B65);
  static const Color darkGreen = Color(0xFF263B30);

  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  bool _isLoading = true;
  String? _errorMessage;

  String _userName = 'Pengguna EyeCare';
  int _totalSeconds = 0;
  int _completedReminders = 0;
  int _intervalMinutes = 20;
  bool _reminderEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  // Mengubah data API menjadi Map.
  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }

  // Memuat seluruh data Dashboard dari Laravel.
  Future<void> _loadDashboard() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final token = await _storage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        throw Exception(
          'Token login tidak ditemukan. Silakan login kembali.',
        );
      }

      final results = await Future.wait([
        ApiService.get(
          'screen-time',
          token: token,
        ),
        ApiService.get(
          'reminder/settings',
          token: token,
        ),
        ApiService.get(
          'reminder/history',
          token: token,
        ),
      ]);

      final screenResponse = _asMap(results[0]);
      final settingsResponse = _asMap(results[1]);
      final historyResponse = _asMap(results[2]);

      // Mengambil data Screen Time.
      final screenData = screenResponse['data'];
      int todaySeconds = 0;

      if (screenData is List) {
        final today = DateTime.now();
        final todayString =
            '${today.year.toString().padLeft(4, '0')}-'
            '${today.month.toString().padLeft(2, '0')}-'
            '${today.day.toString().padLeft(2, '0')}';

        for (final item in screenData) {
          final record = _asMap(item);
          final recordDate =
              record['record_date']?.toString() ?? '';

          if (recordDate.startsWith(todayString)) {
            final seconds = record['total_seconds'];
            todaySeconds = seconds is num
                ? seconds.toInt()
                : int.tryParse(seconds.toString()) ?? 0;

            break;
          }
        }
      }

      // Mengambil pengaturan Reminder.
      final settings = _asMap(settingsResponse['data']);

      final interval = settings['interval_minutes'];
      final intervalMinutes = interval is num
          ? interval.toInt()
          : int.tryParse(interval.toString()) ?? 20;

      final reminderEnabled =
          settings['is_enabled'] == true ||
          settings['is_enabled'] == 1 ||
          settings['is_enabled'] == '1';

      // Menghitung reminder yang selesai hari ini.
      final historyData = historyResponse['data'];
      int completedToday = 0;

      if (historyData is List) {
        final today = DateTime.now();

        for (final item in historyData) {
          final log = _asMap(item);
          final remindedAt =
              DateTime.tryParse(
                log['reminded_at']?.toString() ?? '',
              )?.toLocal();

          final completed =
              log['is_completed'] == true ||
              log['is_completed'] == 1 ||
              log['is_completed'] == '1';

          if (remindedAt != null &&
              remindedAt.year == today.year &&
              remindedAt.month == today.month &&
              remindedAt.day == today.day &&
              completed) {
            completedToday++;
          }
        }
      }

      final savedName =
          await _storage.read(key: 'user_name');

      if (!mounted) return;

      setState(() {
        _userName = savedName ?? 'Pengguna EyeCare';
        _totalSeconds = todaySeconds;
        _completedReminders = completedToday;
        _intervalMinutes = intervalMinutes;
        _reminderEnabled = reminderEnabled;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = error
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  // Mengubah detik menjadi jam dan menit.
  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '$hours Jam $minutes Menit';
    }

    return '$minutes Menit';
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: _loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $_userName! 👋',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pantau penggunaan perangkat dan jaga kesehatan matamu.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),

              // Tombol memuat ulang.
              if (!_isLoading)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _loadDashboard,
                    icon: const Icon(
                      Icons.refresh,
                      size: 18,
                    ),
                    label: const Text('Perbarui data'),
                    style: TextButton.styleFrom(
                      foregroundColor: primaryGreen,
                    ),
                  ),
                ),

              // Loading.
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: primaryGreen,
                    ),
                  ),
                ),

              // Pesan error.
              if (!_isLoading && _errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gagal memuat data Dashboard',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(_errorMessage!),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: _loadDashboard,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),

              // Data Dashboard.
              if (!_isLoading && _errorMessage == null) ...[
                const SizedBox(height: 10),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final count =
                        constraints.maxWidth > 650 ? 3 : 1;

                    final cardWidth =
                        (constraints.maxWidth -
                            ((count - 1) * 12)) /
                        count;

                    final stats = [
                      {
                        'title': 'Screen Time Hari Ini',
                        'value': _formatDuration(_totalSeconds),
                        'icon': Icons.timer,
                      },
                      {
                        'title': 'Interval Reminder',
                        'value': '$_intervalMinutes Menit',
                        'icon': Icons.flag_outlined,
                      },
                      {
                        'title': 'Istirahat Mata Selesai',
                        'value': '$_completedReminders Kali',
                        'icon': Icons.remove_red_eye_outlined,
                      },
                    ];

                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: stats.map((item) {
                        return SizedBox(
                          width: cardWidth,
                          child: _buildStatCard(
                            item['title'] as String,
                            item['value'] as String,
                            item['icon'] as IconData,
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 25),
                _buildReminder(),
                const SizedBox(height: 25),
                _buildTips(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // KARTU STATISTIK.
  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryGreen),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
        ],
      ),
    );
  }

  // SMART EYE REMINDER.
  Widget _buildReminder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFE2F1E6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.visibility,
                color: primaryGreen,
                size: 28,
              ),
              SizedBox(width: 10),
              Text(
                'Smart Eye Reminder',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _reminderEnabled
                ? 'Pengingat mata aktif. Istirahat setiap '
                    '$_intervalMinutes menit untuk menjaga kesehatan mata.'
                : 'Smart Eye Reminder sedang dinonaktifkan. '
                    'Aktifkan kembali melalui menu Reminder.',
            style: const TextStyle(
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _reminderEnabled ? 'Status: Aktif' : 'Status: Nonaktif',
              style: const TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TIPS KESEHATAN MATA.
  Widget _buildTips() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tips Kesehatan Mata',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          SizedBox(height: 12),
          Text(
            '• Istirahatkan mata secara teratur.\n'
            '• Atur kecerahan layar sesuai kondisi ruangan.\n'
            '• Jaga jarak pandang dari layar.\n'
            '• Perbanyak berkedip saat menggunakan perangkat.',
            style: TextStyle(
              height: 1.8,
              color: darkGreen,
            ),
          ),
        ],
      ),
    );
  }
}
