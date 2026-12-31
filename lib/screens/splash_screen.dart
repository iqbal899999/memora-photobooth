import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/memora_theme.dart';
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
  static const Color _bgBlush = Color(0xFFFFF5F7);
  static const Color _pinkPrimary = Color(0xFFF7739E);
  static const Color _pinkSoft = Color(0xFFFFC3D4);
  static const Color _pinkDeep = Color(0xFFFF82A9);
  static const Color _waveBack = Color(0xFFF9C8D5);
  static const Color _waveFront = Color(0xFFF7AEC2);
  static const Color _slateTagline = Color(0xFF5A6275);

  // Master entrance timeline (0ms -> 2100ms)
  late final AnimationController _entranceController;
  // Continuous ambient float (bokeh + dual waves)
  late final AnimationController _ambientController;
  // Heartbeat loop
  late final AnimationController _heartbeatController;
  // CTA button shimmer sweep loop
  late final AnimationController _shimmerController;
  // Camera flash burst + screen white flash + sparkle particles
  late final AnimationController _flashController;

  // Entrance animations matching CSS timeline
  late final Animation<double> _bokehFade;
  late final Animation<double> _bokehScale;
  late final Animation<double> _wavesFade;
  late final Animation<double> _wavesSlideY;
  late final Animation<double> _cameraOpacity;
  late final Animation<double> _cameraScale;
  late final Animation<double> _cameraAngle;
  late final Animation<double> _cameraTranslateY;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<double> _wordmarkSlideY;
  late final Animation<double> _wordmarkScale;
  late final Animation<double> _bubbleOpacity;
  late final Animation<double> _bubbleScale;
  late final Animation<double> _bubbleTranslateY;
  late final Animation<double> _subtitleOpacity;
  late final Animation<double> _subtitleSpacing;
  late final Animation<double> _subtitleSlideY;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _taglineSlideY;
  late final Animation<double> _ctaOpacity;
  late final Animation<double> _ctaScale;
  late final Animation<double> _ctaSlideY;

  Timer? _flashTriggerTimer;
  Timer? _autoNavTimer;
  Timer? _ctaNavTimer;
  bool _isNavigating = false;
  late List<_SparkleParticle> _particles;

  @override
  void initState() {
    super.initState();

    _particles = _generateParticles(seed: 42);

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    )..repeat(reverse: true);

    _heartbeatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();

    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    // Bokeh: 0ms -> 1000ms
    _bokehFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.48, curve: Curves.easeOut),
    );
    _bokehScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.57, curve: Curves.easeOutCubic),
      ),
    );

    // Bottom waves: 0ms -> 1100ms
    _wavesFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.40, curve: Curves.easeOut),
    );
    _wavesSlideY = Tween<double>(begin: 70.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.52, curve: Curves.easeOutCubic),
      ),
    );

    // Camera pop & elastic tilt: 200ms -> 1050ms
    _cameraOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.10, 0.35, curve: Curves.easeOut),
    );
    _cameraScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.3, end: 1.07).chain(CurveTween(curve: Curves.easeOutCubic)), weight: 65),
      TweenSequenceItem(tween: Tween(begin: 1.07, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)), weight: 35),
    ]).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.10, 0.50)),
    );
    _cameraAngle = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: -18 * math.pi / 180, end: -4 * math.pi / 180), weight: 65),
      TweenSequenceItem(tween: Tween(begin: -4 * math.pi / 180, end: -7 * math.pi / 180), weight: 35),
    ]).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.10, 0.50)),
    );
    _cameraTranslateY = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 20.0, end: -3.0), weight: 65),
      TweenSequenceItem(tween: Tween(begin: -3.0, end: 0.0), weight: 35),
    ]).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.10, 0.50)),
    );

    // Wordmark "Memora": 520ms -> 1270ms
    _wordmarkOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.25, 0.55, curve: Curves.easeOut),
    );
    _wordmarkSlideY = Tween<double>(begin: 18.0, end: 0.0).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.25, 0.60, curve: Curves.easeOutCubic)),
    );
    _wordmarkScale = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.25, 0.60, curve: Curves.easeOutCubic)),
    );

    // Heart bubble: 780ms -> 1480ms
    _bubbleOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.37, 0.55, curve: Curves.easeOut),
    );
    _bubbleScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.12).chain(CurveTween(curve: Curves.easeOutCubic)), weight: 70),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)), weight: 30),
    ]).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.37, 0.70)),
    );
    _bubbleTranslateY = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 15.0, end: -4.0), weight: 70),
      TweenSequenceItem(tween: Tween(begin: -4.0, end: 0.0), weight: 30),
    ]).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.37, 0.70)),
    );

    // Subtitle "PHOTOBOOTH": 820ms -> 1620ms
    _subtitleOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.39, 0.77, curve: Curves.easeOut),
    );
    _subtitleSpacing = Tween<double>(begin: 2.0, end: 5.5).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.39, 0.77, curve: Curves.easeOutCubic)),
    );
    _subtitleSlideY = Tween<double>(begin: 8.0, end: 0.0).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.39, 0.77, curve: Curves.easeOutCubic)),
    );

    // Tagline "Small moments, big memories": 1080ms -> 1830ms
    _taglineOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.51, 0.87, curve: Curves.easeOut),
    );
    _taglineSlideY = Tween<double>(begin: 14.0, end: 0.0).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.51, 0.87, curve: Curves.easeOut)),
    );

    // CTA "Get Started" button: 1320ms -> 2070ms
    _ctaOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.63, 0.90, curve: Curves.easeOut),
    );
    _ctaScale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.63, 0.98, curve: Curves.easeOutBack)),
    );
    _ctaSlideY = Tween<double>(begin: 22.0, end: 0.0).animate(
      CurvedAnimation(parent: _entranceController, curve: const Interval(0.63, 0.98, curve: Curves.easeOutBack)),
    );

    _entranceController.forward();

    // Trigger camera flash right as heart bubble pops from lens (~760ms)
    _flashTriggerTimer = Timer(const Duration(milliseconds: 760), () {
      if (mounted) {
        _triggerFlashEffect();
      }
    });

    if (widget.isLoggedIn) {
      _autoNavTimer = Timer(const Duration(milliseconds: 2400), () {
        if (mounted && !_isNavigating) {
          _isNavigating = true;
          widget.onNext();
        }
      });
    }
  }

  List<_SparkleParticle> _generateParticles({required int seed}) {
    const symbols = ['✦', '✨', '★', '●'];
    const colors = [_pinkPrimary, _pinkDeep, Color(0xFFF9A8D4), Color(0xFFC084FC)];
    final rand = math.Random(seed);
    return List.generate(14, (i) {
      final angle = (math.pi * 2 * i) / 14 + (rand.nextDouble() * 0.3);
      final distance = 75.0 + rand.nextDouble() * 85.0;
      return _SparkleParticle(
        symbol: symbols[i % symbols.length],
        color: colors[i % colors.length],
        fontSize: 12.0 + rand.nextDouble() * 10.0,
        dx: math.cos(angle) * distance,
        dy: math.sin(angle) * distance - 20.0,
        rotation: (rand.nextDouble() - 0.5) * 1.5,
      );
    });
  }

  void _triggerFlashEffect() {
    _particles = _generateParticles(seed: DateTime.now().microsecondsSinceEpoch);
    _flashController.forward(from: 0.0);
  }

  void _handleGetStarted() {
    if (_isNavigating) return;
    _isNavigating = true;
    _triggerFlashEffect();
    _ctaNavTimer = Timer(const Duration(milliseconds: 260), () {
      if (mounted) {
        widget.onNext();
      }
    });
  }

  @override
  void dispose() {
    _flashTriggerTimer?.cancel();
    _autoNavTimer?.cancel();
    _ctaNavTimer?.cancel();
    _entranceController.dispose();
    _ambientController.dispose();
    _heartbeatController.dispose();
    _shimmerController.dispose();
    _flashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgBlush,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Bokeh Pastel Circles (Top-Left Lavender & Top-Right Soft Pink)
          AnimatedBuilder(
            animation: Listenable.merge([_entranceController, _ambientController]),
            builder: (context, child) {
              final floatVal = _ambientController.value;
              final floatDx = floatVal * 8.0;
              final floatDy = -floatVal * 12.0;
              final floatScale = 1.0 + floatVal * 0.04;
              return Stack(
                children: [
                  Positioned(
                    left: -64,
                    top: 112,
                    child: Opacity(
                      opacity: _bokehFade.value,
                      child: Transform.translate(
                        offset: Offset(floatDx, floatDy),
                        child: Transform.scale(
                          scale: _bokehScale.value * floatScale,
                          child: Container(
                            width: 176,
                            height: 176,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color.fromRGBO(232, 224, 248, 0.72),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -56,
                    top: -48,
                    child: Opacity(
                      opacity: _bokehFade.value,
                      child: Transform.translate(
                        offset: Offset(-floatDx * 0.8, floatDy * 0.7),
                        child: Transform.scale(
                          scale: _bokehScale.value * floatScale,
                          child: Container(
                            width: 256,
                            height: 256,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color.fromRGBO(251, 212, 224, 0.65),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // 2. Bottom Dual Pastel Waves
          Positioned(
            left: 0,
            right: 0,
            bottom: -6,
            height: 120,
            child: AnimatedBuilder(
              animation: Listenable.merge([_entranceController, _ambientController]),
              builder: (context, _) {
                final sway = math.sin(_ambientController.value * math.pi) * 6.0;
                return Opacity(
                  opacity: _wavesFade.value,
                  child: Transform.translate(
                    offset: Offset(0, _wavesSlideY.value),
                    child: CustomPaint(
                      painter: _DualPastelWavesPainter(
                        backColor: _waveBack,
                        frontColor: _waveFront,
                        backShiftX: sway - 3.0,
                        frontShiftX: -sway + 3.0,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // 3. Center Hero Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 72),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Hero Stack: Lens Flash Burst + Sparkle Particles + Vector Camera & Logo
                    SizedBox(
                      width: 310,
                      height: 195,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          // Radial Flash Burst behind/over lens
                          AnimatedBuilder(
                            animation: _flashController,
                            builder: (context, _) {
                              final t = _flashController.value;
                              if (t == 0 || t > 0.62) return const SizedBox.shrink();
                              final p = (t / 0.62).clamp(0.0, 1.0);
                              final burstScale = p < 0.2
                                  ? 0.15 + (p / 0.2) * 1.1
                                  : 1.25 + ((p - 0.2) / 0.8) * 0.55;
                              final burstOpacity = p < 0.2
                                  ? (p / 0.2)
                                  : (1.0 - (p - 0.2) / 0.8);
                              return Positioned(
                                top: -65,
                                left: -10,
                                child: IgnorePointer(
                                  child: Opacity(
                                    opacity: burstOpacity.clamp(0.0, 1.0),
                                    child: Transform.scale(
                                      scale: burstScale,
                                      child: Container(
                                        width: 330,
                                        height: 330,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: RadialGradient(
                                            colors: [
                                              Color.fromRGBO(255, 255, 255, 0.98),
                                              Color.fromRGBO(255, 228, 238, 0.85),
                                              Color.fromRGBO(247, 115, 158, 0.0),
                                            ],
                                            stops: [0.0, 0.35, 0.72],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          // Interactive Tap on Logo/Camera triggers flash burst
                          GestureDetector(
                            onTap: _triggerFlashEffect,
                            behavior: HitTestBehavior.translucent,
                            child: AnimatedBuilder(
                              animation: Listenable.merge([_entranceController, _heartbeatController]),
                              builder: (context, _) {
                                // Heartbeat curve matching CSS gentleHeartbeat
                                final hb = _heartbeatController.value;
                                double heartScale = 1.0;
                                if (hb < 0.18) {
                                  heartScale = 1.0 + (hb / 0.18) * 0.14;
                                } else if (hb < 0.35) {
                                  heartScale = 1.14 - ((hb - 0.18) / 0.17) * 0.16;
                                } else if (hb < 0.52) {
                                  heartScale = 0.98 + ((hb - 0.35) / 0.17) * 0.10;
                                } else if (hb < 0.70) {
                                  heartScale = 1.08 - ((hb - 0.52) / 0.18) * 0.08;
                                }

                                return Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    // Vintage Camera Illustration
                                    Positioned.fill(
                                      child: Opacity(
                                        opacity: _cameraOpacity.value,
                                        child: Transform.translate(
                                          offset: Offset(0, _cameraTranslateY.value),
                                          child: CustomPaint(
                                            painter: _VintageCameraPainter(
                                              scale: _cameraScale.value,
                                              angle: _cameraAngle.value,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Heart Speech Bubble
                                    Positioned.fill(
                                      child: Opacity(
                                        opacity: _bubbleOpacity.value,
                                        child: Transform.translate(
                                          offset: Offset(0, _bubbleTranslateY.value),
                                          child: CustomPaint(
                                            painter: _HeartBubblePainter(
                                              bubbleScale: _bubbleScale.value,
                                              heartBeatScale: heartScale,
                                              heartColor: _pinkPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Wordmark Row: Blush backdrop pill + Curly Pink 'M' + Serif 'emora'
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      top: 96,
                                      child: Center(
                                        child: Opacity(
                                          opacity: _wordmarkOpacity.value,
                                          child: Transform.translate(
                                            offset: Offset(0, _wordmarkSlideY.value),
                                            child: Transform.scale(
                                              scale: _wordmarkScale.value,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: _bgBlush,
                                                  borderRadius: BorderRadius.circular(14),
                                                ),
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    crossAxisAlignment: CrossAxisAlignment.end,
                                                    children: [
                                                      SizedBox(
                                                        width: 72,
                                                        height: 52,
                                                        child: CustomPaint(
                                                          painter: _CurlyMPainter(color: _pinkPrimary),
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding: const EdgeInsets.only(bottom: 2),
                                                        child: Text(
                                                          'emora',
                                                          style: GoogleFonts.playfairDisplay(
                                                            fontSize: 48,
                                                            fontWeight: FontWeight.w800,
                                                            color: const Color(0xFF0F0F12),
                                                            letterSpacing: -1.5,
                                                            height: 1.0,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),

                          // Sparkle & Heart Particles Burst
                          AnimatedBuilder(
                            animation: _flashController,
                            builder: (context, _) {
                              final t = _flashController.value;
                              if (t == 0 || t >= 1.0) return const SizedBox.shrink();
                              final eased = Curves.easeOutCubic.transform(t);
                              final opacity = (1.0 - t).clamp(0.0, 1.0);
                              final scale = 0.3 + eased * 0.8;
                              return Positioned.fill(
                                child: IgnorePointer(
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: _particles.map((pt) {
                                      return Positioned(
                                        left: 162 + pt.dx * eased,
                                        top: 64 + pt.dy * eased,
                                        child: Opacity(
                                          opacity: opacity,
                                          child: Transform.rotate(
                                            angle: pt.rotation * eased,
                                            child: Transform.scale(
                                              scale: scale,
                                              child: Text(
                                                pt.symbol,
                                                style: TextStyle(
                                                  color: pt.color,
                                                  fontSize: pt.fontSize,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    // Subtitle "PHOTOBOOTH"
                    AnimatedBuilder(
                      animation: _entranceController,
                      builder: (context, _) {
                        return Opacity(
                          opacity: _subtitleOpacity.value,
                          child: Transform.translate(
                            offset: Offset(0, _subtitleSlideY.value - 12),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Text(
                                'PHOTOBOOTH',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF3F4451),
                                  letterSpacing: _subtitleSpacing.value,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    // Tagline Handwritten Caveat
                    AnimatedBuilder(
                      animation: _entranceController,
                      builder: (context, _) {
                        return Opacity(
                          opacity: _taglineOpacity.value,
                          child: Transform.translate(
                            offset: Offset(0, _taglineSlideY.value),
                            child: Text(
                              'Small moments,\nbig memories',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.caveat(
                                fontSize: 27,
                                fontWeight: FontWeight.w600,
                                color: _slateTagline,
                                height: 1.2,
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 30),

                    // Action Area: Logged-in Welcome Card OR Shimmering "Get Started" CTA
                    AnimatedBuilder(
                      animation: _entranceController,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _ctaOpacity.value,
                          child: Transform.translate(
                            offset: Offset(0, _ctaSlideY.value),
                            child: Transform.scale(
                              scale: _ctaScale.value,
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: widget.isLoggedIn ? _buildLoggedInWelcomeCard() : _buildGetStartedButton(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 4. Full-Viewport Camera White Flash Overlay
          AnimatedBuilder(
            animation: _flashController,
            builder: (context, _) {
              final t = _flashController.value;
              if (t == 0 || t > 0.45) return const SizedBox.shrink();
              final p = (t / 0.45).clamp(0.0, 1.0);
              final opacity = (0.85 * (1.0 - Curves.easeOut.transform(p))).clamp(0.0, 1.0);
              return IgnorePointer(
                child: Container(
                  color: Colors.white.withValues(alpha: opacity),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGetStartedButton() {
    return SmoothClick(
      onTap: _handleGetStarted,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_pinkSoft, _pinkDeep],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: _pinkDeep.withValues(alpha: 0.55),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: _pinkDeep.withValues(alpha: 0.30),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Button Shimmer Sweep
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _shimmerController,
                  builder: (context, _) {
                    final v = _shimmerController.value;
                    if (v < 0.55) return const SizedBox.shrink();
                    final progress = (v - 0.55) / 0.45; // 0 -> 1
                    final alignX = -1.8 + progress * 3.6;
                    return FractionallySizedBox(
                      widthFactor: 0.55,
                      alignment: Alignment(alignX, 0),
                      child: Transform.rotate(
                        angle: -0.35,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Color.fromRGBO(255, 255, 255, 0.45),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      'Get Started',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoggedInWelcomeCard() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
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
        const SizedBox(height: 18),
        TextButton(
          onPressed: () {
            _autoNavTimer?.cancel();
            if (!_isNavigating) {
              _isNavigating = true;
              widget.onNext();
            }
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
      ],
    );
  }
}

class _SparkleParticle {
  final String symbol;
  final Color color;
  final double fontSize;
  final double dx;
  final double dy;
  final double rotation;

  const _SparkleParticle({
    required this.symbol,
    required this.color,
    required this.fontSize,
    required this.dx,
    required this.dy,
    required this.rotation,
  });
}

/// Painter untuk kamera vintage hitam-putih dengan animasi skala & rotasi
class _VintageCameraPainter extends CustomPainter {
  final double scale;
  final double angle;

  _VintageCameraPainter({
    required this.scale,
    required this.angle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 320.0;
    final sy = size.height / 195.0;

    canvas.save();
    canvas.scale(sx, sy);

    // Pivot pada (185, 115) sesuai transform-origin SVG
    canvas.translate(185, 115);
    canvas.rotate(angle);
    canvas.scale(scale);
    canvas.translate(-185, -115);

    final whiteFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final darkStroke = Paint()
      ..color = const Color(0xFF18181B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final darkFill = Paint()
      ..color = const Color(0xFF18181B)
      ..style = PaintingStyle.fill;

    // Tombol shutter atas kiri
    final shutterRect = RRect.fromRectAndRadius(const Rect.fromLTWH(132, 54, 14, 6), const Radius.circular(2));
    canvas.drawRRect(shutterRect, whiteFill);
    canvas.drawRRect(shutterRect, darkStroke..strokeWidth = 2.4);

    // Jendela bidik / flash atas kanan
    final flashRect = RRect.fromRectAndRadius(const Rect.fromLTWH(193, 48, 24, 9), const Radius.circular(2.5));
    canvas.drawRRect(flashRect, whiteFill);
    canvas.drawRRect(flashRect, darkStroke..strokeWidth = 2.4);
    canvas.drawLine(const Offset(198, 52.5), const Offset(212, 52.5), darkStroke..strokeWidth = 1.8);

    // Bodi utama kamera
    final bodyRect = RRect.fromRectAndRadius(const Rect.fromLTWH(122, 60, 106, 58), const Radius.circular(9));
    canvas.drawRRect(bodyRect, whiteFill);
    canvas.drawRRect(bodyRect, darkStroke..strokeWidth = 2.6);

    // Garis dekorasi & strip kamera
    canvas.drawLine(const Offset(123, 73), const Offset(227, 73), darkStroke..strokeWidth = 2.2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(198, 64, 20, 6), const Radius.circular(1.5)),
      darkFill,
    );

    // Lingkaran kecil kiri & 3 titik detail kanan
    canvas.drawCircle(const Offset(136, 84), 4.5, whiteFill);
    canvas.drawCircle(const Offset(136, 84), 4.5, darkStroke..strokeWidth = 2.2);
    canvas.drawCircle(const Offset(211, 83), 1.5, darkFill);
    canvas.drawCircle(const Offset(217, 83), 1.5, darkFill);
    canvas.drawCircle(const Offset(214, 88), 1.5, darkFill);

    // Lensa kamera tengah
    canvas.drawCircle(const Offset(174, 95), 24, whiteFill);
    canvas.drawCircle(const Offset(174, 95), 24, darkStroke..strokeWidth = 2.6);
    canvas.drawCircle(const Offset(174, 95), 17.5, whiteFill);
    canvas.drawCircle(const Offset(174, 95), 17.5, darkStroke..strokeWidth = 2.0);

    // Kilau lengkung pada lensa
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(174, 95), radius: 13),
      -2.45,
      1.35,
      false,
      darkStroke..strokeWidth = 2.0,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VintageCameraPainter oldDelegate) =>
      oldDelegate.scale != scale || oldDelegate.angle != angle;
}

/// Painter untuk gelembung ucapan putih dengan ikon hati merah muda berdetak
class _HeartBubblePainter extends CustomPainter {
  final double bubbleScale;
  final double heartBeatScale;
  final Color heartColor;

  _HeartBubblePainter({
    required this.bubbleScale,
    required this.heartBeatScale,
    required this.heartColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 320.0;
    final sy = size.height / 195.0;

    canvas.save();
    canvas.scale(sx, sy);

    // Pivot gelembung di (155, 88)
    canvas.translate(155, 88);
    canvas.scale(bubbleScale);
    canvas.translate(-155, -88);

    final bubblePath = Path()
      ..moveTo(151, 24)
      ..cubicTo(169, 24, 183, 37, 183, 54)
      ..cubicTo(183, 63, 179, 71, 172, 77)
      ..lineTo(176, 86)
      ..lineTo(164, 81)
      ..cubicTo(160, 83, 155, 84, 151, 84)
      ..cubicTo(133, 84, 119, 71, 119, 54)
      ..cubicTo(119, 37, 133, 24, 151, 24)
      ..close();

    canvas.drawPath(
      bubblePath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      bubblePath,
      Paint()
        ..color = const Color(0xFF18181B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.3
        ..strokeJoin = StrokeJoin.round,
    );

    // Kilau lembut & titik detail dalam gelembung
    final shinePaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final shinePath = Path()
      ..moveTo(127, 49)
      ..quadraticBezierTo(128, 37, 138, 33);
    canvas.drawPath(shinePath, shinePaint);

    final dotPaint = Paint()..color = const Color(0xFF18181B);
    canvas.drawCircle(const Offset(173, 46), 1.3, dotPaint);
    canvas.drawCircle(const Offset(176, 50), 1.1, dotPaint);

    // Hati pink berdetak di tengah gelembung
    canvas.save();
    canvas.translate(151, 55);
    canvas.scale(heartBeatScale);
    canvas.translate(-151, -55);

    final heartPath = Path()
      ..moveTo(151, 68)
      ..cubicTo(151, 68, 134, 57, 134, 46.5)
      ..cubicTo(134, 41.2, 138.2, 37.5, 143, 37.5)
      ..cubicTo(146.5, 37.5, 149.5, 39.6, 151, 42.4)
      ..cubicTo(152.5, 39.6, 155.5, 37.5, 159, 37.5)
      ..cubicTo(163.8, 37.5, 168, 41.2, 168, 46.5)
      ..cubicTo(168, 57, 151, 68, 151, 68)
      ..close();

    canvas.drawPath(
      heartPath,
      Paint()
        ..color = heartColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      heartPath,
      Paint()
        ..color = const Color(0xFF18181B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round,
    );

    // Kilau putih kecil pada hati
    final heartHighlight = Path()
      ..moveTo(139, 45)
      ..cubicTo(139, 42.5, 141, 41, 143, 41);
    canvas.drawPath(
      heartHighlight,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HeartBubblePainter oldDelegate) =>
      oldDelegate.bubbleScale != bubbleScale || oldDelegate.heartBeatScale != heartBeatScale;
}

/// Painter untuk huruf kapital 'M' keriting berwarna pink
class _CurlyMPainter extends CustomPainter {
  final Color color;

  _CurlyMPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 80.0;
    final sy = size.height / 56.0;
    canvas.save();
    canvas.scale(sx, sy);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      // Swirl bawah kiri
      ..moveTo(22, 50)
      ..cubicTo(14, 50, 9, 45, 9, 38)
      ..cubicTo(9, 31, 15, 27, 20, 29)
      ..cubicTo(23, 30, 23, 34, 20, 35)
      ..cubicTo(18, 36, 16, 34, 17, 32)
      // Lengkungan utama batang kiri + curl atas
      ..moveTo(22, 50)
      ..cubicTo(28, 50, 31, 44, 31, 35)
      ..lineTo(31, 14)
      ..cubicTo(31, 9, 26, 5, 19, 5)
      ..cubicTo(10, 5, 4, 12, 4, 20)
      ..cubicTo(4, 26, 8, 30, 13, 30)
      ..cubicTo(16, 30, 18, 28, 17, 25)
      ..cubicTo(16, 23, 13, 24, 13, 26)
      // Bagian tengah V dan kaki kanan M
      ..moveTo(31, 13)
      ..lineTo(48, 45)
      ..lineTo(65, 13)
      ..lineTo(65, 44)
      ..cubicTo(65, 48, 68, 50, 72, 50)
      // Serif bawah & atas kanan
      ..moveTo(59, 50)
      ..lineTo(76, 50)
      ..moveTo(26, 5)
      ..lineTo(35, 5)
      ..moveTo(61, 5)
      ..lineTo(71, 5);

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CurlyMPainter oldDelegate) => oldDelegate.color != color;
}

/// Painter untuk gelombang pastel ganda di bagian bawah layar
class _DualPastelWavesPainter extends CustomPainter {
  final Color backColor;
  final Color frontColor;
  final double backShiftX;
  final double frontShiftX;

  _DualPastelWavesPainter({
    required this.backColor,
    required this.frontColor,
    required this.backShiftX,
    required this.frontShiftX,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 400.0;
    final sy = size.height / 110.0;

    // Gelombang belakang
    canvas.save();
    canvas.translate(backShiftX, 0);
    canvas.scale(sx * 1.03, sy);
    canvas.translate(-6, 0);
    final backPath = Path()
      ..moveTo(-20, 48)
      ..cubicTo(85, 15, 235, 82, 420, 34)
      ..lineTo(420, 120)
      ..lineTo(-20, 120)
      ..close();
    canvas.drawPath(backPath, Paint()..color = backColor);
    canvas.restore();

    // Gelombang depan
    canvas.save();
    canvas.translate(frontShiftX, 0);
    canvas.scale(sx * 1.03, sy);
    canvas.translate(-6, 0);
    final frontPath = Path()
      ..moveTo(-20, 68)
      ..cubicTo(110, 35, 255, 96, 420, 56)
      ..lineTo(420, 120)
      ..lineTo(-20, 120)
      ..close();
    canvas.drawPath(frontPath, Paint()..color = frontColor);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DualPastelWavesPainter oldDelegate) =>
      oldDelegate.backShiftX != backShiftX || oldDelegate.frontShiftX != frontShiftX;
}
