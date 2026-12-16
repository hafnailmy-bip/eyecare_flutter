
import 'package:material_ui/material_ui.dart';

class EyeTipsPage extends StatefulWidget {
  const EyeTipsPage({super.key});

  @override
  State<EyeTipsPage> createState() => _EyeTipsPageState();
}

class _EyeTipsPageState extends State<EyeTipsPage> {
  static const Color primaryGreen = Color(0xFF4F8B65);
  static const Color darkGreen = Color(0xFF263B30);

  String selectedCategory = 'Semua';

  final List<String> categories = [
    'Semua',
    'Penggunaan Layar',
    'Istirahat',
    'Nutrisi',
    'Kebiasaan',
  ];

  final List<Map<String, dynamic>> tips = [
    {
      'title': 'Terapkan Aturan 20-20-20',
      'description':
          'Setiap 20 menit melihat layar, alihkan pandangan ke objek sekitar 6 meter selama 20 detik.',
      'category': 'Penggunaan Layar',
      'icon': Icons.visibility_outlined,
      'color': Color(0xFFE5F2E8),
      'tag': 'Penting',
    },
    {
      'title': 'Atur Jarak Pandang',
      'description':
          'Jaga jarak mata dengan layar sekitar 50–70 cm dan posisikan layar sedikit di bawah tinggi mata.',
      'category': 'Penggunaan Layar',
      'icon': Icons.desktop_windows_outlined,
      'color': Color(0xFFE8EFFB),
      'tag': 'Harian',
    },
    {
      'title': 'Istirahatkan Mata',
      'description':
          'Berikan waktu istirahat untuk mata setelah menggunakan perangkat dalam waktu lama.',
      'category': 'Istirahat',
      'icon': Icons.spa_outlined,
      'color': Color(0xFFFFF0DF),
      'tag': 'Penting',
    },
    {
      'title': 'Jangan Lupa Berkedip',
      'description':
          'Saat fokus melihat layar, kita cenderung lebih jarang berkedip. Usahakan berkedip secara teratur.',
      'category': 'Kebiasaan',
      'icon': Icons.remove_red_eye_outlined,
      'color': Color(0xFFF4E9FA),
      'tag': 'Harian',
    },
    {
      'title': 'Konsumsi Makanan Bergizi',
      'description':
          'Konsumsi makanan bervariasi seperti sayuran hijau, wortel, ikan, dan buah-buahan.',
      'category': 'Nutrisi',
      'icon': Icons.restaurant_outlined,
      'color': Color(0xFFFFE9E7),
      'tag': 'Nutrisi',
    },
    {
      'title': 'Atur Pencahayaan Ruangan',
      'description':
          'Gunakan pencahayaan ruangan yang cukup dan hindari pantulan cahaya yang mengganggu pada layar.',
      'category': 'Penggunaan Layar',
      'icon': Icons.light_mode_outlined,
      'color': Color(0xFFFFF5D9),
      'tag': 'Harian',
    },
    {
      'title': 'Tidur yang Cukup',
      'description':
          'Jaga pola tidur yang teratur agar tubuh dan mata mendapatkan waktu pemulihan.',
      'category': 'Istirahat',
      'icon': Icons.bedtime_outlined,
      'color': Color(0xFFE8E9FA),
      'tag': 'Harian',
    },
    {
      'title': 'Periksa Mata Secara Berkala',
      'description':
          'Lakukan pemeriksaan mata secara berkala dan konsultasikan keluhan kepada tenaga kesehatan.',
      'category': 'Kebiasaan',
      'icon': Icons.health_and_safety_outlined,
      'color': Color(0xFFE2F3F0),
      'tag': 'Kesehatan',
    },
  ];

  List<Map<String, dynamic>> get filteredTips {
    if (selectedCategory == 'Semua') {
      return tips;
    }

    return tips
        .where((tip) => tip['category'] == selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tips Kesehatan Mata',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Temukan kebiasaan sederhana untuk menjaga kesehatan mata Anda.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 24),
        _buildFeaturedTip(),
        const SizedBox(height: 25),
        const Text(
          'Kategori Tips',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),
        const SizedBox(height: 14),
        _buildCategories(),
        const SizedBox(height: 25),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Tips untuk Anda',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),
            ),
            Text(
              '${filteredTips.length} tips',
              style: const TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        ...filteredTips.map((tip) => _buildTipCard(tip)),
      ],
    );
  }

  Widget _buildFeaturedTip() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: primaryGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'TIPS HARI INI',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Sayangi Mata Anda!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Jangan menunggu mata terasa lelah untuk beristirahat. '
            'Mulailah membangun kebiasaan sehat setiap hari.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              Icon(
                Icons.favorite_outline,
                color: Colors.white,
                size: 19,
              ),
              SizedBox(width: 8),
              Text(
                'Mulai dari kebiasaan kecil',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          final isSelected = selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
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
                    : Colors.grey.shade300,
              ),
              onSelected: (_) {
                setState(() {
                  selectedCategory = category;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTipCard(Map<String, dynamic> tip) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: tip['color'] as Color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              tip['icon'] as IconData,
              color: primaryGreen,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tip['title'] as String,
                        style: const TextStyle(
                          color: darkGreen,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 13,
                      color: Colors.grey,
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  tip['description'] as String,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F2E8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tip['tag'] as String,
                    style: const TextStyle(
                      color: primaryGreen,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
