
import 'package:material_ui/material_ui.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController nameController =
      TextEditingController(text: 'Hafna Ilmy');

  final TextEditingController emailController =
      TextEditingController(text: 'hafna@example.com');

  final TextEditingController phoneController =
      TextEditingController(text: '081234567890');

  final TextEditingController ageController =
      TextEditingController(text: '21');

  bool reminderEnabled = true;
  bool notificationEnabled = true;
  bool isEditing = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    ageController.dispose();
    super.dispose();
  }

  void saveProfile() {
    setState(() {
      isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil berhasil diperbarui (data sementara).'),
        backgroundColor: Color(0xFF4F8B68),
      ),
    );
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
              child: const Text(
                'Batal',
                style: TextStyle(color: Color(0xFF78877D)),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4F8B68),
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Fitur logout akan dihubungkan ke sistem autentikasi.',
                    ),
                  ),
                );
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 24),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Color(0xFF294638),
        ),
      ),
    );
  }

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
            readOnly: !isEditing,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              prefixIcon: Icon(
                icon,
                color: const Color(0xFF4F8B68),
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
                borderSide: const BorderSide(
                  color: Color(0xFFE0E9E1),
                ),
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
                  color: Color(0xFF4F8B68),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE5ECE6)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEAF3EC),
          child: Icon(
            icon,
            color: const Color(0xFF4F8B68),
            size: 21,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF294638),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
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
                      color: Color(0xFF294638),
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
                            color: Color(0xFF4F8B68),
                          ),
                        ),
                        const SizedBox(height: 13),
                        Text(
                          nameController.text,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF294638),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          emailController.text,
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
                              color: Color(0xFF4F8B68),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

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

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        if (isEditing) {
                          saveProfile();
                        } else {
                          setState(() {
                            isEditing = true;
                          });
                        }
                      },
                      icon: Icon(
                        isEditing ? Icons.save_outlined : Icons.edit_outlined,
                      ),
                      label: Text(
                        isEditing ? 'Simpan Perubahan' : 'Edit Profil',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF4F8B68),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  buildSectionTitle('Pengaturan'),

                  buildSettingTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Notifikasi',
                    subtitle: 'Terima pengingat kesehatan mata',
                    trailing: Switch(
                      value: notificationEnabled,
                      activeThumbColor: const Color(0xFF4F8B68),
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
                      activeThumbColor: const Color(0xFF4F8B68),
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
                  ),

                  buildSettingTitle('Tentang Aplikasi'),

                  buildSettingTile(
                    icon: Icons.info_outline,
                    title: 'Tentang EyeCare',
                    subtitle: 'Versi aplikasi 1.0.0',
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Color(0xFF78877D),
                    ),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: showLogoutDialog,
                      icon: const Icon(Icons.logout),
                      label: const Text('Keluar dari Akun'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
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

  Widget buildSettingTitle(String title) {
    return buildSectionTitle(title);
  }
}
