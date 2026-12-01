import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/memora_theme.dart';
import 'smooth_click.dart';

class CreatorMember {
  final int no;
  final String name;
  final String nim;
  final String role;
  final String tugas;
  final String avatarAsset; // path asset lokal (lib/widgets/Foto/xxx.jpg)
  final String quote;
  final String instagram;
  final String github;
  final List<String> skills;
  final Color badgeColor;

  const CreatorMember({
    required this.no,
    required this.name,
    required this.nim,
    required this.role,
    required this.tugas,
    required this.avatarAsset,
    required this.quote,
    required this.instagram,
    required this.github,
    required this.skills,
    required this.badgeColor,
  });
}

class AboutCreatorsSheet {
  static const List<CreatorMember> creators = [
    CreatorMember(
      no: 1,
      name: 'Damsyr',
      nim: '241223001',
      role: 'QA Testing & Feature Debugging',
      tugas: 'Testing dan implementasi fitur, debugging serta pengujian aplikasi',
      avatarAsset: 'lib/widgets/Foto/damsyr.jpeg',
      quote: '"Memastikan semua alur dan fitur photo booth berjalan stabil dan lancar."',
      instagram: '@damsyr',
      github: 'damsyr',
      skills: ['Testing & QA', 'Feature Debugging', 'Usability', 'Pengujian Fitur'],
      badgeColor: Color(0xFFFF4D6D),
    ),
    CreatorMember(
      no: 2,
      name: 'Deva Raihan Gibran',
      nim: '241223012',
      role: 'Programmer UI & Navigation',
      tugas: 'Implementasi UI, navigasi antar halaman, dan integrasi fitur aplikasi',
      avatarAsset: 'lib/widgets/Foto/jokowi.jpg',
      quote: '"Membangun tampilan antarmuka yang bersih, responsif, dan mudah digunakan."',
      instagram: '@devaraihan',
      github: 'devaraihangibran',
      skills: ['Flutter UI', 'Navigasi Aplikasi', 'Widget Architecture', 'Motion'],
      badgeColor: Color(0xFFC9184A),
    ),
    CreatorMember(
      no: 3,
      name: 'Iqbal Tio Rivana',
      nim: '241223015',
      role: 'Lead Project & Core Engineer',
      tugas: 'Lead projek pengembangan fitur utama, kamera, logika aplikasi dan integrasi',
      avatarAsset: 'lib/widgets/Foto/iqbal.jpeg',
      quote: '"Mengembangkan aplikasi photo booth yang seru dan mengabadikan momen berharga."',
      instagram: '@Iqbaltiooo',
      github: 'Iqbaltiooo',
      skills: ['Lead Projek', 'Kamera & Integrasi', 'Core Programming', 'Firebase'],
      badgeColor: Color(0xFFFF5D8F),
    ),
    CreatorMember(
      no: 4,
      name: 'Indri Dwi Lestiani',
      nim: '241223017',
      role: 'UI/UX Designer Aplikasi',
      tugas: 'Perancangan desain UI/UX aplikasi dan alur pengguna',
      avatarAsset: 'lib/widgets/Foto/indri.jpeg',
      quote: '"Merancang estetika pastel photo booth Korea yang ramah bagi pengguna."',
      instagram: '@indridwi',
      github: 'indridwilestiani',
      skills: ['UI/UX Design', 'Design Systems', 'Figma Prototyping', 'Color Harmony'],
      badgeColor: Color(0xFFFF8FA3),
    ),
    CreatorMember(
      no: 5,
      name: 'Maya Rosmayati',
      nim: '241223019',
      role: 'Documentation & Presentation',
      tugas: 'Penyusunan laporan dokumentasi proyek dan materi presentasi',
      avatarAsset: 'lib/widgets/Foto/maya.jpeg',
      quote: '"Menyusun laporan dokumentasi teknis dan materi presentasi secara rapi."',
      instagram: '@mayarosma',
      github: 'mayarosmayati',
      skills: ['Dokumentasi', 'Laporan Proyek', 'Slide Presentasi', 'Content Structure'],
      badgeColor: Color(0xFFFF758F),
    ),
    CreatorMember(
      no: 6,
      name: 'Vanessa Reiva',
      nim: '241223036',
      role: 'UI/UX & Frame Content Designer',
      tugas: 'Desain template bingkai foto, stiker dekoratif, dan penyusunan konten aplikasi',
      avatarAsset: 'lib/widgets/Foto/vanesa.jpeg',
      quote: '"Membuat bingkai foto dan stiker estetik untuk mempercantik hasil jepretan."',
      instagram: '@vanessareiva',
      github: 'vanessareiva',
      skills: ['Template/Frame', 'Desain Konten', 'UI/UX Visual', 'Aesthetic Assets'],
      badgeColor: Color(0xFFFFB3C1),
    ),
  ];

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _AboutCreatorsModalContent(),
    );
  }
}

class _AboutCreatorsModalContent extends StatefulWidget {
  const _AboutCreatorsModalContent();

  @override
  State<_AboutCreatorsModalContent> createState() => _AboutCreatorsModalContentState();
}

