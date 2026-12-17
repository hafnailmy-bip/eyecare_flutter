
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../services/api_service.dart';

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

  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  String selectedFilter = 'Semua';
  String? _token;

  bool _isLoading = true;
  bool _isProcessing = false;
  String? _errorMessage;

  List<Map<String, dynamic>> notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  // MENGAMBIL TOKEN DAN NOTIFIKASI DARI LARAVEL
  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      _token = await _storage.read(key: 'auth_token');

      if (_token == null || _token!.isEmpty) {
        throw Exception('Token login tidak ditemukan. Silakan login kembali.');
      }

      final response = await ApiService.get(
        'notifications',
        token: _token,
      );

      if (response is! Map || response['data'] is! List) {
        throw Exception('Format data notifikasi dari server tidak sesuai.');
      }

      final List<dynamic> result = response['data'];

      if (!mounted) return;

      setState(() {
        notifications = result
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // JUMLAH NOTIFIKASI BELUM DIBACA
  int get unreadCount {
    return notifications.where((item) => !_isRead(item)).length;
  }

  bool _isRead(Map<String, dynamic> item) {
    final value = item['is_read'];

    return value == true || value == 1 || value == '1';
  }

  // FILTER NOTIFIKASI
  List<Map<String, dynamic>> get filteredNotifications {
    if (selectedFilter == 'Belum Dibaca') {
      return notifications.where((item) => !_isRead(item)).toList();
    }

    if (selectedFilter == 'Sudah Dibaca') {
      return notifications.where((item) => _isRead(item)).toList();
    }

    return notifications;
  }

  // FORMAT WAKTU NOTIFIKASI
  String _formatTime(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString())?.toLocal();

    if (date == null) return '-';

    final difference = DateTime.now().difference(date);

    if (difference.isNegative || difference.inSeconds < 60) {
      return 'Baru saja';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit lalu';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} jam lalu';
    }

    if (difference.inDays == 1) {
      return 'Kemarin';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} hari lalu';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  // MENENTUKAN IKON BERDASARKAN JUDUL
  IconData _notificationIcon(String title) {
    final text = title.toLowerCase();

    if (text.contains('istirahat') || text.contains('pengingat')) {
      return Icons.alarm_outlined;
    }

    if (text.contains('screen time') || text.contains('penggunaan')) {
      return Icons.bar_chart_outlined;
    }

    if (text.contains('tips') || text.contains('informasi')) {
      return Icons.lightbulb_outline;
    }

    if (text.contains('mata') || text.contains('berkedip')) {
      return Icons.visibility_outlined;
    }

    return Icons.notifications_outlined;
  }

  Color _notificationColor(String title) {
    final text = title.toLowerCase();

    if (text.contains('istirahat') || text.contains('pengingat')) {
      return const Color(0xFFE5A64B);
    }

    if (text.contains('screen time') || text.contains('penggunaan')) {
      return const Color(0xFF6D91B5);
    }

    return primaryGreen;
  }

  String _notificationCategory(String title) {
    final text = title.toLowerCase();

    if (text.contains('istirahat') || text.contains('pengingat')) {
      return 'Pengingat';
    }

    if (text.contains('screen time') || text.contains('penggunaan')) {
      return 'Aktivitas';
    }

    if (text.contains('tips') || text.contains('informasi')) {
      return 'Informasi';
    }

    return 'Notifikasi';
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // MENANDAI SATU NOTIFIKASI SUDAH DIBACA
  Future<void> markAsRead(Map<String, dynamic> item) async {
    if (_isRead(item)) return;

    final id = item['id'];

    if (id == null) {
      _showMessage('ID notifikasi tidak ditemukan.');
      return;
    }

    try {
      await ApiService.put(
        'notifications/$id/read',
        token: _token,
      );

      if (!mounted) return;

      setState(() {
        item['is_read'] = true;
      });
    } catch (error) {
      _showMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  // MENANDAI SEMUA NOTIFIKASI SUDAH DIBACA
  Future<void> markAllAsRead() async {
    if (unreadCount == 0 || _isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      await ApiService.put(
        'notifications/read-all',
        token: _token,
      );

      if (!mounted) return;

      setState(() {
        for (final item in notifications) {
          item['is_read'] = true;
        }
      });

      _showMessage('Semua notifikasi berhasil ditandai dibaca.');
    } catch (error) {
      _showMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // MENGHAPUS NOTIFIKASI
  Future<void> deleteNotification(Map<String, dynamic> item) async {
    final id = item['id'];

    if (id == null) {
      _showMessage('ID notifikasi tidak ditemukan.');
      return;
    }

    try {
      await ApiService.delete(
        'notifications/$id',
        token: _token,
      );

      if (!mounted) return;

      setState(() {
        notifications.remove(item);
      });

      _showMessage('Notifikasi berhasil dihapus.');
    } catch (error) {
      _showMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayedNotifications = filteredNotifications;

    return Scaffold(
      backgroundColor: backgroundGreen,
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryGreen,
          onRefresh: _loadNotifications,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                      'Anda memiliki $unreadCount notifikasi belum dibaca.',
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
                      _buildErrorState()
                    else if (displayedNotifications.isEmpty)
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
            onPressed: _isProcessing ? null : markAllAsRead,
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
    final bool isRead = _isRead(item);
    final String title = item['title']?.toString() ?? 'Notifikasi';
    final String message = item['message']?.toString() ?? '-';
    final Color itemColor = _notificationColor(title);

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
            _notificationIcon(title),
            color: itemColor,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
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
              message,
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
                  _formatTime(item['created_at']),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9BAAA0),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _notificationCategory(title),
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

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            size: 45,
            color: Colors.redAccent,
          ),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'Terjadi kesalahan.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: secondaryText,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loadNotifications,
            child: const Text('Coba Lagi'),
          ),
        ],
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
