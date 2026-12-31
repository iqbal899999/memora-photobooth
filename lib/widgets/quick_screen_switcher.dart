import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/memora_theme.dart';

class QuickScreenSwitcher {
  static void show(BuildContext context, Function(int) onSelectScreen) {
    final screens = [
      {'index': 1, 'name': '1. Splash Screen', 'desc': 'Logo & cute wave animation', 'icon': Icons.favorite_rounded},
      {'index': 2, 'name': '2. Onboarding', 'desc': 'Fan-out photo strips & intro', 'icon': Icons.auto_awesome_rounded},
      {'index': 3, 'name': '3. Home', 'desc': 'Beranda, +New Booth, templates', 'icon': Icons.home_rounded},
      {'index': 4, 'name': '4. Photo Booth (Camera)', 'desc': 'Live 4-cut capture simulator', 'icon': Icons.camera_alt_rounded},
      {'index': 5, 'name': '5. Preview & Edit', 'desc': 'Templates, filters, stickers', 'icon': Icons.edit_rounded},
      {'index': 6, 'name': '6. Gallery', 'desc': 'Masonry photo booth memories', 'icon': Icons.photo_library_rounded},
      {'index': 7, 'name': '7. Template Store', 'desc': 'Classic, Cute, Minimal, Seasonal', 'icon': Icons.style_rounded},
      {'index': 8, 'name': '8. Profile', 'desc': 'Profil pengguna, stats & menus', 'icon': Icons.person_rounded},
      {'index': 9, 'name': '9. Save / Share', 'desc': 'Final print strip & share options', 'icon': Icons.share_rounded},
      {'index': 10, 'name': '10. Empty State', 'desc': 'Cute camera "No Photos Yet"', 'icon': Icons.sentiment_neutral_rounded},
      {'index': 11, 'name': '11. Login Screen', 'desc': 'Masuk akun (Username, Email, Password)', 'icon': Icons.login_rounded},
      {'index': 12, 'name': '12. Register / Daftar', 'desc': 'Daftar akun (Username, HP, Email, Password)', 'icon': Icons.person_add_rounded},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.apps_rounded, color: MemoraTheme.primaryPink),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Navigasi Halaman Memora',
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: MemoraTheme.textDark,
                          ),
                        ),
                        Text(
                          'Pilih halaman untuk melihat tampilan aplikasi',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            color: MemoraTheme.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: screens.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = screens[index];
                  final idx = item['index'] as int;

                  return InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      onSelectScreen(idx);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: MemoraTheme.softPinkBg.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: MemoraTheme.borderPink),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: MemoraTheme.primaryPink,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              item['icon'] as IconData,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: MemoraTheme.textDark,
                                  ),
                                ),
                                Text(
                                  item['desc'] as String,
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    color: MemoraTheme.textMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: MemoraTheme.primaryDarkPink,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
