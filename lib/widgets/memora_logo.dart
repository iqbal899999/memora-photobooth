import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/memora_theme.dart';

class MemoraLogo extends StatelessWidget {
  final double size;
  final double? width;
  final double? height;
  final bool showText;
  final bool showTagline;
  final Color? color;
  final Color? textColor;

  const MemoraLogo({
    super.key,
    this.size = 80,
    this.width,
    this.height,
    this.showText = true,
    this.showTagline = true,
    this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final logoWidth = width ?? (showText ? size * 1.83 : size);
    final logoHeight = height ?? size;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: logoWidth,
          height: logoHeight,
          child: Image.asset(
            'assets/images/memora_logo_transparent.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.camera_alt_rounded,
                size: size * 0.7,
                color: color ?? MemoraTheme.primaryPink,
              );
            },
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 10),
          Text(
            'Small moments,\nbig memories ♡',
            textAlign: TextAlign.center,
            style: GoogleFonts.caveat(
              fontSize: (size * 0.22).clamp(16.0, 24.0),
              fontWeight: FontWeight.w600,
              color: textColor ?? MemoraTheme.textMedium,
              height: 1.15,
            ),
          ),
        ],
      ],
    );
  }
}
