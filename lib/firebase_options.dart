// File generated for Memora Photo Booth Firebase integration.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDi1fRXxTH9xaJh4yHsFzU_oL_jaqKISyY',
    appId: '1:1069544443803:web:9ec1451c5ef1cb9d121b3e',
    messagingSenderId: '1069544443803',
    projectId: 'memora-photobooth-fadd3',
    authDomain: 'memora-photobooth-fadd3.firebaseapp.com',
    storageBucket: 'memora-photobooth-fadd3.firebasestorage.app',
    measurementId: 'G-96D8HRBFJR',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCun4tcS-FVl1OhnsbjSLcviqIPeY2BtTs',
    appId: '1:1069544443803:android:1933dd70cd611128121b3e',
    messagingSenderId: '1069544443803',
    projectId: 'memora-photobooth-fadd3',
    storageBucket: 'memora-photobooth-fadd3.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDummyKeyForMemoraPhotoBoothLoginFirebase12345',
    appId: '1:104928374621:ios:3d2c1b0a9f8e7d6c5b4a',
    messagingSenderId: '104928374621',
    projectId: 'memora-photo-booth',
    storageBucket: 'memora-photo-booth.appspot.com',
    iosBundleId: 'com.example.tugasMobileLogin',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDummyKeyForMemoraPhotoBoothLoginFirebase12345',
    appId: '1:104928374621:ios:3d2c1b0a9f8e7d6c5b4a',
    messagingSenderId: '104928374621',
    projectId: 'memora-photo-booth',
    storageBucket: 'memora-photo-booth.appspot.com',
    iosBundleId: 'com.example.tugasMobileLogin',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDummyKeyForMemoraPhotoBoothLoginFirebase12345',
    appId: '1:104928374621:web:4f8e7a6b5c4d3e2f1a0b',
    messagingSenderId: '104928374621',
    projectId: 'memora-photo-booth',
    authDomain: 'memora-photo-booth.firebaseapp.com',
    storageBucket: 'memora-photo-booth.appspot.com',
  );
}

