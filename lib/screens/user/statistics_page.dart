
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../services/api_service.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  static const Color primaryGreen = Color(0xFF4F8B65);
  static const Color darkGreen = Color(0xFF263B30);

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String selectedPeriod = '7 Hari';
  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> records = [];

  int get periodDays {
    switch (selectedPeriod) {
      case '30 Hari':
        return 30;
      case '90 Hari':
        return 90;
      default:
        return 7;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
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
        throw Exception('Format data statistik tidak sesuai.');
      }

      final loadedRecords = data
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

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
      return '${hours}j ${minutes}m';
    }

    return '${minutes}m';
  }

  String _formatPercentage(double value) {
    final percentage = value.abs().toStringAsFixed(1);
    return '${value >= 0 ? '+' : '-'}$percentage%';
  }

  List<Map<String, dynamic>> _recordsInRange(
    DateTime start,
    DateTime end,
  ) {
    return records.where((record) {
      final date = _recordDate(record);
      if (date == null) return false;

      final day = DateTime(date.year, date.month, date.day);
      return !day.isBefore(start) && !day.isAfter(end);
    }).toList();
  }

  int _totalForRange(DateTime start, DateTime end) {
    return _recordsInRange(start, end)
        .fold(0, (sum, record) => sum + _recordSeconds(record));
  }

  List<Map<String, dynamic>> _appStatistics(
    DateTime start,
    DateTime end,
  ) {
    final totals = <String, int>{};

    for (final record in _recordsInRange(start, end)) {
      final appRecords = record['app_usage_records'];

      if (appRecords is! List) continue;

      for (final item in appRecords) {
        if (item is! Map) continue;

        final app = Map<String, dynamic>.from(item);
        final name = _appName(app);
        totals[name] = (totals[name] ?? 0) + _appSeconds(app);
      }
    }

    final result = totals.entries
        .map((entry) => {
              'name': entry.key,
              'seconds': entry.value,
            })
        .toList();

    result.sort(
      (a, b) => (b['seconds'] as int).compareTo(a['seconds'] as int),
    );

    return result;
  }

  List<Map<String, dynamic>> _chartData(
    DateTime start,
    DateTime end,
  ) {
    final days = periodDays;
    final bucketSize = (days / 7).ceil();

    final result = <Map<String, dynamic>>[];

    for (int i = 0; i < 7; i++) {
      final bucketStart = start.add(
        Duration(days: i * bucketSize),
      );

      if (bucketStart.isAfter(end)) break;

      var bucketEnd = bucketStart.add(
        Duration(days: bucketSize - 1),
      );

      if (bucketEnd.isAfter(end)) {
        bucketEnd = end;
      }

      final seconds = _totalForRange(bucketStart, bucketEnd);

      result.add({
        'label': '${bucketStart.day}/${bucketStart.month}',
        'hours': seconds / 3600,
      });
    }

    return result;
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Statistik Penggunaan',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Pantau pola penggunaan perangkat dan kesehatan mata Anda.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodFilter() {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: ['7 Hari', '30 Hari', '90 Hari'].map((period) {
        final isSelected = selectedPeriod == period;

        return InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            setState(() {
              selectedPeriod = period;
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
              period,
              style: TextStyle(
                color: isSelected ? Colors.white : darkGreen,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        );
      }).toList(),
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
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 6),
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

  Widget _buildSummaryCards(
    int total,
    int previousTotal,
    int average,
  ) {
    final change = previousTotal == 0
        ? null
        : ((total - previousTotal) / previousTotal) * 100;

    final cards = [
      _summaryCard(
        title: 'Total Screen Time',
        value: _formatDuration(total),
        subtitle: 'Selama $selectedPeriod',
        icon: Icons.phone_android,
        color: primaryGreen,
      ),
      _summaryCard(
        title: 'Dibanding Sebelumnya',
        value: change == null ? '-' : _formatPercentage(change),
        subtitle: change == null
            ? 'Belum ada data periode sebelumnya'
            : change > 0
                ? 'Waktu penggunaan naik'
                : change < 0
                    ? 'Waktu penggunaan turun'
                    : 'Tidak ada perubahan',
        icon: change != null && change > 0
            ? Icons.trending_up
            : Icons.trending_down,
        color: const Color(0xFFD49A57),
      ),
      _summaryCard(
        title: 'Rata-rata Harian',
        value: _formatDuration(average),
        subtitle: 'Berdasarkan data tersedia',
        icon: Icons.calendar_today,
        color: const Color(0xFF7198BC),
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

  Widget _sectionCard({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE7ECE6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(List<Map<String, dynamic>> chartData) {
    final maxHours = chartData.isEmpty
        ? 1.0
        : chartData
            .map((item) => item['hours'] as double)
            .reduce((a, b) => a > b ? a : b);

    final chartMaximum = maxHours < 8 ? 8.0 : maxHours;

    return _sectionCard(
      title: 'Grafik Penggunaan Perangkat',
      subtitle: 'Durasi penggunaan selama $selectedPeriod terakhir',
      child: Column(
        children: [
          const SizedBox(height: 20),
          SizedBox(
            height: 190,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: chartData.map((item) {
                final hours = item['hours'] as double;
                final height = hours / chartMaximum * 145;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${hours.toStringAsFixed(1)}j',
                          style: const TextStyle(
                            fontSize: 10,
                            color: darkGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Container(
                          height: height,
                          decoration: BoxDecoration(
                            color: hours >= 8
                                ? const Color(0xFFE4A36C)
                                : primaryGreen,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(7),
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          item['label'] as String,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Icon(Icons.circle, size: 9, color: primaryGreen),
              SizedBox(width: 6),
              Text(
                'Penggunaan normal',
                style: TextStyle(fontSize: 11, color: darkGreen),
              ),
              SizedBox(width: 18),
              Icon(
                Icons.circle,
                size: 9,
                color: Color(0xFFE4A36C),
              ),
              SizedBox(width: 6),
              Text(
                'Melebihi 8 jam',
                style: TextStyle(fontSize: 11, color: darkGreen),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppStatistics(List<Map<String, dynamic>> apps) {
    const colors = [
      Color(0xFFB58ACB),
      Color(0xFFE58C84),
      Color(0xFF70AE80),
      Color(0xFF7797BD),
    ];

    final maxSeconds = apps.isEmpty
        ? 1
        : apps
            .map((app) => app['seconds'] as int)
            .reduce((a, b) => a > b ? a : b);

    return _sectionCard(
      title: 'Penggunaan Berdasarkan Aplikasi',
      subtitle: 'Aplikasi dengan waktu penggunaan tertinggi',
      child: Column(
        children: [
          const SizedBox(height: 18),
          if (apps.isEmpty)
            const Text(
              'Belum ada data penggunaan aplikasi pada periode ini.',
              style: TextStyle(color: Colors.grey),
            )
          else
            ...apps.take(5).toList().asMap().entries.map((entry) {
              final index = entry.key;
              final app = entry.value;
              final seconds = app['seconds'] as int;

              return Padding(
                padding: const EdgeInsets.only(bottom: 19),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            app['name'] as String,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: darkGreen,
                            ),
                          ),
                        ),
                        Text(
                          _formatDuration(seconds),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: seconds / maxSeconds,
                        minHeight: 9,
                        backgroundColor: const Color(0xFFF0F2EE),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors[index % colors.length],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildScreenTimeEvaluation(int average) {
    String evaluation;

    if (average == 0) {
      evaluation = 'Belum tersedia data penggunaan perangkat untuk '
          'membuat evaluasi.';
    } else if (average >= 8 * 3600) {
      evaluation = 'Rata-rata penggunaan perangkat Anda sudah mencapai '
          '8 jam atau lebih per hari. Luangkan waktu untuk beristirahat '
          'secara teratur agar mata tidak terlalu lelah.';
    } else {
      evaluation = 'Rata-rata penggunaan perangkat Anda adalah '
          '${_formatDuration(average)} per hari. Tetap luangkan waktu '
          'untuk beristirahat secara teratur agar mata tidak terlalu lelah.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F2E8),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.visibility_outlined,
                color: primaryGreen,
                size: 25,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Evaluasi Waktu Layar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            evaluation,
            style: const TextStyle(
              fontSize: 13,
              height: 1.6,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 15),
          const Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 18,
                color: primaryGreen,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Gunakan aturan 20-20-20 untuk membantu '
                  'mengistirahatkan mata.',
                  style: TextStyle(
                    fontSize: 12,
                    color: darkGreen,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final today = DateTime.now();
    final end = DateTime(today.year, today.month, today.day);
    final start = end.subtract(Duration(days: periodDays - 1));

    final previousEnd = start.subtract(const Duration(days: 1));
    final previousStart = previousEnd.subtract(
      Duration(days: periodDays - 1),
    );

    final total = _totalForRange(start, end);
    final previousTotal = _totalForRange(previousStart, previousEnd);

    final daysWithData = _recordsInRange(start, end)
        .map(_recordDate)
        .whereType<DateTime>()
        .map((date) => DateTime(date.year, date.month, date.day))
        .toSet()
        .length;

    final average = daysWithData == 0 ? 0 : total ~/ daysWithData;

    final chart = _chartData(start, end);
    final apps = _appStatistics(start, end);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPeriodFilter(),
        const SizedBox(height: 22),
        _buildSummaryCards(total, previousTotal, average),
        const SizedBox(height: 25),
        _buildWeeklyChart(chart),
        const SizedBox(height: 22),
        _buildAppStatistics(apps),
        const SizedBox(height: 22),
        _buildScreenTimeEvaluation(average),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: primaryGreen,
      onRefresh: _loadStatistics,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 22),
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
                        onPressed: _loadStatistics,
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
