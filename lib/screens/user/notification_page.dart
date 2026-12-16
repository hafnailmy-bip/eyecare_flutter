
import 'package:material_ui/material_ui.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  static const Color primaryGreen = Color(0xFF4F8B68);
  static const Color darkGreen = Color(0xFF294638);
  static const Color backgroundGreen = Color(0xFFF4F8F3);
  static const Color secondaryText = Color(0xFF78877D);

  String selectedFilter = 'Semua';

  final List<Map<String, dynamic>> notifications = [
    {
      'title': 'Waktunya Istirahat Mata!',
      'message':
          'Anda sudah menggunakan perangkat selama 20 menit. Alihkan pandangan ke objek sejauh 6 meter selama 20 detik.',
      'time': 'Baru saja',
      'icon': Icons.visibility_outlined,
      'color': Color(0xFF4F8B68),
      'read': false,
      'category': 'Pengingat',
    },
    {
      'title': 'Pengingat Istirahat',
      'message':
          'Jangan lupa beristirahat sejenak untuk menjaga kesehatan mata Anda.',
      'time': '10 menit lalu',
      'icon': Icons.alarm_outlined,
      'color': Color(0xFFE5A64B),
      'read': false,
      'category': 'Pengingat',
    },
    {
      'title': 'Target Screen Time Tercapai',
      'message':
          'Anda telah mencapai target penggunaan layar harian. Pertahankan kebiasaan baik ini!',
      'time': '1 jam lalu',
      'icon': Icons.check_circle_outline,
      'color': Color(0xFF4F8B68),
      'read': true,
      'category': 'Aktivitas',
    },
    {
      'title': 'Tips Kesehatan Mata',
      'message':
          'Ingat aturan 20-20-20 untuk membantu mengurangi kelelahan mata.',
      'time': 'Kemarin',
      'icon': Icons.lightbulb_outline,
      'color': Color(0xFFE5A64B),
      'read': true,
      'category': 'Informasi',
    },
    {
      'title': 'Laporan Penggunaan Harian',
      'message':
          'Lihat ringkasan waktu penggunaan perangkat Anda hari ini.',
      'time': 'Kemarin',
      'icon': Icons.bar_chart_outlined,
      'color': Color(0xFF6D91B5),
      'read': true,
      'category': 'Aktivitas',
    },
    {
      'title': 'Jangan Lupa Berkedip!',
      'message':
          'Saat melihat layar, usahakan berkedip secara teratur agar mata tidak mudah kering.',
      'time': '2 hari lalu',
      'icon': Icons.remove_red_eye_outlined,
      'color': Color(0xFF6D91B5),
      'read': true,
      'category': 'Informasi',
    },
  ];

  int get unreadCount {
    return notifications.where((item) => item['read'] == false).length;
  }

  List<Map<String, dynamic>> get filteredNotifications {
    if (selectedFilter == 'Belum Dibaca') {
      return notifications.where((item) => item['read'] == false).toList();
    }

    if (selectedFilter == 'Sudah Dibaca') {
      return notifications.where((item) => item['read'] == true).toList();
    }

    return notifications;
  }

  void markAllAsRead() {
    setState(() {
      for (final item in notifications) {
        item['read'] = true;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi sudah ditandai dibaca.'),
      ),
    );
  }

  void markAsRead(Map<String, dynamic> item) {
    setState(() {
      item['read'] = true;
    });
  }

  void deleteNotification(Map<String, dynamic> item) {
    setState(() {
      notifications.remove(item);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notifikasi berhasil dihapus.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedNotifications = filteredNotifications;

    return Scaffold(
      backgroundColor: backgroundGreen,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 8),
                  Text(
                    unreadCount == 0
                        ? 'Semua notifikasi sudah dibaca.'
                        : 'Anda memiliki $unreadCount notifikasi belum dibaca.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: secondaryText,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _buildWelcomeCard(),
                  const SizedBox(height: 25),
                  _buildFilter(),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Semua Notifikasi',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: darkGreen,
                          ),
                        ),
                      ),
                      Text(
                        '${displayedNotifications.length} notifikasi',
                        style: const TextStyle(
                          fontSize: 12,
                          color: secondaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (displayedNotifications.isEmpty)
                    _buildEmptyState()
                  else
                    ...displayedNotifications.map(
                      (item) => _buildNotificationCard(item),
                    ),
                  const SizedBox(height: 25),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Notifikasi',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
        ),
        if (unreadCount > 0)
          TextButton(
            onPressed: markAllAsRead,
            child: const Text(
              'Tandai semua dibaca',
              style: TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE4F0E7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: primaryGreen,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tetap Jaga Kesehatan Mata!',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: darkGreen,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Perhatikan pengingat dan informasi kesehatan mata dari EyeCare.',
                  style: TextStyle(
                    fontSize: 12,
                    color: darkGreen,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilter() {
    final filters = [
      'Semua',
      'Belum Dibaca',
      'Sudah Dibaca',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Filter Notifikasi',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: filters.map((filter) {
            final bool isSelected = selectedFilter == filter;

            return ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  selectedFilter = filter;
                });
              },
              selectedColor: primaryGreen,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : darkGreen,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide(
                color: isSelected
                    ? primaryGreen
                    : const Color(0xFFE1EAE2),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> item) {
    final bool isRead = item['read'] as bool;
    final Color itemColor = item['color'] as Color;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isRead ? Colors.white : const Color(0xFFEAF3EC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isRead
              ? const Color(0xFFE8EEE8)
              : const Color(0xFFD4E7D9),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        leading: CircleAvatar(
          radius: 23,
          backgroundColor: itemColor.withValues(alpha: 0.13),
          child: Icon(
            item['icon'] as IconData,
            color: itemColor,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                item['title'] as String,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      isRead ? FontWeight.w500 : FontWeight.bold,
                  color: darkGreen,
                ),
              ),
            ),
            if (!isRead)
              const CircleAvatar(
                radius: 4,
                backgroundColor: primaryGreen,
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 7),
            Text(
              item['message'] as String,
              style: const TextStyle(
                fontSize: 12,
                color: secondaryText,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Text(
                  item['time'] as String,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9BAAA0),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  item['category'] as String,
                  style: const TextStyle(
                    fontSize: 10,
                    color: primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: () => markAsRead(item),
        trailing: PopupMenuButton<String>(
          icon: const Icon(
            Icons.more_vert,
            color: secondaryText,
          ),
          onSelected: (value) {
            if (value == 'read') {
              markAsRead(item);
            } else if (value == 'delete') {
              deleteNotification(item);
            }
          },
          itemBuilder: (context) => [
            if (!isRead)
              const PopupMenuItem(
                value: 'read',
                child: Text('Tandai sudah dibaca'),
              ),
            const PopupMenuItem(
              value: 'delete',
              child: Text('Hapus notifikasi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 45,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 55,
            color: Color(0xFF9BAAA0),
          ),
          SizedBox(height: 14),
          Text(
            'Belum ada notifikasi',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Notifikasi akan muncul di halaman ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.only(bottom: 10),
        child: Text(
          'EyeCare • Jaga kesehatan mata setiap hari',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: secondaryText,
          ),
        ),
      ),
    );
  }
}
