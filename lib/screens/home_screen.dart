import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/sample_data.dart';
import '../models/models.dart';
import '../theme/memora_theme.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/modern_animations.dart';
import '../widgets/photo_strip_widget.dart';
import '../widgets/smooth_click.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onNewPhotoBooth;
  final VoidCallback onOpenGallery;
  final VoidCallback onOpenTemplates;
  final VoidCallback onOpenStickers;
  final VoidCallback onOpenSettings;
  final Function(PhotoBoothTemplate) onSelectTemplate;
  final int currentNavIndex;
  final ValueChanged<int> onNavTap;
  final String userName;
  final VoidCallback? onOpenSwitcher;
  final VoidCallback? onUploadFromGallery;

  const HomeScreen({
    super.key,
    this.userName = 'Teman Memora',
    required this.onNewPhotoBooth,
    required this.onOpenGallery,
    required this.onOpenTemplates,
    required this.onOpenStickers,
    required this.onOpenSettings,
    required this.onSelectTemplate,
    required this.currentNavIndex,
    required this.onNavTap,
    this.onOpenSwitcher,
    this.onUploadFromGallery,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MemoraTheme.softPinkBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar: Memora and Bell Icon
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/memora_logo_transparent.png',
                      height: 34,
                      fit: BoxFit.contain,
                    ),
                    const Spacer(),
                    // Notification Bell
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.shade50,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.notifications_outlined, size: 22, color: MemoraTheme.textDark),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Tidak ada notifikasi baru'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                          Positioned(
                            top: 10,
                            right: 12,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: MemoraTheme.primaryDarkPink,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Greeting
              ModernReveal(
                delay: const Duration(milliseconds: 40),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi, $userName! 👋',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: MemoraTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ready to capture some memories?',
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          color: MemoraTheme.textMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Big CTA Button: "+ New Photo Booth"
              ModernReveal(
                delay: const Duration(milliseconds: 110),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: SmoothClick(
                          onTap: onNewPhotoBooth,
                          child: ModernShimmerOverlay(
                            borderRadius: BorderRadius.circular(26),
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [MemoraTheme.primaryLightPink, MemoraTheme.primaryPink],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(26),
                                boxShadow: [
                                  BoxShadow(
                                    color: MemoraTheme.primaryPink.withValues(alpha: 0.35),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.photo_camera_rounded, size: 20, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Photo Booth',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (onUploadFromGallery != null) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 5,
                          child: SmoothClick(
                            onTap: onUploadFromGallery,
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(color: MemoraTheme.primaryPink, width: 1.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.pink.shade50.withValues(alpha: 0.5),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.upload_file_rounded, size: 20, color: MemoraTheme.primaryPink),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Unggah Foto',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: MemoraTheme.primaryDarkPink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // 4 Quick Action Cards (Gallery, Templates, Stickers, Settings)
              ModernReveal(
                delay: const Duration(milliseconds: 180),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildQuickAction(
                        icon: Icons.photo_library_outlined,
                        label: 'Gallery',
                        bgColor: const Color(0xFFFFE5EC),
                        iconColor: const Color(0xFFFF5D8F),
                        onTap: onOpenGallery,
                      ),
                      _buildQuickAction(
                        icon: Icons.grid_view_outlined,
                        label: 'Templates',
                        bgColor: const Color(0xFFE0F7EF),
                        iconColor: const Color(0xFF20C997),
                        onTap: onOpenTemplates,
                      ),
                      _buildQuickAction(
                        icon: Icons.auto_awesome_outlined,
                        label: 'Stickers',
                        bgColor: const Color(0xFFE8F0FE),
                        iconColor: const Color(0xFF4285F4),
                        onTap: onOpenStickers,
                      ),
                      _buildQuickAction(
                        icon: Icons.settings_outlined,
                        label: 'Settings',
                        bgColor: const Color(0xFFF3E8FF),
                        iconColor: const Color(0xFF9333EA),
                        onTap: onOpenSettings,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 26),

              // Section: "Popular Templates"
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Popular Templates',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: MemoraTheme.textDark,
                      ),
                    ),
                    GestureDetector(
                      onTap: onOpenTemplates,
                      child: Text(
                        'See All >',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: MemoraTheme.primaryPink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Daftar Horizontal Kartu Template Pilihan
              SizedBox(
                height: 310,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: SampleData.templates.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final tpl = SampleData.templates[index];
                    return _buildTemplateCard(context, tpl);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: currentNavIndex,
        onTap: onNavTap,
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return SmoothClick(
      onTap: onTap,
      scaleDown: 0.92,
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: iconColor.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: MemoraTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }

  // Widget kartu template di beranda
  Widget _buildTemplateCard(BuildContext context, PhotoBoothTemplate template) {
    return SmoothClick(
      onTap: () => onSelectTemplate(template),
      scaleDown: 0.95,
      child: Container(
        width: 175,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: MemoraTheme.borderPink.withValues(alpha: 0.8), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.shade50.withValues(alpha: 0.7),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Preview bingkai foto miniature yang diskalakan secara presisi
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: MemoraTheme.softPinkBg.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 135,
                        child: PhotoStripWidget(
                          template: template,
                          photoUrls: SampleData.mockPortraits,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: MemoraTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        template.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.nunito(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: MemoraTheme.textMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: template.isLiked ? const Color(0xFFFFE5EC) : Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    template.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    size: 15,
                    color: template.isLiked ? MemoraTheme.primaryPink : MemoraTheme.textLight,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
