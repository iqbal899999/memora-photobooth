// Web implementation using HTML5 getUserMedia and VideoElement
// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use, prefer_conditional_assignment

import 'dart:async';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';

class PlatformCameraView extends StatelessWidget {
  final String viewId;

  const PlatformCameraView({super.key, required this.viewId});

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: viewId);
  }
}

class CameraHelper {
  static html.VideoElement? _videoElement;
  static html.MediaStream? _mediaStream;
  static const String viewTypeId = 'memora-webcam-video-view';
  static bool _isRegistered = false;

  static bool _isFrontCamera = true;

  static bool get isWebCameraSupported => html.window.navigator.mediaDevices != null;
  static bool get isCameraRunning => _mediaStream != null && _mediaStream!.active == true;
  static bool get isFrontCamera => _isFrontCamera;
  static bool get mirrorFrontViewfinder => true;

  static void _ensureRegistered() {
    if (!_isRegistered) {
      ui_web.platformViewRegistry.registerViewFactory(viewTypeId, (int viewId) {
        if (_videoElement == null) {
          _videoElement = html.VideoElement()
            ..autoplay = true
            ..muted = true
            ..style.width = '100%'
            ..style.height = '100%'
            ..style.objectFit = 'cover'
            ..setAttribute('playsinline', 'true');
        }
        return _videoElement!;
      });
      _isRegistered = true;
    }
  }

  static Future<bool> initCamera({bool front = true}) async {
    _isFrontCamera = front;
    _ensureRegistered();
    if (_videoElement == null) {
      _videoElement = html.VideoElement()
        ..autoplay = true
        ..muted = true
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = 'cover'
        ..setAttribute('playsinline', 'true');
    }

    try {
      stopCamera();

      final mediaDevices = html.window.navigator.mediaDevices;
      if (mediaDevices == null) return false;

      final constraints = {
        'video': {
          'facingMode': front ? 'user' : 'environment',
          'width': {'ideal': 1280},
          'height': {'ideal': 720},
        },
        'audio': false,
      };

      _mediaStream = await mediaDevices.getUserMedia(constraints);
      _videoElement!.srcObject = _mediaStream;
      _videoElement!.setAttribute('autoplay', 'true');
      _videoElement!.setAttribute('muted', 'true');
      _videoElement!.setAttribute('playsinline', 'true');

      // Hindari browser mem-pause video saat terjadi re-parenting DOM antar cell
      _videoElement!.onPause.listen((_) {
        if (_mediaStream != null && _mediaStream!.active == true) {
          _videoElement?.play().catchError((_) {});
        }
      });

      await _videoElement!.play().catchError((_) {});
      return true;
    } catch (e) {
      // Permission denied or camera not found
      return false;
    }
  }

  static Future<String?> capturePhoto({bool mirror = false}) async {
    if (_videoElement == null) return null;

    ensurePlaying();

    final width = _videoElement!.videoWidth > 0 ? _videoElement!.videoWidth : 640;
    final height = _videoElement!.videoHeight > 0 ? _videoElement!.videoHeight : 480;

    final canvas = html.CanvasElement(width: width, height: height);
    final ctx = canvas.context2D;

    if (mirror) {
      ctx.translate(width, 0);
      ctx.scale(-1, 1);
    }

    ctx.drawImageScaled(_videoElement!, 0, 0, width, height);

    // Pastikan video element langsung lanjut streaming untuk cell berikutnya
    ensurePlaying();

    return canvas.toDataUrl('image/jpeg', 0.92);
  }

  static void ensurePlaying() {
    try {
      if (_videoElement != null && _mediaStream != null && _mediaStream!.active == true) {
        if (_videoElement!.paused) {
          _videoElement!.play().catchError((_) {});
        }
      }
    } catch (_) {}
  }

  static Future<String?> pickLocalImage() async {
    final completer = Completer<String?>();
    final uploadInput = html.FileUploadInputElement()..accept = 'image/*';
    uploadInput.click();

    uploadInput.onChange.listen((e) {
      final files = uploadInput.files;
      if (files != null && files.isNotEmpty) {
        final reader = html.FileReader();
        reader.readAsDataUrl(files[0]);
        reader.onLoadEnd.listen((e) {
          completer.complete(reader.result as String?);
        });
        reader.onError.listen((e) {
          completer.complete(null);
        });
      } else {
        completer.complete(null);
      }
    });

    return completer.future;
  }

  static Future<List<String>> pickMultipleImages() async => [];

  static Future<void> setFlashMode(bool on) async {
    // Flash is not supported on web
  }

  static Future<void> flashDuringSnap({required bool isFront, required bool isFlashOn}) async {}
  static Future<void> turnOffSnapFlash() async {}

  static void stopCamera() {
    if (_mediaStream != null) {
      for (final track in _mediaStream!.getTracks()) {
        track.stop();
      }
      _mediaStream = null;
    }
    if (_videoElement != null) {
      _videoElement!.srcObject = null;
    }
  }

  static void printPage() {
    html.window.print();
  }

  static void downloadImage(String dataUrl, String filename) {
    final anchor = html.AnchorElement(href: dataUrl)
      ..setAttribute('download', filename)
      ..style.display = 'none';
    html.document.body?.children.add(anchor);
    anchor.click();
    anchor.remove();
  }

  static Future<String?> saveImageToDevice(String dataUrl, String filename) async {
    try {
      downloadImage(dataUrl, filename);
      return filename;
    } catch (e) {
      debugPrint('Error saving to web device: $e');
      return null;
    }
  }
}
