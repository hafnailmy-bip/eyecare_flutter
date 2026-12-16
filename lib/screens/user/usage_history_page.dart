
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../services/api_service.dart';

class UsageHistoryPage extends StatefulWidget {
  const UsageHistoryPage({super.key});

  @override
  State<UsageHistoryPage> createState() => _UsageHistoryPageState();
}

class _UsageHistoryPageState extends State<UsageHistoryPage> {
  static const Color primaryGreen = Color(0xFF4F8B65);
  static const Color darkGreen = Color(0xFF263B30);
  static const Color lightGreen = Color(0xFFE5F2E8);

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String selectedFilter = 'Harian';
  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> records = [];

  final List<String> months = [
    'Januari', 'Februari', 'Maret', 'April',
    'Mei', 'Juni', 'Juli', 'Agustus',
    'September', 'Oktober', 'November', 'Desember',
  ];

  final List<String> weekdays = [
    'Senin', 'Selasa', 'Rabu', 'Kamis',
    'Jumat', 'Sabtu', 'Minggu',
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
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

      final data = response['data'];

      if (data is! List) {
        throw Exception('Format data riwayat dari server tidak sesuai.');
      }

      final loadedRecords = data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .where((item) => _recordDate(item) != null)
          .toList();

      loadedRecords.sort((a, b) {
        return _recordDate(b)!.compareTo(_recordDate(a)!);
      });

      if (!mounted) return;

      setState(() {
        records = loadedRecords;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  DateTime? _recordDate(Map<String, dynamic> record) {
    final value = record['record_date']?.toString();

    if (value == null || value.isEmpty) return null;

    return DateTime.tryParse(value);
  }

  int _recordSeconds(Map<String, dynamic> record) {
    return int.tryParse(
          record['total_seconds']?.toString() ?? '0',
        ) ??
        0;
  }

  int _appSeconds(Map<String, dynamic> app) {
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

  String _appName(Map<String, dynamic> app) {
    return (app['app_name'] ??
            app['application_name'] ??
            app['name'] ??
            app['package_name'] ??
            'Aplikasi')
        .toString();
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '$hours jam ${minutes.toString().padLeft(2, '0')} menit';
    }

    return '$minutes menit';
  }

  String _formatShortDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    return '${hours}j ${minutes}m';
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatWeek(DateTime date) {
    final monday = date.subtract(
      Duration(days: date.weekday - 1),
    );
    final sunday = monday.add(const Duration(days: 6));

    return '${monday.day} ${months[monday.month - 1]} - '
        '${sunday.day} ${months[sunday.month - 1]} ${sunday.year}';
  }

  Map<String, int> _collectApps(List<Map<String, dynamic>> source) {
    final totals = <String, int>{};

    for (final record in source) {
      final appRecords = record['app_usage_records'];

      if (appRecords is! List) continue;

      for (final item in appRecords) {
        if (item is! Map) continue;

        final app = Map<String, dynamic>.from(item);
        final name = _appName(app);

        totals[name] = (totals[name] ?? 0) + _appSeconds(app);
      }
    }

    return totals;
  }

  List<Map<String, dynamic>> _buildHistoryGroups() {
    final groups = <String, List<Map<String, dynamic>>>{};

    for (final record in records) {
      final date = _recordDate(record);
      if (date == null) continue;

      String key;

      if (selectedFilter == 'Harian') {
        key = '${date.year}-${date.month}-${date.day}';
      } else if (selectedFilter == 'Mingguan') {
        final monday = date.subtract(
          Duration(days: date.weekday - 1),
        );
        key = '${monday.year}-${monday.month}-${monday.day}';
      } else {
        key = '${date.year}-${date.month}';
      }

      groups.putIfAbsent(key, () => []).add(record);
    }

    final result = <Map<String, dynamic>>[];

    for (final entry in groups.entries) {
      final groupRecords = entry.value;
      final firstDate = _recordDate(groupRecords.first)!;

      final totalSeconds = groupRecords.fold<int>(
        0,
        (sum, record) => sum + _recordSeconds(record),
      );

      final apps = _collectApps(groupRecords);

      String title;
      String dateLabel;

      if (selectedFilter == 'Harian') {
        title = weekdays[firstDate.weekday - 1];
        dateLabel = _formatDate(firstDate);
      } else if (selectedFilter == 'Mingguan') {
        title = 'Minggu ${_formatWeek(firstDate)}';
        dateLabel = '${groupRecords.length} catatan penggunaan';
      } else {
        title = months[firstDate.month - 1];
        dateLabel = '${firstDate.year}';
      }

      result.add({
        'title': title,
        'date': dateLabel,
        'duration': totalSeconds,
        'apps': apps,
        'sortDate': firstDate,
      });
    }

    result.sort((a, b) {
      return (b['sortDate'] as DateTime)
          .compareTo(a['sortDate'] as DateTime);
    });

    return result;
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Riwayat Penggunaan',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Pantau dan lihat riwayat penggunaan perangkat Anda.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE7ECE6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const Spacer(),
              Icon(Icons.more_horiz, color: Colors.grey.shade400),
            ],
          ),
          const SizedBox(height: 17),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final total = records.fold<int>(
      0,
      (sum, record) => sum + _recordSeconds(record),
    );

    final dates = records
        .map(_recordDate)
        .whereType<DateTime>()
        .map((date) => DateTime(date.year, date.month, date.day))
        .toSet();

    final average = dates.isEmpty ? 0 : total ~/ dates.length;
    final apps = _collectApps(records);

    final cards = [
      _summaryCard(
        title: 'Total Penggunaan',
        value: _formatShortDuration(total),
        subtitle: 'Seluruh riwayat tersimpan',
        icon: Icons.phone_android,
        color: primaryGreen,
      ),
      _summaryCard(
        title: 'Rata-rata Harian',
        value: _formatShortDuration(average),
        subtitle: 'Berdasarkan hari yang tercatat',
        icon: Icons.access_time,
        color: const Color(0xFF6C91B5),
      ),
      _summaryCard(
        title: 'Aplikasi Digunakan',
        value: '${apps.length} Aplikasi',
        subtitle: 'Aplikasi berbeda',
        icon: Icons.apps,
        color: const Color(0xFFB18A58),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 550) {
          return Column(
            children: [
              for (final card in cards) ...[
                card,
                const SizedBox(height: 12),
              ],
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < cards.length; i++) ...[
              Expanded(child: cards[i]),
              if (i != cards.length - 1)
                const SizedBox(width: 14),
            ],
          ],
        );
      },
    );
  }

