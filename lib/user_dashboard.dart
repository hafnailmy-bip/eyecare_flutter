
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'screens/user/dashboard_page.dart';
import 'screens/user/screen_time_page.dart';
import 'screens/user/usage_history_page.dart';
import 'screens/user/statistics_page.dart';
import 'screens/user/reminder_page.dart';
import 'screens/user/eye_tips_page.dart';
import 'screens/user/notification_page.dart';
import 'screens/user/profile_page.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  int selectedMenu = 0;
  bool isLoggingOut = false;

  static const Color primaryGreen = Color(0xFF4F8B65);
  static const Color backgroundGreen = Color(0xFFF4F8F3);
  static const Color darkGreen = Color(0xFF263B30);

  static const FlutterSecureStorage storage = FlutterSecureStorage();

  final List<Map<String, dynamic>> menus = [
    {'title': 'Dashboard', 'icon': Icons.dashboard_outlined},
    {'title': 'Screen Time', 'icon': Icons.timer_outlined},
    {'title': 'Riwayat Penggunaan', 'icon': Icons.history},
    {'title': 'Statistik', 'icon': Icons.bar_chart_outlined},
    {
      'title': 'Smart Eye Reminder',
      'icon': Icons.notifications_active_outlined,
    },
    {'title': 'Tips Kesehatan Mata', 'icon': Icons.lightbulb_outline},
    {'title': 'Notifikasi', 'icon': Icons.notifications_none},
    {'title': 'Profil & Pengaturan', 'icon': Icons.person_outline},
  ];

  void changeMenu(int index) {
    setState(() {
      selectedMenu = index;
    });
  }

  // LOGOUT
  Future<void> _logout() async {
    if (isLoggingOut) return;

    setState(() {
      isLoggingOut = true;
    });

    try {
      await storage.delete(key: 'auth_token');
      await storage.delete(key: 'user_id');
      await storage.delete(key: 'user_name');
      await storage.delete(key: 'user_email');

      if (!mounted) return;

      Navigator.of(context, rootNavigator: true)
          .pushNamedAndRemoveUntil('/', (route) => false);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoggingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal keluar dari akun: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // KONFIRMASI LOGOUT
  void _showLogoutDialog() {
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari EyeCare?'),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari akun Anda?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: primaryGreen,
              ),
              onPressed: isLoggingOut
                  ? null
                  : () {
                      Navigator.of(dialogContext).pop();
                      _logout();
                    },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= 850;

        return Scaffold(
          backgroundColor: backgroundGreen,
          appBar: isDesktop
              ? null
              : AppBar(
                  backgroundColor: Colors.white,
                  foregroundColor: darkGreen,
                  elevation: 0,
                  title: const Text(
                    'EyeCare',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
          drawer: isDesktop
              ? null
              : Drawer(
                  backgroundColor: Colors.white,
                  child: SafeArea(
                    child: _buildSidebar(isDesktop: false),
                  ),
                ),
          body: Row(
            children: [
              if (isDesktop)
                SizedBox(
                  width: 255,
                  child: _buildSidebar(isDesktop: true),
                ),
              Expanded(
                child: Column(
                  children: [
                    _buildTopBar(isDesktop),
                    Expanded(
                      child: _buildContent(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  backgroundColor: Colors.white,
                  indicatorColor: const Color(0xFFDDEFE3),
                  selectedIndex: _getBottomNavigationIndex(),
                  onDestinationSelected: (index) {
                    switch (index) {
                      case 0:
                        changeMenu(0);
                        break;
                      case 1:
                        changeMenu(1);
                        break;
                      case 2:
                        changeMenu(3);
                        break;
                      case 3:
                        changeMenu(7);
                        break;
                    }
                  },
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.timer_outlined),
                      selectedIcon: Icon(Icons.timer),
                      label: 'Screen',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.bar_chart_outlined),
                      selectedIcon: Icon(Icons.bar_chart),
                      label: 'Statistik',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: 'Profil',
                    ),
                  ],
                ),
        );
      },
    );
  }

  int _getBottomNavigationIndex() {
    switch (selectedMenu) {
      case 0:
        return 0;
      case 1:
        return 1;
      case 3:
        return 2;
      case 7:
        return 3;
      default:
        return 0;
    }
  }

  // SIDEBAR
  Widget _buildSidebar({required bool isDesktop}) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.remove_red_eye,
                color: primaryGreen,
                size: 32,
              ),
              SizedBox(width: 10),
              Text(
                'EyeCare',
                style: TextStyle(
                  color: primaryGreen,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 35),
          const Text(
            'MENU UTAMA',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: menus.length,
              itemBuilder: (context, index) {
                final bool active = selectedMenu == index;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: ListTile(
                    selected: active,
                    selectedTileColor: const Color(0xFFE5F2E8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    leading: Icon(
                      menus[index]['icon'] as IconData,
                      color: active ? primaryGreen : Colors.grey,
                    ),
                    title: Text(
                      menus[index]['title'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        color: active ? primaryGreen : darkGreen,
                        fontWeight:
                            active ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    onTap: () {
                      changeMenu(index);

                      if (!isDesktop) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                );
              },
            ),
          ),
          const Divider(),
          // TOMBOL KELUAR
          ListTile(
            enabled: !isLoggingOut,
            leading: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            title: const Text(
              'Keluar',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: isLoggingOut ? null : _showLogoutDialog,
          ),
        ],
      ),
    );
  }

  // TOP BAR
  Widget _buildTopBar(bool isDesktop) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 16,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              isDesktop
                  ? menus[selectedMenu]['title'] as String
                  : 'Selamat Datang!',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: () {
              changeMenu(6);
            },
            icon: const Icon(
              Icons.notifications_none,
              color: primaryGreen,
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () {
              changeMenu(7);
            },
            child: const CircleAvatar(
              backgroundColor: Color(0xFFDDEFE3),
              child: Icon(
                Icons.person,
                color: primaryGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // KONTEN HALAMAN
  Widget _buildContent() {
    switch (selectedMenu) {
      case 0:
        return const DashboardPage();
      case 1:
        return const ScreenTimePage();
      case 2:
        return const UsageHistoryPage();
      case 3:
        return const StatisticsPage();
      case 4:
        return const ReminderPage();
      case 5:
        return const EyeTipsPage();
      case 6:
        return const NotificationPage();
      case 7:
        return const ProfilePage();
      default:
        return const DashboardPage();
    }
  }
}
