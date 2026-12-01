// Stub for non-web platforms
import 'package:flutter/material.dart';

class PlatformCameraView extends StatelessWidget {
  final String viewId;

  const PlatformCameraView({super.key, required this.viewId});

  @override
  Widget build(BuildContext context) {
    return const SizedBox();
  }
}

class CameraHelper {
  static const String viewTypeId = 'memora-webcam-video-view';
  static bool get isWebCameraSupported => false;
  static bool get isCameraRunning => false;
  static bool get isFrontCamera => true;
  static bool get mirrorFrontViewfinder => false;
  static Future<bool> initCamera({bool front = true}) async => false;
  static Future<String?> capturePhoto({bool mirror = false}) async => null;
  static Future<String?> pickLocalImage() async => null;
  static Future<List<String>> pickMultipleImages() async => [];
  static Future<void> setFlashMode(bool on) async {}
  static Future<void> flashDuringSnap({required bool isFront, required bool isFlashOn}) async {}
  static Future<void> turnOffSnapFlash() async {}
  static void ensurePlaying() {}
  static void stopCamera() {}
  static void printPage() {}
  static void downloadImage(String dataUrl, String filename) {}
  static Future<String?> saveImageToDevice(String dataUrl, String filename) async => null;
}
