import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/memora_theme.dart';
import '../widgets/memora_logo.dart';

class EmptyStateScreen extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onHome;
  final VoidCallback onGoToPhotoBooth;

  const EmptyStateScreen({
    super.key,
    required this.onBack,
    required this.onHome,
    required this.onGoToPhotoBooth,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MemoraTheme.softPinkBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Back (←) and Home (🏠)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    onPressed: onBack,
                  ),
                  IconButton(
                    icon: const Icon(Icons.home_rounded, size: 24, color: MemoraTheme.textDark),
                    onPressed: onHome,
                  ),
                ],
              ),
            ),

            // Centered Empty State Graphic & Copy
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Cute Camera Doodle Illustration with Heart & Sparkles
                      Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.pink.shade100.withValues(alpha: 0.5),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const MemoraLogo(
                          size: 90,
                          showText: false,
                          showTagline: false,
                        ),
                      ),

                      const SizedBox(height: 32),

                      Text(
                        'No Photos Yet',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: MemoraTheme.textDark,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Mulai abadikan momen spesialmu\ndi photo booth sekarang!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          color: MemoraTheme.textMedium,
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // "Go to Photo Booth" Primary Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: onGoToPhotoBooth,
                          style: FilledButton.styleFrom(
                            backgroundColor: MemoraTheme.primaryPink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            elevation: 3,
                            shadowColor: MemoraTheme.primaryPink.withValues(alpha: 0.35),
                          ),
                          child: Text(
                            'Go to Photo Booth',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
