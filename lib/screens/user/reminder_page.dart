
import 'package:material_ui/material_ui.dart';
import '../../services/notification_service.dart';

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  static const Color primaryGreen = Color(0xFF4F8B65);
  static const Color darkGreen = Color(0xFF263B30);

  bool reminderEnabled = true;
  bool isInitializing = true;
  int reminderInterval = 20;

  final NotificationService _notificationService =
      NotificationService.instance;

  @override
  void initState() {
    super.initState();
    _initializeReminder();
  }

  Future<void> _initializeReminder() async {
    try {
      await _notificationService.initialize();

      if (reminderEnabled) {
        await _notificationService.scheduleReminder(reminderInterval);
      }
    } catch (e) {
      _showMessage('Gagal mengaktifkan notifikasi: $e');
    } finally {
      if (mounted) {
        setState(() {
          isInitializing = false;
        });
      }
    }
  }

  Future<void> _toggleReminder(bool value) async {
    if (isInitializing) return;

    setState(() {
      reminderEnabled = value;
    });

    try {
      if (value) {
        await _notificationService.scheduleReminder(reminderInterval);
        _showMessage(
          'Pengingat aktif setiap $reminderInterval menit.',
        );
      } else {
        await _notificationService.cancelReminder();
        _showMessage('Pengingat berhasil dinonaktifkan.');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        reminderEnabled = !value;
      });

      _showMessage('Gagal mengatur pengingat: $e');
    }
  }

  Future<void> _changeInterval(int value) async {
    final previousInterval = reminderInterval;

    setState(() {
      reminderInterval = value;
    });

    if (!reminderEnabled) return;

    try {
      await _notificationService.scheduleReminder(value);
      _showMessage('Interval pengingat diubah menjadi $value menit.');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        reminderInterval = previousInterval;
      });

      _showMessage('Gagal mengubah interval: $e');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Smart Eye Reminder',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Jaga kesehatan mata dengan pengingat istirahat secara teratur.',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 25),

          _buildReminderStatus(),
          const SizedBox(height: 20),

          _buildIntervalSettings(),
          const SizedBox(height: 20),

          _buildTwentyTwentyTwenty(),
          const SizedBox(height: 20),

          _buildNextReminder(),
        ],
      ),
    );
  }

  Widget _buildReminderStatus() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE5F2E8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: primaryGreen,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pengingat Mata',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isInitializing
                      ? 'Menyiapkan pengingat...'
                      : reminderEnabled
                          ? 'Pengingat sedang aktif'
                          : 'Pengingat sedang nonaktif',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: reminderEnabled,
            activeThumbColor: primaryGreen,
            onChanged: isInitializing ? null : _toggleReminder,
          ),
        ],
      ),
    );
  }

  Widget _buildIntervalSettings() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengaturan Interval',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tentukan seberapa sering Anda ingin mendapatkan pengingat.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<int>(
            initialValue: reminderInterval,
            decoration: InputDecoration(
              labelText: 'Interval Pengingat',
              prefixIcon: const Icon(
                Icons.timer_outlined,
                color: primaryGreen,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: const [
              DropdownMenuItem(value: 15, child: Text('15 menit')),
              DropdownMenuItem(value: 20, child: Text('20 menit')),
              DropdownMenuItem(value: 30, child: Text('30 menit')),
              DropdownMenuItem(value: 45, child: Text('45 menit')),
              DropdownMenuItem(value: 60, child: Text('60 menit')),
            ],
            onChanged: reminderEnabled && !isInitializing
                ? (value) {
                    if (value != null) {
                      _changeInterval(value);
                    }
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildTwentyTwentyTwenty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F2E8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.visibility_outlined,
                color: primaryGreen,
                size: 28,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Metode 20-20-20',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Setiap 20 menit menggunakan layar, alihkan pandangan ke objek '
            'sejauh sekitar 20 kaki (6 meter) selama 20 detik.',
            style: TextStyle(
              color: darkGreen,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          _buildStep(
            '20',
            'Menit',
            'Gunakan perangkat selama 20 menit.',
            Icons.computer_outlined,
          ),
          _buildStep(
            '20',
            'Kaki',
            'Lihat objek sejauh sekitar 6 meter.',
            Icons.remove_red_eye_outlined,
          ),
          _buildStep(
            '20',
            'Detik',
            'Istirahatkan mata selama 20 detik.',
            Icons.hourglass_bottom,
          ),
        ],
      ),
    );
  }

  Widget _buildStep(
    String number,
    String unit,
    String description,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primaryGreen),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$number $unit',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextReminder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Pengingat Berikutnya',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.schedule,
                color: primaryGreen,
                size: 25,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isInitializing
                      ? 'Menyiapkan jadwal pengingat...'
                      : reminderEnabled
                          ? 'Pengingat setiap $reminderInterval menit'
                          : 'Aktifkan pengingat untuk mendapatkan notifikasi.',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ),
              if (reminderEnabled && !isInitializing)
                const Icon(
                  Icons.check_circle,
                  color: primaryGreen,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
