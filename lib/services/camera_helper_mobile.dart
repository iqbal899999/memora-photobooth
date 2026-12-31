// Mobile implementation using official camera and image_picker plugins
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PlatformCameraView extends StatefulWidget {
  final String viewId;

  const PlatformCameraView({super.key, required this.viewId});

  @override
  State<PlatformCameraView> createState() => _PlatformCameraViewState();
}

class _PlatformCameraViewState extends State<PlatformCameraView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = CameraHelper.controller;

    // Only pause camera hardware when the app is actually hidden/paused in background
    // (DO NOT stop on inactive, e.g. screenshot, notification shade, volume bar, or dialog popups)
    if (state == AppLifecycleState.paused) {
      if (cameraController != null && cameraController.value.isInitialized) {
        CameraHelper.stopCamera();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (CameraHelper.controller == null || !CameraHelper.controller!.value.isInitialized) {
        CameraHelper.initCamera(front: CameraHelper.isFrontCamera).then((_) {
          if (mounted) setState(() {});
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = CameraHelper.controller;
    if (controller == null || !controller.value.isInitialized) {
      return GestureDetector(
        onTap: () async {
          await CameraHelper.initCamera(front: CameraHelper.isFrontCamera);
          if (mounted) setState(() {});
        },
        child: Container(
          color: const Color(0xFF1E1E24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Color(0xFFFF5D8F),
                    strokeWidth: 2.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Kamera aktif • Ketuk jika perlu segarkan',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return ClipRect(
          child: SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller.value.previewSize?.height ?? constraints.maxWidth,
                height: controller.value.previewSize?.width ?? constraints.maxHeight,
                child: RepaintBoundary(
                  child: CameraPreview(controller),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class CameraHelper {
  static const String viewTypeId = 'memora-mobile-camera-view';
  static CameraController? controller;
  static List<CameraDescription>? _availableCameras;
  static bool _isFrontCamera = true;
  static bool get isFrontCamera => _isFrontCamera;
  static final ImagePicker _imagePicker = ImagePicker();

  static bool get isWebCameraSupported => false;
  static bool get isCameraRunning => controller != null && controller!.value.isInitialized;
  static bool get mirrorFrontViewfinder => true;

  static Future<bool> initCamera({bool front = true}) async {
    _isFrontCamera = front;
    try {
      // 1. Cleanly stop and dispose previous controller first
      if (controller != null) {
        final old = controller;
        controller = null;
        try {
          await old?.dispose();
        } catch (e) {
          debugPrint('Error disposing old controller: $e');
        }
        // Give Android camera hardware HAL brief cooldown to detach safely
        await Future.delayed(const Duration(milliseconds: 180));
      }

      // 2. Discover available cameras
      try {
        _availableCameras = await availableCameras();
      } catch (e) {
        debugPrint('Error getting available cameras: $e');
      }

      if (_availableCameras == null || _availableCameras!.isEmpty) {
        debugPrint('No available cameras found on device');
        return false;
      }

      // 3. Find matching camera
      final targetDirection = front ? CameraLensDirection.front : CameraLensDirection.back;
      CameraDescription? chosenCamera;

      for (final cam in _availableCameras!) {
        if (cam.lensDirection == targetDirection) {
          chosenCamera = cam;
          break;
        }
      }

      // Fallback if specific direction not found
      chosenCamera ??= _availableCameras!.first;

      // 4. Instantiate new CameraController
      final newController = CameraController(
        chosenCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await newController.initialize();
      controller = newController;
      return true;
    } catch (e) {
      debugPrint('CameraHelper mobile init error: $e');
      controller = null;
      return false;
    }
  }

  static Future<String?> capturePhoto({bool mirror = false}) async {
    if (controller == null || !controller!.value.isInitialized) {
      return null;
    }

    try {
      final XFile xfile = await controller!.takePicture();
      final bytes = await xfile.readAsBytes();
      final base64String = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      return mirror ? 'mirror:$base64String' : base64String;
    } catch (e) {
      debugPrint('CameraHelper mobile capture error: $e');
      return null;
    }
  }

  static Future<String?> pickLocalImage() async {
    try {
      final XFile? xfile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 90,
      );
      if (xfile == null) return null;
      final bytes = await xfile.readAsBytes();
      return 'data:image/jpeg;base64,${base64Encode(bytes)}';
    } catch (e) {
      debugPrint('CameraHelper mobile pickLocalImage error: $e');
      return null;
    }
  }

  static Future<List<String>> pickMultipleImages() async {
    try {
      final List<XFile> xfiles = await _imagePicker.pickMultiImage(
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 90,
      );
      final List<String> results = [];
      for (final xfile in xfiles) {
        final bytes = await xfile.readAsBytes();
        results.add('data:image/jpeg;base64,${base64Encode(bytes)}');
        if (results.length >= 4) break;
      }
      return results;
    } catch (e) {
      debugPrint('CameraHelper mobile pickMultipleImages error: $e');
      return [];
    }
  }

  static Future<void> setFlashMode(bool on) async {
    try {
      if (controller != null && controller!.value.isInitialized) {
        // FlashMode.off when off. When on, prepare FlashMode.always for rear camera snap.
        // DO NOT set FlashMode.torch while idle, so the flashlight never stays on continuously!
        await controller!.setFlashMode(on ? FlashMode.always : FlashMode.off);
      }
    } catch (e) {
      debugPrint('CameraHelper setFlashMode error: $e');
    }
  }

  /// Triggers realistic flash burst specifically during picture snapping (pas jepret)
  static Future<void> flashDuringSnap({required bool isFront, required bool isFlashOn}) async {
    if (!isFlashOn || isFront || controller == null || !controller!.value.isInitialized) {
      return;
    }
    try {
      await controller!.setFlashMode(FlashMode.torch);
    } catch (_) {
      try {
        await controller!.setFlashMode(FlashMode.always);
      } catch (_) {}
    }
  }

  /// Turns off flash immediately after picture snapping finishes
  static Future<void> turnOffSnapFlash() async {
    try {
      if (controller != null && controller!.value.isInitialized) {
        await controller!.setFlashMode(FlashMode.off);
      }
    } catch (_) {}
  }

  static void ensurePlaying() {
    try {
      if (controller != null && controller!.value.isInitialized && !controller!.value.isStreamingImages) {
        // Active
      }
    } catch (_) {}
  }

  static void stopCamera() {
    try {
      if (controller != null) {
        final c = controller;
        controller = null;
        c?.dispose();
      }
    } catch (e) {
      debugPrint('CameraHelper mobile stopCamera error: $e');
    }
  }

  static void printPage() {
    // No-op for physical mobile devices
  }

  static void downloadImage(String dataUrl, String filename) {
    saveImageToDevice(dataUrl, filename);
  }

  static Future<String?> saveImageToDevice(String base64OrPath, String filename) async {
    try {
      Uint8List bytes;
      if (base64OrPath.startsWith('mirror:')) {
        base64OrPath = base64OrPath.substring(7);
      }

      if (base64OrPath.startsWith('data:')) {
        final base64Part = base64OrPath.split(',').last;
        bytes = base64Decode(base64Part);
      } else if (base64OrPath.startsWith('http')) {
        return null;
      } else {
        final cleanPath = base64OrPath.replaceFirst('file://', '');
        final file = File(cleanPath);
        if (!file.existsSync()) return null;
        bytes = await file.readAsBytes();
      }

      // Try public Android folders: Pictures/Memora and DCIM/Memora
      final targetDirs = [
        '/storage/emulated/0/Pictures/Memora',
        '/storage/emulated/0/DCIM/Memora',
      ];

      for (final dirPath in targetDirs) {
        try {
          final dir = Directory(dirPath);
          if (!dir.existsSync()) {
            dir.createSync(recursive: true);
          }
          final fullPath = '$dirPath/$filename';
          final targetFile = File(fullPath);
          await targetFile.writeAsBytes(bytes);
          debugPrint('Successfully saved image to device storage: $fullPath');
          return fullPath;
        } catch (e) {
          debugPrint('Failed to save to $dirPath: $e');
        }
      }

      // Fallback: App documents directory
      final appDocDir = await getApplicationDocumentsDirectory();
      final fullPath = '${appDocDir.path}/$filename';
      final targetFile = File(fullPath);
      await targetFile.writeAsBytes(bytes);
      debugPrint('Saved to app documents: $fullPath');
      return fullPath;
    } catch (e) {
      debugPrint('Error in saveImageToDevice: $e');
      return null;
    }
  }
}
