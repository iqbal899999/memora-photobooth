import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/sample_data.dart';
import '../models/models.dart';
import '../services/camera_helper.dart';
import '../theme/memora_theme.dart';
import '../widgets/modern_animations.dart';
import 'camera_settings_screen.dart';

class CameraScreen extends StatefulWidget {
  final PhotoBoothTemplate template;
  final Function(List<String>) onPhotosCaptured;
  final VoidCallback onClose;
  final VoidCallback onOpenGallery;

  const CameraScreen({
    super.key,
    required this.template,
    required this.onPhotosCaptured,
    required this.onClose,
    required this.onOpenGallery,
  });

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  bool _isFlashOn = false;
  bool _isFrontCamera = true;
  bool _isMirrorMode = true; // Mirror front camera view like a selfie mirror
  int _currentShotIndex = 0; // 0..3
  final List<String> _capturedPhotos = [];
  bool _isCountingDown = false;
  int _countdownDuration = 3; // 0, 3, 5, 10
  int _countdownNumber = 3;
  bool _showFlash = false;
  Timer? _countdownTimer;

  // Settings State
  bool _showGridLines = false;
  bool _shutterSound = true;
  bool _hapticFeedback = true;
  bool _saveOriginalPhotos = true;
  String _resolution = 'High (1080p)';

  // Real Camera State
  bool _isCameraInitializing = true;
  bool _isRealCameraActive = false;
  bool _usePresetStudio = false;