  Widget _buildHistoryHeader() {
    final latestDate = records.isEmpty
        ? DateTime.now()
        : _recordDate(records.first)!;

    return Row(
      children: [
        const Expanded(
          child: Text(
            'Detail Riwayat',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
        ),
        const Icon(
          Icons.calendar_month_outlined,
          color: primaryGreen,
          size: 20,
        ),
        const SizedBox(width: 6),
        Text(
          '${months[latestDate.month - 1]} ${latestDate.year}',
          style: const TextStyle(
            color: primaryGreen,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildFilter() {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: ['Harian', 'Mingguan', 'Bulanan'].map((filter) {
        final isSelected = selectedFilter == filter;

        return InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            setState(() {
              selectedFilter = filter;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: isSelected ? primaryGreen : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? primaryGreen
                    : const Color(0xFFE1E8E0),
              ),
            ),
            child: Text(
              filter,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : darkGreen,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDayCard(Map<String, dynamic> history) {
    final apps = history['apps'] as Map<String, int>;

    final sortedApps = apps.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    const appColors = [
      Color(0xFFE9DDF5),
      Color(0xFFFBE3E0),
      Color(0xFFDDF1E2),
      Color(0xFFDDEAF7),
    ];

    const appIcons = [
      Icons.apps,
      Icons.play_circle_outline,
      Icons.chat_outlined,
      Icons.language,
    ];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE7ECE6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.calendar_today_outlined,
                  color: primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      history['title'] as String,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: darkGreen,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      history['date'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatDuration(history['duration'] as int),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: primaryGreen,
                    ),
                  ),
                  const Text(
                    'Total waktu',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 14),
          const Text(
            'Aplikasi yang digunakan',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 13),
          if (sortedApps.isEmpty)
            const Text(
              'Belum ada detail penggunaan aplikasi.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            )
          else
            ...sortedApps.asMap().entries.map((entry) {
              final index = entry.key;
              final app = entry.value;

              return _buildAppItem(
                app.key,
                app.value,
                appColors[index % appColors.length],
                appIcons[index % appIcons.length],
              );
            }),
        ],
      ),
    );
  }

  Widget _buildAppItem(
    String name,
    int seconds,
    Color color,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: darkGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: darkGreen,
              ),
            ),
          ),
          Text(
            _formatDuration(seconds),
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInformation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(13),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: primaryGreen,
            size: 22,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Data riwayat penggunaan diambil dari server EyeCare '
              'dan ditampilkan sesuai akun yang sedang login.',
              style: TextStyle(
                fontSize: 12,
                height: 1.6,
                color: darkGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final groups = _buildHistoryGroups();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSummary(),
        const SizedBox(height: 28),
        _buildHistoryHeader(),
        const SizedBox(height: 16),
        _buildFilter(),
        const SizedBox(height: 20),
        if (groups.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.history,
                  size: 40,
                  color: primaryGreen,
                ),
                SizedBox(height: 12),
                Text(
                  'Belum ada riwayat penggunaan.',
                  style: TextStyle(color: darkGreen),
                ),
              ],
            ),
          )
        else
          ...groups.map(_buildDayCard),
        const SizedBox(height: 20),
        _buildInformation(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: _loadHistory,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: CircularProgressIndicator(
                    color: primaryGreen,
                  ),
                ),
              )
            else if (errorMessage != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _loadHistory,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else
              _buildContent(),
          ],
        ),
      ),
    );
  }
}
