import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/memora_theme.dart';
import '../widgets/memora_logo.dart';
import '../widgets/smooth_click.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onNext;
  final bool isLoggedIn;
  final String? loggedInUserName;

  const SplashScreen({
    super.key,
    required this.onNext,
    this.isLoggedIn = false,
    this.loggedInUserName,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  Timer? _autoNavTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _controller.forward();

    // Jika pengguna sudah login, tampilkan animasi sambutan keren 1.8 detik lalu otomatis masuk ke Beranda
    if (widget.isLoggedIn) {
      _autoNavTimer = Timer(const Duration(milliseconds: 2000), () {
        if (mounted) {
          widget.onNext();
        }
      });
    }
  }

  @override
  void dispose() {
    _autoNavTimer?.cancel();
    _controller.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MemoraTheme.softPinkBg,
      body: Stack(
        children: [
          // Gentle ambient decorative circles
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.pink.shade100.withValues(alpha: 0.35),
              ),
            ),
          ),
          Positioned(
            top: 130,
            left: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: MemoraTheme.pastelLavender.withValues(alpha: 0.35),
              ),
            ),
          ),

          // Main Center Visual Content
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Animated Memora Logo
                        ScaleTransition(
                          scale: _pulseAnimation,
                          child: const MemoraLogo(
                            size: 110,
                            showText: true,
                            showTagline: true,
                          ),
                        ),

                        const SizedBox(height: 38),

                        // Jika sudah login: tampilkan kartu sambutan & loading spinner estetik
                        if (widget.isLoggedIn) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: MemoraTheme.primaryPink.withValues(alpha: 0.15),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                              border: Border.all(color: MemoraTheme.borderPink),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: MemoraTheme.primaryPink,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Selamat datang kembali! ✨',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: MemoraTheme.textDark,
                                      ),
                                    ),
                                    if (widget.loggedInUserName != null)
                                      Text(
                                        widget.loggedInUserName!,
                                        style: GoogleFonts.nunito(
                                          fontSize: 11,
                                          color: MemoraTheme.primaryDarkPink,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Tombol Masuk Sekarang jika tidak ingin menunggu timer
                          TextButton(
                            onPressed: () {
                              _autoNavTimer?.cancel();
                              widget.onNext();
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Masuk Langsung ke Beranda',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: MemoraTheme.primaryDarkPink,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_forward_rounded, size: 16, color: MemoraTheme.primaryDarkPink),
                              ],
                            ),
                          ),
                        ] else ...[
                          // Jika belum login: tampilkan tombol "Get Started" glowing (Mockup Gambar 4)
                          ScaleTransition(
                            scale: _pulseAnimation,
                            child: SmoothClick(
                              onTap: widget.onNext,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 15),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [MemoraTheme.primaryLightPink, MemoraTheme.primaryPink],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: MemoraTheme.primaryPink.withValues(alpha: 0.45),
                                      blurRadius: 18,
                                      offset: const Offset(0, 7),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Get Started',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 0.3,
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
              ),
            ),
          ),

          // Bottom Wavy Curves from Figma Mockup
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 120,
            child: CustomPaint(
              painter: _BottomWavePainter(color: Colors.pink.shade100.withValues(alpha: 0.7)),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 90,
            child: CustomPaint(
              painter: _BottomWavePainter(color: MemoraTheme.primaryPink.withValues(alpha: 0.35)),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomWavePainter extends CustomPainter {
  final Color color;

  _BottomWavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    path.moveTo(0, size.height * 0.45);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.1,
      size.width * 0.55,
      size.height * 0.35,
    );
    path.quadraticBezierTo(
      size.width * 0.8,
      size.height * 0.55,
      size.width,
      size.height * 0.2,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
