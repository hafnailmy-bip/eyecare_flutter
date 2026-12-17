
import 'package:material_ui/material_ui.dart';

class EyeTipsPage extends StatefulWidget {
  const EyeTipsPage({super.key});

  @override
  State<EyeTipsPage> createState() => _EyeTipsPageState();
}

class _EyeTipsPageState extends State<EyeTipsPage> {
  static const Color primaryGreen = Color(0xFF4F8B65);
  static const Color darkGreen = Color(0xFF263B30);
  static const Color backgroundGreen = Color(0xFFF4F8F3);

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
      'color': const Color(0xFFE5F2E8),
      'tag': 'Penting',
      'detail':
          'Aturan 20-20-20 membantu memberikan jeda bagi mata ketika menggunakan perangkat digital dalam waktu lama.',
      'benefit':
          'Membantu mengurangi ketegangan dan rasa lelah pada mata akibat terlalu lama fokus melihat layar.',
      'steps': [
        'Gunakan perangkat selama 20 menit.',
        'Hentikan aktivitas melihat layar sejenak.',
        'Arahkan pandangan ke objek yang berjarak sekitar 6 meter.',
        'Pertahankan pandangan selama 20 detik.',
        'Lanjutkan aktivitas setelah selesai.',
      ],
    },
    {
      'title': 'Atur Jarak Pandang',
      'description':
          'Jaga jarak mata dengan layar sekitar 50–70 cm dan posisikan layar sedikit di bawah tinggi mata.',
      'category': 'Penggunaan Layar',
      'icon': Icons.desktop_windows_outlined,
      'color': const Color(0xFFE8EFFB),
      'tag': 'Harian',
      'detail':
          'Posisi dan jarak layar yang nyaman membantu mengurangi ketegangan ketika bekerja atau belajar menggunakan perangkat.',
      'benefit':
          'Membantu menjaga kenyamanan mata, leher, dan postur tubuh.',
      'steps': [
        'Atur jarak layar sekitar 50–70 cm.',
        'Posisikan layar sedikit di bawah tinggi mata.',
        'Atur ukuran tulisan agar mudah dibaca.',
        'Hindari mendekatkan wajah terlalu dekat ke layar.',
      ],
    },
    {
      'title': 'Istirahatkan Mata',
      'description':
          'Berikan waktu istirahat untuk mata setelah menggunakan perangkat dalam waktu lama.',
      'category': 'Istirahat',
      'icon': Icons.spa_outlined,
      'color': const Color(0xFFFFF0DF),
      'tag': 'Penting',
      'detail':
          'Mengistirahatkan mata secara berkala merupakan kebiasaan penting, terutama ketika melakukan aktivitas yang membutuhkan fokus visual.',
      'benefit':
          'Membantu mengurangi rasa lelah dan menjaga kenyamanan mata.',
      'steps': [
        'Berhenti melihat layar secara berkala.',
        'Alihkan pandangan ke lingkungan sekitar.',
        'Pejamkan mata sejenak jika terasa lelah.',
        'Lakukan peregangan tubuh ringan.',
      ],
    },
    {
      'title': 'Jangan Lupa Berkedip',
      'description':
          'Saat fokus melihat layar, kita cenderung lebih jarang berkedip. Usahakan berkedip secara teratur.',
      'category': 'Kebiasaan',
      'icon': Icons.remove_red_eye_outlined,
      'color': const Color(0xFFF4E9FA),
      'tag': 'Harian',
      'detail':
          'Berkedip membantu menyebarkan lapisan air mata pada permukaan mata agar tetap lembap.',
      'benefit':
          'Membantu mengurangi mata kering dan rasa tidak nyaman ketika menatap layar.',
      'steps': [
        'Ingat untuk berkedip secara alami.',
        'Jangan terus-menerus menatap layar tanpa jeda.',
        'Istirahatkan mata jika mulai terasa kering.',
        'Jika mata terasa kering terus-menerus, konsultasikan dengan tenaga kesehatan.',
      ],
    },
    {
      'title': 'Konsumsi Makanan Bergizi',
      'description':
          'Konsumsi makanan bervariasi seperti sayuran hijau, wortel, ikan, dan buah-buahan.',
      'category': 'Nutrisi',
      'icon': Icons.restaurant_outlined,
      'color': const Color(0xFFFFE9E7),
      'tag': 'Nutrisi',
      'detail':
          'Pola makan seimbang menyediakan berbagai nutrisi yang dibutuhkan tubuh, termasuk nutrisi untuk mendukung kesehatan mata.',
      'benefit':
          'Membantu memenuhi kebutuhan nutrisi yang mendukung fungsi mata.',
      'steps': [
        'Konsumsi sayuran hijau seperti bayam.',
        'Tambahkan buah-buahan dalam menu harian.',
        'Konsumsi ikan sebagai sumber nutrisi.',
        'Pilih makanan yang bervariasi dan seimbang.',
        'Minum air putih yang cukup.',
      ],
    },
    {
      'title': 'Atur Pencahayaan Ruangan',
      'description':
          'Gunakan pencahayaan ruangan yang cukup dan hindari pantulan cahaya yang mengganggu pada layar.',
      'category': 'Penggunaan Layar',
      'icon': Icons.light_mode_outlined,
      'color': const Color(0xFFFFF5D9),
      'tag': 'Harian',
      'detail':
          'Pencahayaan yang nyaman membantu mengurangi gangguan visual ketika membaca atau menggunakan perangkat digital.',
      'benefit':
          'Membantu menjaga kenyamanan saat melihat layar dan membaca.',
      'steps': [
        'Gunakan pencahayaan ruangan yang cukup.',
        'Hindari menggunakan layar di ruangan yang terlalu gelap.',
        'Atur kecerahan layar sesuai kondisi ruangan.',
        'Hindari pantulan cahaya langsung pada layar.',
      ],
    },
    {
      'title': 'Tidur yang Cukup',
      'description':
          'Jaga pola tidur yang teratur agar tubuh dan mata mendapatkan waktu pemulihan.',
      'category': 'Istirahat',
      'icon': Icons.bedtime_outlined,
      'color': const Color(0xFFE8E9FA),
      'tag': 'Harian',
      'detail':
          'Tidur yang cukup merupakan bagian dari kebiasaan hidup sehat dan memberikan waktu pemulihan bagi tubuh.',
      'benefit':
          'Mendukung kesehatan tubuh secara keseluruhan dan membantu mengurangi rasa lelah.',
      'steps': [
        'Usahakan tidur dan bangun pada waktu yang teratur.',
        'Kurangi penggunaan perangkat sebelum tidur.',
        'Ciptakan suasana kamar yang nyaman.',
        'Usahakan mendapatkan waktu tidur yang cukup setiap malam.',
      ],
    },
    {
      'title': 'Periksa Mata Secara Berkala',
      'description':
          'Lakukan pemeriksaan mata secara berkala dan konsultasikan keluhan kepada tenaga kesehatan.',
      'category': 'Kebiasaan',
      'icon': Icons.health_and_safety_outlined,
      'color': const Color(0xFFE2F3F0),
      'tag': 'Kesehatan',
      'detail':
          'Pemeriksaan mata membantu mengetahui kondisi penglihatan dan mendeteksi masalah mata lebih awal.',
      'benefit':
          'Membantu mengetahui kondisi kesehatan mata dan memperoleh penanganan yang sesuai jika diperlukan.',
      'steps': [
        'Jadwalkan pemeriksaan mata secara berkala.',
        'Sampaikan keluhan penglihatan kepada tenaga kesehatan.',
        'Ikuti saran pemeriksaan dan perawatan yang diberikan.',
        'Jangan mengabaikan gangguan penglihatan yang berulang.',
      ],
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

  void _showTipDetail(Map<String, dynamic> tip) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final steps = tip['steps'] as List<String>;

        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: backgroundGreen,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(22),
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: tip['color'] as Color,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                tip['icon'] as IconData,
                                color: primaryGreen,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                tip['title'] as String,
                                style: const TextStyle(
                                  color: darkGreen,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _detailSection(
                          'Tentang Tips',
                          tip['detail'] as String,
                          Icons.info_outline,
                        ),
                        const SizedBox(height: 15),
                        _detailSection(
                          'Manfaat',
                          tip['benefit'] as String,
                          Icons.favorite_outline,
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Cara Menerapkan',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: darkGreen,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(steps.length, (index) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: const Color(0xFFE5F2E8),
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: primaryGreen,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    steps[index],
                                    style: const TextStyle(
                                      color: darkGreen,
                                      fontSize: 13,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 15),
                        const Text(
                          'Informasi ini bersifat edukasi dan bukan pengganti pemeriksaan atau saran medis profesional.',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: primaryGreen,
                              padding: const EdgeInsets.symmetric(
                                vertical: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Mengerti'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailSection(
    String title,
    String description,
    IconData icon,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: primaryGreen, size: 20),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  color: darkGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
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
            ...filteredTips.map(_buildTipCard),
          ],
        ),
      ),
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showTipDetail(tip),
          child: Padding(
            padding: const EdgeInsets.all(18),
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
          ),
        ),
      ),
    );
  }
}
