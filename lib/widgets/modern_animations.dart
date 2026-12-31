import 'dart:async';
import 'package:flutter/material.dart';

/// Animasi masuk modern (fade + slide + subtle scale) yang ringan dan aman untuk
/// staggered reveal di berbagai halaman.
class ModernReveal extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset beginOffset;
  final double beginScale;

  const ModernReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 480),
    this.beginOffset = const Offset(0, 0.06),
    this.beginScale = 0.97,
  });

  @override
  State<ModernReveal> createState() => _ModernRevealState();
}

class _ModernRevealState extends State<ModernReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _opacity = curved;
    _slide = Tween<Offset>(
      begin: widget.beginOffset,
      end: Offset.zero,
    ).animate(curved);
    _scale = Tween<double>(
      begin: widget.beginScale,
      end: 1.0,
    ).animate(curved);

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: FadeTransition(
        opacity: _opacity,
        child: SlideTransition(
          position: _slide,
          child: ScaleTransition(
            scale: _scale,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Efek melayang lembut terus-menerus untuk ikon atau kartu hero.
class ModernFloat extends StatefulWidget {
  final Widget child;
  final double offsetY;
  final Duration duration;

  const ModernFloat({
    super.key,
    required this.child,
    this.offsetY = 5.0,
    this.duration = const Duration(milliseconds: 2400),
  });

  @override
  State<ModernFloat> createState() => _ModernFloatState();
}

class _ModernFloatState extends State<ModernFloat> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final dy = (0.5 - _anim.value) * 2 * widget.offsetY;
        return Transform.translate(
          offset: Offset(0, dy),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Efek kilau diagonal halus untuk tombol atau kartu hero modern.
class ModernShimmerOverlay extends StatefulWidget {
  final Widget child;
  final BorderRadius borderRadius;

  const ModernShimmerOverlay({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
  });

  @override
  State<ModernShimmerOverlay> createState() => _ModernShimmerOverlayState();
}

class _ModernShimmerOverlayState extends State<ModernShimmerOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final v = _controller.value;
                  if (v == 0 || v >= 1.0) return const SizedBox.shrink();
                  final alignX = -1.8 + Curves.easeInOut.transform(v) * 3.6;
                  return FractionallySizedBox(
                    widthFactor: 0.45,
                    alignment: Alignment(alignX, 0),
                    child: Transform.rotate(
                      angle: -0.35,
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Color.fromRGBO(255, 255, 255, 0.30),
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
          ),
        ],
      ),
    );
  }
}

/// Transisi halaman halus ala aplikasi modern (fade + slight horizontal slide + subtle scale)
/// dengan RepaintBoundary agar animasi tetap mulus di Web Chrome maupun Android/iOS.
class MemoraPageRoute<T> extends PageRouteBuilder<T> {
  final WidgetBuilder builder;

  MemoraPageRoute({
    required this.builder,
    super.settings,
  }) : super(
          transitionDuration: const Duration(milliseconds: 340),
          reverseTransitionDuration: const Duration(milliseconds: 260),
          pageBuilder: (context, animation, secondaryAnimation) =>
              RepaintBoundary(child: builder(context)),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final enterCurve = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutQuart,
              reverseCurve: Curves.easeInCubic,
            );
            final exitCurve = CurvedAnimation(
              parent: secondaryAnimation,
              curve: Curves.easeOutQuart,
              reverseCurve: Curves.easeInCubic,
            );

            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.08, 0),
                end: Offset.zero,
              ).animate(enterCurve),
              child: FadeTransition(
                opacity: Tween<double>(begin: 0.0, end: 1.0).animate(enterCurve),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.985, end: 1.0).animate(enterCurve),
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset.zero,
                      end: const Offset(-0.04, 0),
                    ).animate(exitCurve),
                    child: child,
                  ),
                ),
              ),
            );
          },
        );
}

/// PageTransitionsBuilder global agar semua rute Navigator di tema Memora terasa halus & konsisten.
class MemoraPageTransitionsBuilder extends PageTransitionsBuilder {
  const MemoraPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enterCurve = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutQuart,
      reverseCurve: Curves.easeInCubic,
    );
    final exitCurve = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutQuart,
      reverseCurve: Curves.easeInCubic,
    );

    return RepaintBoundary(
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.07, 0),
          end: Offset.zero,
        ).animate(enterCurve),
        child: FadeTransition(
          opacity: enterCurve,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(-0.035, 0),
            ).animate(exitCurve),
            child: child,
          ),
        ),
      ),
    );
  }
}
