import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/sample_data.dart';
import '../theme/memora_theme.dart';
import '../widgets/photo_strip_widget.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback? onBack;

  const OnboardingScreen({
    super.key,
    required this.onNext,
    this.onBack,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _slides = [
    {
      'title': 'Capture\nYour Best Moments',
      'subtitle': 'Abadikan 4 pose terbaikmu dengan studio photo booth estetik ala Korea ♡',
      'icon': Icons.camera_alt_rounded,
      'badge': 'KOREAN PHOTO BOOTH',
    },
    {
      'title': 'Aesthetic Frames\n& Cute Stickers',
      'subtitle': 'Pilih berbagai template lucu, warna frame pastel, dan stiker imut sesukamu ✨',
      'icon': Icons.palette_rounded,
      'badge': 'FRAMES & STICKERS',
    },
    {
      'title': 'Save, Print &\nShare Memories',
      'subtitle': 'Simpan ke galeri dalam kualitas Ultra HD 1080p dan bagikan ke teman-temanmu!',
      'icon': Icons.photo_library_rounded,
      'badge': 'HD GALLERY & SHARE',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNext() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MemoraTheme.softPinkBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar with Back & Skip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (widget.onBack != null)
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                      onPressed: widget.onBack,
                      color: MemoraTheme.textDark,
                    )
                  else
                    const SizedBox(width: 48),
                  // Progress Dots Indicator in top bar
                  Row(
                    children: List.generate(_slides.length, (idx) {
                      final isActive = idx == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive ? MemoraTheme.primaryPink : MemoraTheme.borderPink,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  TextButton(
                    onPressed: widget.onNext,
                    style: TextButton.styleFrom(
                      foregroundColor: MemoraTheme.primaryDarkPink,
                    ),
                    child: Text(
                      'Lewati',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // PageView Content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                itemBuilder: (context, index) {
                  return _buildSlideContent(index);
                },
              ),
            ),

            // Bottom CTA Button & Navigation
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 12, 28, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _goToNext,
                      style: FilledButton.styleFrom(
                        backgroundColor: MemoraTheme.primaryPink,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        elevation: 4,
                        shadowColor: MemoraTheme.primaryPink.withValues(alpha: 0.4),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentPage == _slides.length - 1 ? 'Mulai Sekarang ♡' : 'Lanjut',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              _currentPage == _slides.length - 1
                                  ? Icons.auto_awesome_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlideContent(int index) {
    final slide = _slides[index];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Visual Area - Strictly Clipped, Scaled & Contained
          Expanded(
            flex: 6,
            child: ClipRect(
              clipBehavior: Clip.hardEdge,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: _buildVisualForSlide(index),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Text & Description Area - Clean, Well-Spaced & Overflow-Safe
          Expanded(
            flex: 4,
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Category badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: MemoraTheme.primaryLightPink.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        slide['badge'] as String,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: MemoraTheme.primaryDarkPink,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      slide['title'] as String,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: MemoraTheme.textDark,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      slide['subtitle'] as String,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        color: MemoraTheme.textMedium,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualForSlide(int index) {
    final leftTemplate = SampleData.templates.firstWhere(
      (t) => t.id == 'lavender_stars',
      orElse: () => SampleData.templates[0],
    );
    final rightTemplate = SampleData.templates.firstWhere(
      (t) => t.id == 'aesthetic_daisy',
      orElse: () => SampleData.templates[0],
    );

    switch (index) {
      case 0:
        // Balanced 3-card 2x2 fan out, strictly bounded so cards never collide with text
        return ClipRect(
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: 320,
            height: 248,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Left Tilted Card (Lavender 2x2)
                Transform.translate(
                  offset: const Offset(-68, 10),
                  child: Transform.rotate(
                    angle: -0.14,
                    child: Container(
                      height: 172,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.10),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: 155,
                          child: PhotoStripWidget(
                            template: leftTemplate,
                            photoUrls: SampleData.defaultBoothPoses,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Right Tilted Card (Daisy Cream 2x2)
                Transform.translate(
                  offset: const Offset(68, 10),
                  child: Transform.rotate(
                    angle: 0.14,
                    child: Container(
                      height: 172,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.10),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: 155,
                          child: PhotoStripWidget(
                            template: rightTemplate,
                            photoUrls: SampleData.mockPortraits,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Center Foreground Card (Sakura 2x2)
                Transform.translate(
                  offset: const Offset(0, -2),
                  child: Container(
                    height: 204,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: MemoraTheme.primaryPink.withValues(alpha: 0.28),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: 165,
                        child: PhotoStripWidget(
                          template: SampleData.templates[0],
                          photoUrls: SampleData.mockPortraits,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

      case 1:
        // Showcase of Frames & Stickers
        return ClipRect(
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: 320,
            height: 248,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Center card
                Container(
                  height: 196,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: MemoraTheme.primaryPink.withValues(alpha: 0.22),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: 160,
                      child: PhotoStripWidget(
                        template: SampleData.templates[0],
                        photoUrls: SampleData.mockPortraits,
                      ),
                    ),
                  ),
                ),
                // Floating stickers around
                Positioned(
                  top: 14,
                  left: 6,
                  child: _buildFloatingBadge('🌸 Sakura Vibe', Colors.pink.shade50, MemoraTheme.primaryDarkPink),
                ),
                Positioned(
                  top: 26,
                  right: 6,
                  child: _buildFloatingBadge('✨ Korean Cut', Colors.amber.shade50, Colors.amber.shade900),
                ),
                Positioned(
                  bottom: 22,
                  left: 6,
                  child: _buildFloatingBadge('🎀 Y2K Cyber', Colors.purple.shade50, Colors.purple.shade700),
                ),
                Positioned(
                  bottom: 30,
                  right: 6,
                  child: _buildFloatingBadge('💖 Cute Mood', Colors.pink.shade50, MemoraTheme.primaryPink),
                ),
              ],
            ),
          ),
        );

      case 2:
      default:
        // Gallery & Instant Print Visual
        return ClipRect(
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: 320,
            height: 248,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: const Offset(0, -10),
                  child: Container(
                    height: 194,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: 160,
                        child: PhotoStripWidget(
                          template: SampleData.templates[3],
                          photoUrls: SampleData.defaultBoothPoses,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle_rounded, color: Color(0xFF20C997), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Ultra HD • Cetak Siap',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: MemoraTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    }
  }

  Widget _buildFloatingBadge(String text, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: textColor.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}
