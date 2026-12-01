import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../services/camera_helper.dart';
import '../theme/memora_theme.dart';
import '../widgets/photo_strip_widget.dart';
import '../widgets/smooth_click.dart';

class SaveShareScreen extends StatefulWidget {
  final PhotoBoothTemplate template;
  final List<String> photos;
  final FilterPreset? filter;
  final List<PlacedSticker> stickers;
  final String? customText;
  final VoidCallback onBack;
  final VoidCallback onHome;
  final VoidCallback onSaveToGallery;
  final VoidCallback? onOpenGallery;

  const SaveShareScreen({
    super.key,
    required this.template,
    required this.photos,
    this.filter,
    this.stickers = const [],
    this.customText,
    required this.onBack,
    required this.onHome,
    required this.onSaveToGallery,
    this.onOpenGallery,
  });

  @override
  State<SaveShareScreen> createState() => _SaveShareScreenState();
}

class _SaveShareScreenState extends State<SaveShareScreen> {
  final GlobalKey _stripKey = GlobalKey();
  bool _isSavingToDevice = false;

  Future<void> _handleSave() async {
    setState(() {
      _isSavingToDevice = true;
    });

    widget.onSaveToGallery();

    String? savedDevicePath;
    try {
      final boundary = _stripKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: 3.0);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData != null) {
          final pngBytes = byteData.buffer.asUint8List();
          final dataUrl = 'data:image/png;base64,${base64Encode(pngBytes)}';
          final filename = 'Memora_Strip_${DateTime.now().millisecondsSinceEpoch}.png';
          savedDevicePath = await CameraHelper.saveImageToDevice(dataUrl, filename);
        }
      }
    } catch (e) {
      debugPrint('Error capturing photo strip boundary: $e');
    }

    if (savedDevicePath == null && widget.photos.isNotEmpty) {
      final filename = 'Memora_Photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      savedDevicePath = await CameraHelper.saveImageToDevice(widget.photos.first, filename);
    }

    if (!mounted) return;

    setState(() {
      _isSavingToDevice = false;
    });

    _showSaveSuccessDialog(context, savedDevicePath);
  }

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
                    onPressed: widget.onBack,
                  ),
                  Text(
                    'Save & Share',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: MemoraTheme.textDark,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.home_rounded, size: 24, color: MemoraTheme.textDark),
                    onPressed: widget.onHome,
                  ),
                ],
              ),
            ),

            // Main Preview of Finished Photo Booth Strip
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                    child: SizedBox(
                      width: 250,
                      child: RepaintBoundary(
                        key: _stripKey,
                        child: PhotoStripWidget(
                          template: widget.template,
                          photoUrls: widget.photos,
                          filter: widget.filter,
                          stickers: widget.stickers,
                          customText: widget.customText,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 10, 28, 24),
              child: Column(
                children: [
                  // Save to Gallery Button
                  SmoothClick(
                    onTap: _isSavingToDevice ? null : _handleSave,
                    child: Container(
                      width: double.infinity,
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
                          _isSavingToDevice
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                )
                              : const Icon(Icons.download_rounded, size: 20, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            _isSavingToDevice ? 'Menyimpan ke Perangkat...' : 'Simpan ke Galeri & HP',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Share Button
                  SmoothClick(
                    onTap: () => _showShareBottomSheet(context),
                    child: Container(
                      width: double.infinity,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: MemoraTheme.borderPink, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.shade50.withValues(alpha: 0.5),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.share_outlined, size: 18, color: MemoraTheme.textDark),
                          const SizedBox(width: 8),
                          Text(
                            'Share ke Sosmed',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: MemoraTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Print Photo Strip (Physical / PDF)
                  SmoothClick(
                    onTap: () {
                      CameraHelper.printPage();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Membuka dialog cetak photo booth... 🖨️ ♡'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: MemoraTheme.borderPink, width: 1.2),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.print_rounded, size: 18, color: MemoraTheme.primaryDarkPink),
                          const SizedBox(width: 8),
                          Text(
                            'Print Photo Strip',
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSaveSuccessDialog(BuildContext context, String? savedDevicePath) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: MemoraTheme.softPinkBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: MemoraTheme.primaryPink, size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              'Tersimpan ke HP & Galeri! ♡',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: MemoraTheme.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Foto booth strip Memora milikmu berhasil disimpan langsung ke galeri perangkat HP dan galeri aplikasi.',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 13,
                color: MemoraTheme.textMedium,
              ),
            ),
            if (savedDevicePath != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: MemoraTheme.softPinkBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: MemoraTheme.borderPink),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.folder_open_rounded, size: 16, color: MemoraTheme.primaryDarkPink),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tersimpan di: $savedDevicePath',
                        style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.bold, color: MemoraTheme.textDark),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  if (widget.onOpenGallery != null) {
                    widget.onOpenGallery!();
                  } else {
                    widget.onHome();
                  }
                },
                icon: const Icon(Icons.photo_library_rounded, size: 18),
                label: const Text('Buka Galeri Memora ♡'),
                style: FilledButton.styleFrom(
                  backgroundColor: MemoraTheme.primaryPink,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onHome();
                },
                child: const Text('Kembali ke Beranda'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showShareBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bagikan ke Media Sosial',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: MemoraTheme.textDark,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSocialIcon(
                  'Instagram',
                  Icons.camera_alt_outlined,
                  const Color(0xFFE1306C),
                  () {
                    Navigator.pop(ctx);
                    Clipboard.setData(const ClipboardData(
                      text: 'Lihat foto booth lucu ku di Memora Photo Booth! 📸 ♡ #MemoraPhotoBooth',
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Teks caption tersalin! Buka Instagram untuk membagikan ♡')),
                    );
                  },
                ),
                _buildSocialIcon(
                  'WhatsApp',
                  Icons.chat_bubble_outline_rounded,
                  const Color(0xFF25D366),
                  () {
                    Navigator.pop(ctx);
                    Clipboard.setData(const ClipboardData(
                      text: 'Hai! Ini hasil foto booth Memora kita: https://memora.photobooth/booth 🌸 ♡',
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tautan foto tersalin! Siap dikirim ke WhatsApp ♡')),
                    );
                  },
                ),
                _buildSocialIcon(
                  'TikTok',
                  Icons.music_note_rounded,
                  Colors.black87,
                  () {
                    Navigator.pop(ctx);
                    Clipboard.setData(const ClipboardData(
                      text: 'Korean Life Four Cuts Photo Booth with Memora 📸✨ #PhotoBooth #LifeFourCuts',
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tagar TikTok tersalin! ♡')),
                    );
                  },
                ),
                _buildSocialIcon(
                  'Salin Link',
                  Icons.link_rounded,
                  MemoraTheme.primaryDarkPink,
                  () {
                    Navigator.pop(ctx);
                    Clipboard.setData(ClipboardData(
                      text: 'https://memora.photobooth/gallery/${DateTime.now().millisecondsSinceEpoch}',
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tautan tersalin ke papan klip! 📋 ♡')),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialIcon(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: MemoraTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
