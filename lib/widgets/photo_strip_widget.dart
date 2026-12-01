import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/sample_data.dart';
import '../models/models.dart';
import '../theme/memora_theme.dart';

class PhotoStripWidget extends StatelessWidget {
  final PhotoBoothTemplate template;
  final List<String> photoUrls;
  final FilterPreset? filter;
  final List<PlacedSticker> stickers;
  final String? customText;
  final bool isInteractive;
  final double scale;
  final VoidCallback? onTap;
  final Function(int index, Offset newPos)? onStickerMoved;
  final Function(int index)? onStickerDeleted;
  final int? selectedStickerIndex;
  final Function(int index)? onStickerSelected;

  const PhotoStripWidget({
    super.key,
    required this.template,
    required this.photoUrls,
    this.filter,
    this.stickers = const [],
    this.customText,
    this.isInteractive = false,
    this.scale = 1.0,
    this.onTap,
    this.onStickerMoved,
    this.onStickerDeleted,
    this.selectedStickerIndex,
    this.onStickerSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Ensure we have at least 4 photo placeholders
    final photos = List<String>.generate(4, (index) {
      if (index < photoUrls.length) return photoUrls[index];
      return '';
    });

    final is2x2 = template.layout == '2x2';

    Widget content = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: template.frameColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: template.accentColor.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: template.accentColor.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      child: Stack(
        children: [
          // Background subtle pattern
          Positioned.fill(
            child: Opacity(
              opacity: 0.08,
              child: CustomPaint(
                painter: _FramePatternPainter(color: template.accentColor),
              ),
            ),
          ),

          // Main Photos Layout
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (is2x2)
                _build2x2Grid(photos)
              else
                _buildStrip4(photos),
              const SizedBox(height: 8),

              // Bottom Branding / Footer
              _buildFooter(),
            ],
          ),

          // Overlaid Draggable Stickers
          for (int i = 0; i < stickers.length; i++)
            Positioned(
              left: stickers[i].position.dx,
              top: stickers[i].position.dy,
              child: GestureDetector(
                onPanUpdate: onStickerMoved != null
                    ? (details) {
                        onStickerMoved!(i, stickers[i].position + details.delta);
                      }
                    : null,
                onTap: onStickerSelected != null
                    ? () => onStickerSelected!(i)
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: selectedStickerIndex == i ? MemoraTheme.primaryPink : Colors.transparent,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: selectedStickerIndex == i ? Colors.white.withValues(alpha: 0.3) : Colors.transparent,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Transform.rotate(
                        angle: stickers[i].rotation,
                        child: Text(
                          stickers[i].sticker.symbol,
                          style: TextStyle(fontSize: stickers[i].size),
                        ),
                      ),
                      if (selectedStickerIndex == i && onStickerDeleted != null)
                        Positioned(
                          top: -8,
                          right: -8,
                          child: GestureDetector(
                            onTap: () => onStickerDeleted!(i),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Colors.redAccent,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 12, color: Colors.white),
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
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }

  Widget _build2x2Grid(List<String> photos) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: AspectRatio(aspectRatio: 0.75, child: _buildPhotoCell(photos[0], 0))),
            const SizedBox(width: 8),
            Expanded(child: AspectRatio(aspectRatio: 0.75, child: _buildPhotoCell(photos[1], 1))),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: AspectRatio(aspectRatio: 0.75, child: _buildPhotoCell(photos[2], 2))),
            const SizedBox(width: 8),
            Expanded(child: AspectRatio(aspectRatio: 0.75, child: _buildPhotoCell(photos[3], 3))),
          ],
        ),
      ],
    );
  }

  Widget _buildStrip4(List<String> photos) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < 4; i++) ...[
          AspectRatio(
            aspectRatio: 1.15,
            child: _buildPhotoCell(photos[i], i),
          ),
          if (i < 3) const SizedBox(height: 7),
        ],
      ],
    );
  }

  Widget _buildSafePhoto(String path, int index) {
    if (path.isEmpty) return _buildPoseGraphic(index);
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        errorBuilder: (_, __, ___) => Image.asset(SampleData.jokowiPhotoUrl, fit: BoxFit.cover, alignment: Alignment.center),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _buildPoseGraphic(index, isLoading: true);
        },
      );
    }
    // Asset image
    return Image.asset(
      path,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      errorBuilder: (_, __, ___) => _buildPoseGraphic(index),
    );
  }

  Widget _buildPhotoCell(String rawUrl, int index) {
    final bool isMirrored = rawUrl.startsWith('mirror:');
    final String url = isMirrored ? rawUrl.substring(7) : rawUrl;

    Widget rawImage;
    if (url.isNotEmpty && url.startsWith('data:')) {
      rawImage = Builder(
        builder: (context) {
          try {
            final base64Part = url.split(',').last;
            final bytes = base64Decode(base64Part);
            return Image.memory(
              bytes,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => _buildPoseGraphic(index),
            );
          } catch (_) {
            return _buildPoseGraphic(index);
          }
        },
      );
    } else if (url.isNotEmpty && (url.startsWith('/') || url.startsWith('file:') || url.contains(':\\'))) {
      if (!kIsWeb) {
        rawImage = Builder(
          builder: (context) {
            try {
              final cleanPath = url.replaceFirst('file://', '');
              return Image.file(
                File(cleanPath),
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder: (_, __, ___) => Image.asset(SampleData.jokowiPhotoUrl, fit: BoxFit.cover, alignment: Alignment.center),
              );
            } catch (_) {
              return Image.asset(SampleData.jokowiPhotoUrl, fit: BoxFit.cover, alignment: Alignment.center);
            }
          },
        );
      } else {
        rawImage = Image.asset(
          SampleData.jokowiPhotoUrl,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          errorBuilder: (_, __, ___) => _buildPoseGraphic(index),
        );
      }
    } else {
      rawImage = _buildSafePhoto(url.isNotEmpty ? url : SampleData.jokowiPhotoUrl, index);
    }

    if (isMirrored) {
      rawImage = Transform.scale(
        scaleX: -1.0,
        alignment: Alignment.center,
        child: rawImage,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          rawImage,

          // Filter overlay if applied
          if (filter != null && filter!.blendOpacity > 0)
            Container(
              color: filter!.tintColor.withValues(alpha: filter!.blendOpacity),
            ),

          if (filter != null && filter!.isMonochrome)
            Container(
              color: Colors.black.withValues(alpha: 0.2),
            ),
        ],
      ),
    );
  }

  Widget _buildPoseGraphic(int index, {bool isLoading = false}) {
    final poseLabels = ['Wink & Smile ✌️', 'Cheek Poke ♡', 'Heart Hands 🫶', 'Shy Laugh ✨'];
    final poseGradients = [
      [const Color(0xFFFFD1DC), const Color(0xFFFF8FA3)],
      [const Color(0xFFC7E0FA), const Color(0xFF7BAAF7)],
      [const Color(0xFFE2DCFF), const Color(0xFFB197FC)],
      [const Color(0xFFFFF0B3), const Color(0xFFFFC078)],
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: poseGradients[index % poseGradients.length],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              index == 0
                  ? Icons.face_rounded
                  : index == 1
                      ? Icons.favorite_rounded
                      : index == 2
                          ? Icons.auto_awesome_rounded
                          : Icons.sentiment_very_satisfied_rounded,
              color: Colors.white,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              poseLabels[index % poseLabels.length],
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Memora',
                style: GoogleFonts.sniglet(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: template.accentColor,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '♡',
                style: TextStyle(
                  fontSize: 14,
                  color: template.accentColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        if (customText != null && customText!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                customText!,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: GoogleFonts.caveat(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: MemoraTheme.textMedium,
                ),
              ),
            ),
          )
        else
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'photo booth moments',
              maxLines: 1,
              style: GoogleFonts.poppins(
                fontSize: 9,
                color: MemoraTheme.textLight,
                letterSpacing: 0.5,
              ),
            ),
          ),
      ],
    );
  }
}

class PlacedSticker {
  final StickerItem sticker;
  final Offset position;
  final double size;
  final double rotation;

  PlacedSticker({
    required this.sticker,
    required this.position,
    this.size = 28,
    this.rotation = 0.0,
  });

  PlacedSticker copyWith({
    StickerItem? sticker,
    Offset? position,
    double? size,
    double? rotation,
  }) {
    return PlacedSticker(
      sticker: sticker ?? this.sticker,
      position: position ?? this.position,
      size: size ?? this.size,
      rotation: rotation ?? this.rotation,
    );
  }
}

class _FramePatternPainter extends CustomPainter {
  final Color color;

  _FramePatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (double x = 10; x < size.width; x += 30) {
      for (double y = 10; y < size.height; y += 30) {
        canvas.drawCircle(Offset(x, y), 2, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