  final List<String> _poseHints = [
    'Pose 1: Smile & Peace ✌️',
    'Pose 2: Cheek Heart',
    'Pose 3: Hand on Chin ✨',
    'Pose 4: Wink & Laugh 🌸',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initDeviceCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!mounted) return;
      if (!CameraHelper.isCameraRunning) {
        _initDeviceCamera();
      } else {
        setState(() {
          _isRealCameraActive = true;
          _isCameraInitializing = false;
        });
        CameraHelper.ensurePlaying();
      }
    }
  }

  Future<void> _initDeviceCamera() async {
    setState(() {
      _isCameraInitializing = true;
    });

    bool success = false;
    try {
      success = await CameraHelper.initCamera(front: _isFrontCamera)
          .timeout(const Duration(seconds: 8), onTimeout: () => false);
    } catch (e) {
      debugPrint('CameraHelper.initCamera error: $e');
      success = false;
    }

    if (!mounted) return;

    setState(() {
      _isCameraInitializing = false;
      _isRealCameraActive = success;
      _usePresetStudio = !success;
    });

    CameraHelper.ensurePlaying();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    CameraHelper.stopCamera();
    super.dispose();
  }

  Future<void> _flipCamera() async {
    if (_isCameraInitializing) return;

    setState(() {
      _isFrontCamera = !_isFrontCamera;
      _isCameraInitializing = true;
    });

    await Future.delayed(const Duration(milliseconds: 160));
    if (mounted) {
      await _initDeviceCamera();
    }
  }

  void _startCaptureSequence() {
    if (_isCountingDown) return;

    if (_countdownDuration <= 0) {
      _takeShot();
      return;
    }

    setState(() {
      _isCountingDown = true;
      _countdownNumber = _countdownDuration;
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownNumber > 1) {
        setState(() {
          _countdownNumber--;
        });
      } else {
        timer.cancel();
        _takeShot();
      }
    });
  }

  Future<void> _takeShot() async {
    setState(() {
      _isCountingDown = false;
      // Front camera: only show screen flash if flash is enabled
      _showFlash = _isFlashOn && _isFrontCamera;
    });

    // Front screen flash bursts brightly for 240ms then turns off smoothly
    if (_showFlash) {
      Future.delayed(const Duration(milliseconds: 240), () {
        if (mounted) setState(() => _showFlash = false);
      });
    }

    // Rear camera: trigger realistic flash burst during snap (pas jepret)
    if (_isFlashOn && !_isFrontCamera) {
      await CameraHelper.flashDuringSnap(isFront: false, isFlashOn: true);
    }

    String? captured;
    final bool shouldMirror = _isFrontCamera && _isMirrorMode;

    if (_isRealCameraActive && !_usePresetStudio) {
      try {
        captured = await CameraHelper.capturePhoto(mirror: shouldMirror)
            .timeout(const Duration(seconds: 6), onTimeout: () => null);
      } catch (e) {
        debugPrint('CameraHelper.capturePhoto error: $e');
      }
    }

    // Turn off rear flash immediately after picture snap
    if (!_isFrontCamera) {
      await CameraHelper.turnOffSnapFlash();
    }

    if (captured == null || captured.isEmpty) {
      if (_capturedPhotos.isNotEmpty) {
        // Reuse the user's latest shot if camera timed out for a split second
        captured = _capturedPhotos.last;
      } else {
        final pool = _isFrontCamera ? SampleData.mockPortraits : SampleData.defaultBoothPoses;
        final raw = pool[_currentShotIndex % pool.length];
        captured = shouldMirror ? 'mirror:$raw' : raw;
      }
    } else if (shouldMirror && !captured.startsWith('mirror:')) {
      captured = 'mirror:$captured';
    }

    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;

    setState(() {
      _showFlash = false;
      _capturedPhotos.add(captured!);
      _currentShotIndex++;
    });

    // Pastikan live kamera langsung aktif dan tidak stuck di frame lama
    CameraHelper.ensurePlaying();

    if (_currentShotIndex >= 4) {
      await Future.delayed(const Duration(milliseconds: 400));
      if (mounted) {
        widget.onPhotosCaptured(_capturedPhotos);
      }
    }
  }

  void _retakeLastShot() {
    if (_capturedPhotos.isNotEmpty) {
      setState(() {
        _capturedPhotos.removeLast();
        _currentShotIndex = _capturedPhotos.length;
      });
      CameraHelper.ensurePlaying();
    }
  }

  Future<void> _uploadCustomPhoto() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: MemoraTheme.primaryLightPink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.photo_library_rounded, color: MemoraTheme.primaryPink, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Unggah dari Galeri HP',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: MemoraTheme.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Pilih foto favoritmu dari memori HP untuk langsung masuk ke template photo booth.',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  color: MemoraTheme.textMedium,
                ),
              ),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MemoraTheme.primaryLightPink,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.collections_rounded, color: MemoraTheme.primaryPink, size: 22),
                ),
                title: Text(
                  'Pilih 1 s/d 4 Foto Sekaligus',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                subtitle: Text(
                  'Bisa pilih beberapa foto sekaligus dari galeri',
                  style: GoogleFonts.nunito(fontSize: 12),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () async {
                  Navigator.pop(ctx);
                  final photos = await CameraHelper.pickMultipleImages();
                  if (photos.isNotEmpty && mounted) {
                    setState(() {
                      for (final p in photos) {
                        if (_capturedPhotos.length < 4) {
                          _capturedPhotos.add(p);
                        }
                      }
                      _currentShotIndex = _capturedPhotos.length;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${photos.length} foto berhasil diunggah! 📸'),
                        duration: const Duration(seconds: 2),
                      ),
                    );

                    if (_currentShotIndex >= 4) {
                      await Future.delayed(const Duration(milliseconds: 300));
                      if (mounted) {
                        widget.onPhotosCaptured(_capturedPhotos);
                      }
                    }
                  }
                },
              ),
              const Divider(height: 20),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F0FE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.add_photo_alternate_rounded, color: Color(0xFF4285F4), size: 22),
                ),
                title: Text(
                  'Pilih 1 Foto Saja',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                subtitle: Text(
                  'Mengisi 1 pose urutan ke-${_currentShotIndex + 1}',
                  style: GoogleFonts.nunito(fontSize: 12),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () async {
                  Navigator.pop(ctx);
                  final dataUrl = await CameraHelper.pickLocalImage();
                  if (dataUrl != null && mounted) {
                    setState(() {
                      _capturedPhotos.add(dataUrl);
                      _currentShotIndex++;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Foto ke-$_currentShotIndex berhasil diunggah! 📸'),
                        duration: const Duration(seconds: 2),
                      ),
                    );

                    if (_currentShotIndex >= 4) {
                      await Future.delayed(const Duration(milliseconds: 300));
                      if (mounted) {
                        widget.onPhotosCaptured(_capturedPhotos);
                      }
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _undoLastShot() {
    if (_capturedPhotos.isEmpty) return;
    setState(() {
      _capturedPhotos.removeLast();
      _currentShotIndex = _capturedPhotos.length;
      _isCountingDown = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Top Bar: Close (X), Flash (⚡), Mode switcher, Settings (⚙️)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white, size: 26),
                        onPressed: widget.onClose,
                      ),
                      // Mode Selector Pill (Real Camera vs Studio Poser)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _usePresetStudio = !_usePresetStudio;
                            if (!_usePresetStudio && !_isRealCameraActive) {
                              _initDeviceCamera();
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: _usePresetStudio ? Colors.orange.shade800 : MemoraTheme.primaryDarkPink,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _usePresetStudio ? Icons.auto_awesome_rounded : Icons.videocam_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _usePresetStudio ? 'Studio Poses' : 'Live Camera',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            tooltip: _isMirrorMode ? 'Mode Cermin (Mirror): Aktif' : 'Mode Cermin: Nonaktif',
                            icon: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: _isMirrorMode ? MemoraTheme.primaryPink.withValues(alpha: 0.3) : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.flip_rounded,
                                color: _isMirrorMode ? MemoraTheme.primaryPink : Colors.white70,
                                size: 22,
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _isMirrorMode = !_isMirrorMode;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(_isMirrorMode
                                      ? 'Mode Cermin (Mirror) Aktif 🪞'
                                      : 'Mode Normal (Tanpa Cermin)'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            tooltip: _isFlashOn ? 'Flash Aktif' : 'Flash Nonaktif',
                            icon: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: _isFlashOn ? Colors.amber.withValues(alpha: 0.3) : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: _isFlashOn ? Border.all(color: Colors.amber, width: 1.5) : null,
                              ),
                              child: Icon(
                                _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                                color: _isFlashOn ? Colors.amber : Colors.white,
                                size: 22,
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _isFlashOn = !_isFlashOn;
                              });
                              CameraHelper.setFlashMode(_isFlashOn);
                              ScaffoldMessenger.of(context).clearSnackBars();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(
                                        _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _isFlashOn
                                              ? (_isFrontCamera
                                                  ? '⚡ Flash Layar Depan Aktif (Menyala saat jepret)'
                                                  : '⚡ Flash Kamera Belakang Aktif (Menyala saat jepret)')
                                              : 'Flash Dinonaktifkan',
                                          style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: _isFlashOn ? MemoraTheme.primaryDarkPink : Colors.grey.shade800,
                                  duration: const Duration(seconds: 1),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.settings_outlined, color: Colors.white, size: 24),
                            onPressed: _openSettingsScreen,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Shot progress pills & Pose Hint
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(4, (index) {
                          final isDone = index < _capturedPhotos.length;
                          final isCurrent = index == _capturedPhotos.length;
                          return Container(
                            width: 18,
                            height: 6,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: isDone
                                  ? MemoraTheme.primaryPink
                                  : isCurrent
                                      ? Colors.white
                                      : Colors.white24,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _currentShotIndex < 4
                              ? _poseHints[_currentShotIndex]
                              : 'Siap Diedit!',
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                      if (_capturedPhotos.isNotEmpty)
                        InkWell(
                          onTap: _retakeLastShot,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.undo_rounded, size: 12, color: Colors.white),
                                const SizedBox(width: 4),
                                Text(
                                  'Ulangi',
                                  style: GoogleFonts.poppins(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Center Viewfinder: 2x2 Photo Booth Grid
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 3 / 4,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E24),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24, width: 2),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            children: [
                              // 2x2 Grid Viewfinder
                              Column(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(child: _buildCellViewfinder(0)),
                                        const VerticalDivider(color: Colors.white24, width: 2),
                                        Expanded(child: _buildCellViewfinder(1)),
                                      ],
                                    ),
                                  ),
                                  const Divider(color: Colors.white24, height: 2),
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(child: _buildCellViewfinder(2)),
                                        const VerticalDivider(color: Colors.white24, width: 2),
                                        Expanded(child: _buildCellViewfinder(3)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              // Countdown Overlay
                              if (_isCountingDown)
                                Container(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '$_countdownNumber',
                                          style: GoogleFonts.poppins(
                                            fontSize: 72,
                                            fontWeight: FontWeight.bold,
                                            color: MemoraTheme.primaryPink,
                                            shadows: [
                                              const Shadow(
                                                color: Colors.white,
                                                blurRadius: 20,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          'Pose for Shot ${_currentShotIndex + 1}/4! 📸',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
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

                const SizedBox(height: 14),

                // Quick Action Bar: Retake/Undo, Upload Photo
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_capturedPhotos.isNotEmpty)
                        TextButton.icon(
                          onPressed: _undoLastShot,
                          icon: const Icon(Icons.undo_rounded, size: 16, color: Colors.white70),
                          label: Text(
                            'Ulangi Foto Terakhir',
                            style: GoogleFonts.nunito(fontSize: 12, color: Colors.white70),
                          ),
                        ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _uploadCustomPhoto,
                        icon: const Icon(Icons.upload_file_rounded, size: 16, color: MemoraTheme.primaryPink),
                        label: Text(
                          'Upload Foto',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: MemoraTheme.primaryPink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Bottom Controls: Gallery thumbnail, Shutter, Flip Camera
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Gallery shortcut
                      GestureDetector(
                        onTap: widget.onOpenGallery,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white30),
                          ),
                          child: const Icon(Icons.photo_library_outlined, color: Colors.white, size: 22),
                        ),
                      ),

                      // Large Pink Shutter Button
                      GestureDetector(
                        onTap: _currentShotIndex >= 4
                            ? () => widget.onPhotosCaptured(_capturedPhotos)
                            : _startCaptureSequence,
                        child: Container(
                          width: 80,
                          height: 80,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3.5),
                          ),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: MemoraTheme.primaryPink,
                            ),
                            child: Center(
                              child: _isCountingDown
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 3,
                                      ),
                                    )
                                  : Icon(
                                      _currentShotIndex >= 4
                                          ? Icons.check_rounded
                                          : Icons.camera_alt_rounded,
                                      color: Colors.white,
                                      size: 32,
                                    ),
                            ),
                          ),
                        ),
                      ),

                      // Flip Camera Toggle
                      GestureDetector(
                        onTap: _flipCamera,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white30),
                          ),
                          child: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white, size: 22),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Flash screen effect
          if (_showFlash)
            Positioned.fill(
              child: Container(color: Colors.white),
            ),
        ],
      ),
    );
  }

  Widget _buildCellViewfinder(int index) {
    final isShotCaptured = index < _capturedPhotos.length;
    final isCurrentlyActive = index == _capturedPhotos.length;

    if (isShotCaptured) {
      final img = _capturedPhotos[index];
      return Stack(
        fit: StackFit.expand,
        children: [
          _renderShotImage(img, index),
          Positioned(
            bottom: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: MemoraTheme.primaryPink,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, size: 12, color: Colors.white),
            ),
          ),
        ],
      );
    }

    if (isCurrentlyActive) {
      // If Real Live Camera is active and not preset mode
      if (_isRealCameraActive && !_usePresetStudio) {
        return Stack(
          fit: StackFit.expand,
          children: [
            // Mirrored view if front camera and mirror mode is active (hardware accelerated)
            if (_isFrontCamera && _isMirrorMode)
              RepaintBoundary(
                child: Transform.scale(
                  scaleX: -1.0,
                  alignment: Alignment.center,
                  child: PlatformCameraView(
                    key: ValueKey('cam_${_isFrontCamera}_cell_${index}_mirror'),
                    viewId: CameraHelper.viewTypeId,
                  ),
                ),
              )
            else
              RepaintBoundary(
                child: PlatformCameraView(
                  key: ValueKey('cam_${_isFrontCamera}_cell_${index}_normal'),
                  viewId: CameraHelper.viewTypeId,
                ),
              ),

            // Live Camera border badge
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: MemoraTheme.primaryPink, width: 2.5),
              ),
            ),
            Positioned(
              top: 6,
              left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'LIVE CAM',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }

      // Studio Presets Mode or Camera Initializing
      if (_isCameraInitializing) {
        return Container(
          color: Colors.black45,
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(color: MemoraTheme.primaryPink, strokeWidth: 2.5),
            ),
          ),
        );
      }

      final pool = _isFrontCamera ? SampleData.mockPortraits : SampleData.defaultBoothPoses;
      final liveImg = pool[index % pool.length];
      return Stack(
        fit: StackFit.expand,
        children: [
          Transform.scale(
            scaleX: _isMirrorMode ? -1.0 : 1.0,
            alignment: Alignment.center,
            child: Image.network(
              liveImg,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildFallbackShot(index),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: MemoraTheme.primaryPink, width: 2.5),
            ),
          ),
          Positioned(
            top: 6,
            left: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: MemoraTheme.primaryPink,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'STUDIO',
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Container(
      color: Colors.black26,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.crop_original_rounded, color: Colors.white24, size: 26),
            const SizedBox(height: 4),
            Text(
              'Shot ${index + 1}',
              style: GoogleFonts.poppins(fontSize: 11, color: Colors.white38),
            ),
          ],
        ),
      ),
    );
  }

  Widget _renderShotImage(String img, int index) {
    final bool isMirrored = img.startsWith('mirror:');
    final cleanImg = isMirrored ? img.substring(7) : img;

    Widget imageWidget;
    if (cleanImg.startsWith('data:')) {
      try {
        final base64Part = cleanImg.split(',').last;
        final bytes = base64Decode(base64Part);
        imageWidget = Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackShot(index),
        );
      } catch (_) {
        imageWidget = _buildFallbackShot(index);
      }
    } else if (cleanImg.startsWith('/') || cleanImg.startsWith('file:') || cleanImg.contains(':\\')) {
      try {
        final cleanPath = cleanImg.replaceFirst('file://', '');
        imageWidget = Image.file(
          File(cleanPath),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackShot(index),
        );
      } catch (_) {
        imageWidget = _buildFallbackShot(index);
      }
    } else {
      imageWidget = Image.network(
        cleanImg,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildFallbackShot(index),
      );
    }

    if (isMirrored) {
      return Transform.scale(
        scaleX: -1.0,
        alignment: Alignment.center,
        child: imageWidget,
      );
    }
    return imageWidget;
  }

  Widget _buildFallbackShot(int index) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            MemoraTheme.primaryLightPink,
            MemoraTheme.primaryPink,
          ],
        ),
      ),
      child: const Center(
        child: Icon(Icons.person, color: Colors.white, size: 36),
      ),
    );
  }

  Future<void> _openSettingsScreen() async {
    final currentSettings = CameraSettingsData(
      countdownDuration: _countdownDuration,
      isFrontCamera: _isFrontCamera,
      isMirrorMode: _isMirrorMode,
      showGridLines: _showGridLines,
      shutterSound: _shutterSound,
      hapticFeedback: _hapticFeedback,
      saveOriginalPhotos: _saveOriginalPhotos,
      resolution: _resolution,
    );

    final updated = await Navigator.push<CameraSettingsData>(
      context,
      MemoraPageRoute<CameraSettingsData>(
        builder: (ctx) => CameraSettingsScreen(initialSettings: currentSettings),
      ),
    );

    if (updated != null && mounted) {
      setState(() {
        _countdownDuration = updated.countdownDuration;
        _isMirrorMode = updated.isMirrorMode;
        _showGridLines = updated.showGridLines;
        _shutterSound = updated.shutterSound;
        _hapticFeedback = updated.hapticFeedback;
        _saveOriginalPhotos = updated.saveOriginalPhotos;
        _resolution = updated.resolution;
      });

      if (_isFrontCamera != updated.isFrontCamera) {
        _flipCamera();
      }
    }
  }
}
