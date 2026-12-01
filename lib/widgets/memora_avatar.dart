import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/sample_data.dart';
import '../theme/memora_theme.dart';

class MemoraAvatar extends StatelessWidget {
  final String avatarUrl;
  final double radius;
  final double borderWidth;
  final Color borderColor;
  final VoidCallback? onTap;

  const MemoraAvatar({
    super.key,
    required this.avatarUrl,
    this.radius = 40,
    this.borderWidth = 2.5,
    this.borderColor = MemoraTheme.primaryPink,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: _buildImage(),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: content,
      );
    }
    return content;
  }

  Widget _buildImage() {
    final clean = avatarUrl.trim();

    // 0. Cute Kawaii Avatars
    if (clean.startsWith('cute:')) {
      return _buildCuteAvatar(clean.substring(5));
    }

    // 1. Base64 Data URL (from ImagePicker gallery)
    if (clean.startsWith('data:image')) {
      try {
        final commaIdx = clean.indexOf(',');
        final base64Str = commaIdx != -1 ? clean.substring(commaIdx + 1) : clean;
        final bytes = base64Decode(base64Str);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallback(),
        );
      } catch (e) {
        return _buildFallback();
      }
    }

    // 2. Local File Path (from local storage)
    if (clean.startsWith('/') || clean.startsWith('file:') || clean.contains(':\\')) {
      if (!kIsWeb) {
        try {
          final path = clean.replaceFirst('file://', '');
          return Image.file(
            File(path),
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildJokowiFallback(),
          );
        } catch (e) {
          return _buildJokowiFallback();
        }
      } else {
        return _buildJokowiFallback();
      }
    }

    // 3. Network URL
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return Image.network(
        clean,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildJokowiFallback(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            color: MemoraTheme.softPinkBg,
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: MemoraTheme.primaryPink),
              ),
            ),
          );
        },
      );
    }

    // 4. Asset or relative image name
    if (clean.startsWith('assets/') || clean.startsWith('lib/') || clean.endsWith('.jpg') || clean.endsWith('.png') || clean.endsWith('.jpeg')) {
      return Image.asset(
        clean,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildJokowiFallback(),
      );
    }

    return _buildCuteAvatar('sakura');
  }

  Widget _buildCuteAvatar(String key) {
    final Map<String, _CuteAvatarData> cuteMap = {
      'bunny': const _CuteAvatarData('🐰', [Color(0xFFFFD1DC), Color(0xFFFF8FA3)]),
      'kitty': const _CuteAvatarData('🐱', [Color(0xFFFFE5D9), Color(0xFFFFCAD4)]),
      'bear': const _CuteAvatarData('🐻', [Color(0xFFFDE2E4), Color(0xFFE2ECE9)]),
      'panda': const _CuteAvatarData('🐼', [Color(0xFFE0F7EF), Color(0xFFB5EAD7)]),
      'fox': const _CuteAvatarData('🦊', [Color(0xFFFFE0B2), Color(0xFFFFAB91)]),
      'puppy': const _CuteAvatarData('🐶', [Color(0xFFE8DEF8), Color(0xFFD0BCFF)]),
      'chick': const _CuteAvatarData('🐥', [Color(0xFFFFF9C4), Color(0xFFFFE082)]),
      'sakura': const _CuteAvatarData('🌸', [Color(0xFFFFE4E6), Color(0xFFFECDD3)]),
      'heart': const _CuteAvatarData('💖', [Color(0xFFFFD6E0), Color(0xFFFF70A6)]),
    };

    final data = cuteMap[key] ?? const _CuteAvatarData('🌸', [Color(0xFFFFD1DC), Color(0xFFFF8FA3)]);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: data.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          data.emoji,
          style: TextStyle(
            fontSize: radius * 0.95,
          ),
        ),
      ),
    );
  }

  Widget _buildJokowiFallback() {
    return _buildCuteAvatar('sakura');
  }

  Widget _buildFallback() {
    return _buildCuteAvatar('sakura');
  }
}

class _CuteAvatarData {
  final String emoji;
  final List<Color> gradient;

  const _CuteAvatarData(this.emoji, this.gradient);
}
