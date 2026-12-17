
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../services/api_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const FlutterSecureStorage storage = FlutterSecureStorage();

  static const Color primaryColor = Color(0xFF4F8B68);
  static const Color darkColor = Color(0xFF294638);
  static const Color backgroundColor = Color(0xFFF7FAF7);

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController ageController = TextEditingController();

  bool reminderEnabled = true;
  bool notificationEnabled = true;
  bool isEditing = false;
  bool isLoading = true;
  bool isSaving = false;
  bool isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // ==========================================
  // MEMUAT PROFIL DARI API LARAVEL
  // ==========================================

  Future<void> loadProfile() async {
    final token = await storage.read(key: 'auth_token');

    if (token == null || token.isEmpty) {
      await loadLocalProfile();

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage('Sesi login tidak ditemukan. Silakan login kembali.');
      return;
    }

    try {
      final response = await ApiService.get(
        'profile',
        token: token,
      );

      final data = Map<String, dynamic>.from(response['data'] as Map);

      await applyProfileData(data);

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      await loadLocalProfile();

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage('Gagal mengambil profil dari server: $e');
    }
  }

  // ==========================================
  // MEMUAT DATA PROFIL LOKAL
  // ==========================================

  Future<void> loadLocalProfile() async {
    final name = await storage.read(key: 'user_name');
    final email = await storage.read(key: 'user_email');
    final phone = await storage.read(key: 'user_phone');
    final age = await storage.read(key: 'user_age');

    nameController.text = name ?? 'Pengguna';
    emailController.text = email ?? '';
    phoneController.text = phone ?? '';
    ageController.text = age ?? '';
  }

  // ==========================================
  // MENERAPKAN DATA PROFIL DARI SERVER
  // ==========================================

  Future<void> applyProfileData(Map<String, dynamic> data) async {
    final name = data['name']?.toString() ?? '';
    final email = data['email']?.toString() ?? '';
    final phone = data['phone']?.toString() ?? '';
    final age = data['age']?.toString() ?? '';

    nameController.text = name;
    emailController.text = email;
    phoneController.text = phone;
    ageController.text = age;

    await storage.write(key: 'user_name', value: name);
    await storage.write(key: 'user_email', value: email);
    await storage.write(key: 'user_phone', value: phone);
    await storage.write(key: 'user_age', value: age);
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    ageController.dispose();
    super.dispose();
  }

  // ==========================================
  // MENAMPILKAN PESAN
  // ==========================================

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : primaryColor,
      ),
    );
  }

  // ==========================================
  // MENYIMPAN PERUBAHAN PROFIL KE MYSQL
  // ==========================================

  Future<void> saveProfile() async {
    if (isSaving) return;

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final ageText = ageController.text.trim();

    if (name.isEmpty || email.isEmpty) {
      showMessage(
        'Nama dan email wajib diisi.',
        isError: true,
      );
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      showMessage(
        'Masukkan alamat email yang valid.',
        isError: true,
      );
      return;
    }

    int? age;

    if (ageText.isNotEmpty) {
      age = int.tryParse(ageText);

      if (age == null || age < 1 || age > 120) {
        showMessage(
          'Usia harus berupa angka antara 1 sampai 120.',
          isError: true,
        );
        return;
      }
    }

    final token = await storage.read(key: 'auth_token');

    if (token == null || token.isEmpty) {
      showMessage(
        'Sesi login tidak ditemukan. Silakan login kembali.',
        isError: true,
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final response = await ApiService.put(
        'profile',
        token: token,
        body: {
          'name': name,
          'email': email,
          'phone': phone.isEmpty ? null : phone,
          'age': age,
        },
      );

      final data = Map<String, dynamic>.from(response['data'] as Map);

      await applyProfileData(data);

      if (!mounted) return;

      setState(() {
        isEditing = false;
        isSaving = false;
      });

      showMessage('Profil berhasil diperbarui dan disimpan.');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      showMessage(
        'Gagal menyimpan profil: $e',
        isError: true,
      );
    }
  }

  // ==========================================
  // MEMBATALKAN EDIT PROFIL
  // ==========================================

  Future<void> cancelEditing() async {
    setState(() {
      isEditing = false;
    });

    await loadProfile();
  }

  // ==========================================
  // LOGOUT
  // ==========================================

  Future<void> logout() async {
    if (isLoggingOut) return;

    setState(() {
      isLoggingOut = true;
    });

    try {
      await storage.delete(key: 'auth_token');
      await storage.delete(key: 'user_id');
      await storage.delete(key: 'user_name');
      await storage.delete(key: 'user_email');
      await storage.delete(key: 'user_phone');
      await storage.delete(key: 'user_age');

      if (!mounted) return;

      Navigator.of(context).pushNamedAndRemoveUntil(
        '/',
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoggingOut = false;
      });

      showMessage(
        'Gagal keluar dari akun: $e',
        isError: true,
      );
    }
  }

  void showLogoutDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari Akun?'),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari aplikasi EyeCare?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: primaryColor,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
                logout();
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // INFORMASI KEAMANAN AKUN
  // ==========================================

  void showSecurityInformation() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.security, color: primaryColor),
              SizedBox(width: 10),
              Expanded(child: Text('Keamanan Akun')),
            ],
          ),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Informasi Keamanan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'EyeCare menggunakan token autentikasi untuk '
                  'mengamankan akses akun pengguna.',
                ),
                SizedBox(height: 12),
                Text(
                  'Hal yang perlu diperhatikan:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text('• Jangan membagikan akun kepada orang lain.'),
                Text('• Jangan memberikan token login kepada siapa pun.'),
                Text('• Selalu keluar dari akun jika menggunakan '
                    'perangkat bersama.'),
                Text('• Gunakan kata sandi yang kuat.'),
                SizedBox(height: 12),
                Text(
                  'Pengaturan penggantian kata sandi belum tersedia '
                  'pada halaman ini.',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Tutup',
                style: TextStyle(color: primaryColor),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // INFORMASI TENTANG EYECARE
  // ==========================================

  void showAboutInformation() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.remove_red_eye_outlined, color: primaryColor),
              SizedBox(width: 10),
              Text('Tentang EyeCare'),
            ],
          ),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Icon(
                    Icons.remove_red_eye,
                    size: 65,
                    color: primaryColor,
                  ),
                ),
                SizedBox(height: 15),
                Center(
                  child: Text(
                    'EyeCare',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: darkColor,
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    'Versi 1.0.0',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
                SizedBox(height: 18),
                Text(
                  'EyeCare merupakan aplikasi yang membantu pengguna '
                  'menjaga kesehatan mata selama menggunakan perangkat '
                  'digital.',
                ),
                SizedBox(height: 12),
                Text(
                  'Fitur utama:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text('• Pemantauan Screen Time.'),
                Text('• Riwayat penggunaan perangkat.'),
                Text('• Statistik penggunaan.'),
                Text('• Smart Eye Reminder dengan aturan 20-20-20.'),
                Text('• Tips menjaga kesehatan mata.'),
                SizedBox(height: 15),
                Center(
                  child: Text(
                    'EyeCare © 2026',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Tutup',
                style: TextStyle(color: primaryColor),
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // JUDUL BAGIAN
  // ==========================================

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 24),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: darkColor,
        ),
      ),
    );
  }

  // ==========================================
  // FIELD INFORMASI PROFIL
  // ==========================================

  Widget buildProfileField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF53685B),
            ),
          ),
          const SizedBox(height: 7),
          TextField(
            controller: controller,
            readOnly: !isEditing || isSaving,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              prefixIcon: Icon(
                icon,
                color: primaryColor,
                size: 20,
              ),
              filled: true,
              fillColor: isEditing
                  ? Colors.white
                  : const Color(0xFFF2F6F2),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFFE0E9E1),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: primaryColor,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // KOMPONEN MENU PENGATURAN
  // ==========================================

  Widget buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE5ECE6)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEAF3EC),
          child: Icon(
            icon,
            color: primaryColor,
            size: 21,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: darkColor,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF849188),
          ),
        ),
        trailing: trailing,
      ),
    );
  }

  // ==========================================
  // TAMPILAN UTAMA
  // ==========================================

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: backgroundColor,
        body: Center(
          child: CircularProgressIndicator(
            color: primaryColor,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Profil Pengguna',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: darkColor,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Kelola informasi dan pengaturan akun EyeCare Anda.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF78877D),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // KARTU PROFIL
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4F0E7),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 43,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.person,
                            size: 48,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 13),
                        Text(
                          nameController.text,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: darkColor,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          emailController.text.isEmpty
                              ? 'Email belum tersedia'
                              : emailController.text,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF718276),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Pengguna EyeCare',
                            style: TextStyle(
                              fontSize: 12,
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // INFORMASI PRIBADI
                  buildSectionTitle('Informasi Pribadi'),

                  buildProfileField(
                    label: 'Nama Lengkap',
                    controller: nameController,
                    icon: Icons.person_outline,
                  ),

                  buildProfileField(
                    label: 'Alamat Email',
                    controller: emailController,
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  buildProfileField(
                    label: 'Nomor Telepon',
                    controller: phoneController,
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),

                  buildProfileField(
                    label: 'Usia',
                    controller: ageController,
                    icon: Icons.cake_outlined,
                    keyboardType: TextInputType.number,
                  ),

                  // TOMBOL EDIT DAN SIMPAN
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isSaving
                          ? null
                          : () {
                              if (isEditing) {
                                saveProfile();
                              } else {
                                setState(() {
                                  isEditing = true;
                                });
                              }
                            },
                      icon: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              isEditing
                                  ? Icons.save_outlined
                                  : Icons.edit_outlined,
                            ),
                      label: Text(
                        isSaving
                            ? 'Menyimpan...'
                            : isEditing
                                ? 'Simpan Perubahan'
                                : 'Edit Profil',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  if (isEditing) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: isSaving ? null : cancelEditing,
                        child: const Text(
                          'Batal Mengedit',
                          style: TextStyle(color: primaryColor),
                        ),
                      ),
                    ),
                  ],

                  // PENGATURAN
                  buildSectionTitle('Pengaturan'),

                  buildSettingTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Notifikasi',
                    subtitle: 'Terima pengingat kesehatan mata',
                    trailing: Switch(
                      value: notificationEnabled,
                      activeThumbColor: primaryColor,
                      onChanged: (value) {
                        setState(() {
                          notificationEnabled = value;
                        });
                      },
                    ),
                  ),

                  buildSettingTile(
                    icon: Icons.alarm_outlined,
                    title: 'Smart Eye Reminder',
                    subtitle: 'Aktifkan pengingat aturan 20-20-20',
                    trailing: Switch(
                      value: reminderEnabled,
                      activeThumbColor: primaryColor,
                      onChanged: (value) {
                        setState(() {
                          reminderEnabled = value;
                        });
                      },
                    ),
                  ),

                  buildSettingTile(
                    icon: Icons.lock_outline,
                    title: 'Keamanan Akun',
                    subtitle: 'Pengaturan keamanan dan kata sandi',
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Color(0xFF78877D),
                    ),
                    onTap: showSecurityInformation,
                  ),

                  // TENTANG APLIKASI
                  buildSectionTitle('Tentang Aplikasi'),

                  buildSettingTile(
                    icon: Icons.info_outline,
                    title: 'Tentang EyeCare',
                    subtitle: 'Versi aplikasi 1.0.0',
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Color(0xFF78877D),
                    ),
                    onTap: showAboutInformation,
                  ),

                  const SizedBox(height: 15),

                  // LOGOUT
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: isLoggingOut ? null : showLogoutDialog,
                      icon: const Icon(Icons.logout),
                      label: Text(
                        isLoggingOut
                            ? 'Sedang Keluar...'
                            : 'Keluar dari Akun',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: BorderSide(
                          color: Colors.red.shade200,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Center(
                    child: Text(
                      'EyeCare © 2026',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9BAAA0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