class _AboutCreatorsModalContentState extends State<_AboutCreatorsModalContent> {
  int? _expandedIndex;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      height: size.height * 0.90,
      decoration: const BoxDecoration(
        color: Color(0xFFFFF7F9),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Color(0x33FF5D8F),
            blurRadius: 28,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Drag Handle & Top Decor
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: MemoraTheme.borderPink,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF758F), Color(0xFFFF5D8F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: MemoraTheme.primaryPink.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.stars_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'The Creators',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: MemoraTheme.textDark,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: MemoraTheme.primaryLightPink,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '6 Members',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: MemoraTheme.primaryDarkPink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Tim Pengembang Memora Photo Booth Pro',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: MemoraTheme.textMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                SmoothClick(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: MemoraTheme.borderPink.withValues(alpha: 0.8)),
                    ),
                    child: const Icon(Icons.close_rounded, size: 18, color: MemoraTheme.textDark),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: MemoraTheme.borderPink),

          // Creators List View
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
              itemCount: AboutCreatorsSheet.creators.length + 1,
              itemBuilder: (context, index) {
                if (index == AboutCreatorsSheet.creators.length) {
                  return _buildAppTechFooter();
                }

                final creator = AboutCreatorsSheet.creators[index];
                final isExpanded = _expandedIndex == index;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: SmoothClick(
                    onTap: () {
                      setState(() {
                        _expandedIndex = isExpanded ? null : index;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isExpanded
                              ? MemoraTheme.primaryPink
                              : MemoraTheme.borderPink.withValues(alpha: 0.7),
                          width: isExpanded ? 1.8 : 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isExpanded
                                ? MemoraTheme.primaryPink.withValues(alpha: 0.18)
                                : Colors.pink.shade50.withValues(alpha: 0.5),
                            blurRadius: isExpanded ? 14 : 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Aesthetic Avatar with photo booth polaroid frame look
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: creator.badgeColor.withValues(alpha: 0.6),
                                    width: 2.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: creator.badgeColor.withValues(alpha: 0.25),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.asset(
                                    creator.avatarAsset,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: MemoraTheme.primaryLightPink,
                                      child: Center(
                                        child: Text(
                                          creator.name.substring(0, 1),
                                          style: GoogleFonts.poppins(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                            color: MemoraTheme.primaryDarkPink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),

                              // Info Column
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: creator.badgeColor.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '#${creator.no}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: creator.badgeColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            creator.name,
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: MemoraTheme.textDark,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          isExpanded
                                              ? Icons.keyboard_arrow_up_rounded
                                              : Icons.keyboard_arrow_down_rounded,
                                          color: MemoraTheme.textMedium,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),

                                    // NIM Badge with stylish cute pill
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: MemoraTheme.softPinkBg,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: MemoraTheme.borderPink),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.badge_rounded, size: 11, color: MemoraTheme.primaryDarkPink),
                                              const SizedBox(width: 4),
                                              Text(
                                                'NIM: ${creator.nim}',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: MemoraTheme.primaryDarkPink,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),

                                    // Role Text
                                    Text(
                                      creator.role,
                                      style: GoogleFonts.nunito(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: creator.badgeColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),

                                    // Peran / Tugas from Report Table
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: creator.badgeColor.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: creator.badgeColor.withValues(alpha: 0.2)),
                                      ),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Icon(Icons.task_alt_rounded, size: 12, color: creator.badgeColor),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              creator.tugas,
                                              style: GoogleFonts.nunito(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: MemoraTheme.textDark,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          // Quote Text
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF9FA),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: MemoraTheme.borderPink.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              creator.quote,
                              style: GoogleFonts.caveat(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: MemoraTheme.textMedium,
                              ),
                            ),
                          ),

                          // Expanded Details
                          if (isExpanded) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: creator.skills.map((skill) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: MemoraTheme.borderPink),
                                  ),
                                  child: Text(
                                    skill,
                                    style: GoogleFonts.nunito(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: MemoraTheme.textDark,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                _buildSocialChip(
                                  icon: Icons.camera_alt_outlined,
                                  label: creator.instagram,
                                ),
                                const SizedBox(width: 8),
                                _buildSocialChip(
                                  icon: Icons.code_rounded,
                                  label: creator.github,
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: MemoraTheme.softPinkBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: MemoraTheme.primaryPink),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: MemoraTheme.textMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppTechFooter() {
    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            MemoraTheme.primaryLightPink.withValues(alpha: 0.5),
            Colors.white,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MemoraTheme.borderPink),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.favorite_rounded, color: MemoraTheme.primaryPink, size: 18),
              const SizedBox(width: 6),
              Text(
                'Memora Photo Booth Pro',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: MemoraTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Tugas Besar Mobile Programming • 6 Mahasiswa',
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: MemoraTheme.textMedium,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Powered by Flutter 3.47 • Firebase Auth & Cloud Firestore • Material 3',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 10,
              color: MemoraTheme.textLight,
            ),
          ),
        ],
      ),
    );
  }
}

