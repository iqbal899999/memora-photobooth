import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../firebase_options.dart';
import '../models/models.dart';
import 'user_storage_service.dart';

class GoogleSignInResult {
  final bool isSuccess;
  final bool isNotRegistered;
  final bool isCanceled;
  final bool isConfigError;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final UserAccount? account;
  final String? errorMessage;

  const GoogleSignInResult({
    this.isSuccess = false,
    this.isNotRegistered = false,
    this.isCanceled = false,
    this.isConfigError = false,
    this.email,
    this.displayName,
    this.photoUrl,
    this.account,
    this.errorMessage,
  });
}

class FirebaseAuthService {
  static bool get isFirebaseReady {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static FirebaseAuth? get _auth {
    try {
      if (isFirebaseReady) return FirebaseAuth.instance;
    } catch (_) {}
    return null;
  }

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>[
      'email',
      'profile',
    ],
  );

  static bool _isFirebaseInitialized = false;

  /// Initialize Firebase app safely
  static Future<void> initializeFirebase() async {
    if (_isFirebaseInitialized) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _isFirebaseInitialized = true;
      debugPrint('Firebase initialized successfully!');
    } catch (e) {
      debugPrint('Firebase.initializeApp notice: $e');
      _isFirebaseInitialized = false;
    }
  }

  /// Membuka dialog pemilih akun Google bawaan perangkat (Mobile/Web).
  static Future<GoogleSignInResult> signInWithGooglePrompt() async {
    try {
      await initializeFirebase();

      if (kIsWeb) {
        debugPrint('[FirebaseAuthService] Membuka Google Sign-In Popup di Web...');
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');

        UserCredential? userCredential;
        try {
          userCredential = await _auth?.signInWithPopup(googleProvider);
        } catch (e) {
          final errStr = e.toString().toLowerCase();
          if (errStr.contains('popup-closed') || errStr.contains('cancelled') || errStr.contains('canceled')) {
            return const GoogleSignInResult(isCanceled: true);
          }
          return GoogleSignInResult(errorMessage: 'Gagal membuka Google login: $e');
        }

        final user = userCredential?.user;
        if (user == null || user.email == null) {
          return const GoogleSignInResult(isCanceled: true);
        }

        final email = user.email!.trim().toLowerCase();
        final displayName = user.displayName ?? email.split('@').first;
        final photoUrl = user.photoURL;

        final existingAccount = await UserStorageService.findRegisteredGoogleAccount(
          email: email,
        );

        if (existingAccount == null) {
          return GoogleSignInResult(
            isNotRegistered: true,
            email: email,
            displayName: displayName,
            photoUrl: photoUrl,
          );
        }

        return GoogleSignInResult(
          isSuccess: true,
          account: existingAccount,
          email: email,
          displayName: displayName,
          photoUrl: photoUrl,
        );
      } else {
        // Platform Android / Mobile
        try {
          await _googleSignIn.signOut();
        } catch (_) {}

        debugPrint('[FirebaseAuthService] Membuka Pemilih Akun Google di Android...');
        GoogleSignInAccount? googleUser;
        try {
          googleUser = await _googleSignIn.signIn();
        } catch (signInErr) {
          debugPrint('[FirebaseAuthService] Catched _googleSignIn.signIn error: $signInErr');
          final errStr = signInErr.toString().toLowerCase();
          if (errStr.contains('canceled') || errStr.contains('cancelled')) {
            return const GoogleSignInResult(isCanceled: true);
          }

          // Fallback via Firebase Auth OAuth provider (browser/custom tab)
          try {
            final googleProvider = GoogleAuthProvider();
            googleProvider.addScope('email');
            googleProvider.addScope('profile');
            final cred = await _auth?.signInWithProvider(googleProvider);
            final user = cred?.user;
            if (user != null && user.email != null) {
              final email = user.email!.trim().toLowerCase();
              final displayName = user.displayName ?? email.split('@').first;
              final photoUrl = user.photoURL;
              try {
                await _auth?.signOut();
              } catch (_) {}

              final existingAccount = await UserStorageService.findRegisteredGoogleAccount(
                email: email,
              );
              if (existingAccount == null) {
                return GoogleSignInResult(
                  isNotRegistered: true,
                  email: email,
                  displayName: displayName,
                  photoUrl: photoUrl,
                );
              }
              return GoogleSignInResult(
                isSuccess: true,
                account: existingAccount,
                email: email,
                displayName: displayName,
                photoUrl: photoUrl,
              );
            }
          } catch (providerErr) {
            debugPrint('[FirebaseAuthService] signInWithProvider fallback error: $providerErr');
            final pStr = providerErr.toString().toLowerCase();
            if (pStr.contains('canceled') || pStr.contains('cancelled')) {
              return const GoogleSignInResult(isCanceled: true);
            }
          }

          return GoogleSignInResult(
            isConfigError: true,
            errorMessage: 'Google Sign-In: $signInErr',
          );
        }

        if (googleUser == null) {
          return const GoogleSignInResult(isCanceled: true);
        }

        final email = googleUser.email.trim().toLowerCase();
        final displayName = googleUser.displayName ?? email.split('@').first;
        final photoUrl = googleUser.photoUrl;

        // Sinkronisasi ke Firebase Auth di latar belakang jika memungkinkan
        Future.microtask(() async {
          try {
            final googleAuth = await googleUser!.authentication;
            if (googleAuth.idToken != null || googleAuth.accessToken != null) {
              final credential = GoogleAuthProvider.credential(
                accessToken: googleAuth.accessToken,
                idToken: googleAuth.idToken,
              );
              await _auth?.signInWithCredential(credential).timeout(const Duration(seconds: 3));
            }
          } catch (authErr) {
            debugPrint('[FirebaseAuthService] Firebase credential sync note: $authErr');
          }
        });

        final existingAccount = await UserStorageService.findRegisteredGoogleAccount(
          email: email,
        );

        if (existingAccount == null) {
          return GoogleSignInResult(
            isNotRegistered: true,
            email: email,
            displayName: displayName,
            photoUrl: photoUrl,
          );
        }

        return GoogleSignInResult(
          isSuccess: true,
          account: existingAccount,
          email: email,
          displayName: displayName,
          photoUrl: photoUrl,
        );
      }
    } catch (e, stack) {
      debugPrint('[FirebaseAuthService] Outer Google sign-in catch: $e\n$stack');
      final err = e.toString().toLowerCase();
      if (err.contains('canceled') || err.contains('cancelled')) {
        return const GoogleSignInResult(isCanceled: true);
      }
      return GoogleSignInResult(
        isConfigError: true,
        errorMessage: 'Gagal menghubungkan Google: $e',
      );
    }
  }

  /// Sign In with Google (Mendukung Web via Popup & Mobile via GoogleSignIn)
  static Future<UserAccount?> signInWithGoogle() async {
    try {
      await initializeFirebase();

      if (kIsWeb) {
        debugPrint('Launching Google Sign-In Popup on Web...');
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');

        UserCredential? userCredential;
        try {
          userCredential = await _auth?.signInWithPopup(googleProvider);
        } catch (popupError) {
          debugPrint('Web popup Google sign-in note: $popupError');
          rethrow;
        }

        final user = userCredential?.user;
        if (user != null) {
          final String email = user.email ?? 'google_user@memora.app';
          final String displayName = user.displayName ?? email.split('@').first;

          final account = await UserStorageService.findRegisteredGoogleAccount(
            email: email,
          );
          if (account == null) {
            throw 'NOT_REGISTERED:$email:$displayName';
          }
          await UserStorageService.completeLogin(account);
          return account;
        }
        return null;
      } else {
        // Platform Android / Mobile
        try {
          await _googleSignIn.signOut();
        } catch (_) {}

        debugPrint('Launching Google Sign-In account selector dialog on Mobile...');
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

        if (googleUser == null) {
          debugPrint('User canceled Google Sign-In dialog');
          return null;
        }

        final String email = googleUser.email;
        final String displayName = googleUser.displayName ?? email.split('@').first;

        final UserAccount? account = await UserStorageService.findRegisteredGoogleAccount(
          email: email,
        );
        if (account == null) {
          throw 'NOT_REGISTERED:$email:$displayName';
        }
        await UserStorageService.completeLogin(account);

        return account;
      }
    } catch (e, stack) {
      debugPrint('Google Sign-In Error: $e\n$stack');
      rethrow;
    }
  }

  /// Register with Email and Password
  static Future<String?> registerWithEmailPassword({
    required String email,
    required String password,
    String? username,
    String? name,
    String? phoneNumber,
  }) async {
    try {
      final effectiveName = (name != null && name.trim().isNotEmpty)
          ? name.trim()
          : (username != null && username.trim().isNotEmpty ? username.trim() : email.split('@').first);

      // Simpan ke lokal melalui UserStorageService
      final localErr = await UserStorageService.register(
        email: email,
        password: password,
        username: username,
        name: effectiveName,
        phoneNumber: phoneNumber,
      );

      if (localErr != null) {
        return localErr;
      }

      // Hubungkan juga ke Firebase Authentication di latar belakang jika tersedia
      Future.microtask(() async {
        try {
          await initializeFirebase().timeout(const Duration(seconds: 2));

          UserCredential? credential;
          try {
            credential = await _auth
                ?.createUserWithEmailAndPassword(
                  email: email.trim(),
                  password: password,
                )
                .timeout(const Duration(seconds: 3));

            await credential?.user?.updateDisplayName(effectiveName).timeout(const Duration(seconds: 2));
            credential?.user?.sendEmailVerification().catchError((_) => null);
          } catch (e) {
            debugPrint('Firebase Auth register note: $e');
          }
        } catch (_) {}
      });

      return null;
    } catch (e) {
      return await UserStorageService.register(
        email: email,
        password: password,
        username: username,
        name: name,
        phoneNumber: phoneNumber,
      );
    }
  }

  /// Login with Email and Password
  static Future<String?> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Verifikasi lokal
      final localErr = await UserStorageService.login(
        usernameOrEmail: email,
        password: password,
      );

      if (localErr != null) {
        return localErr;
      }

      // 2. Sinkronkan sesi Firebase Auth di latar belakang jika tersedia
      Future.microtask(() async {
        try {
          await initializeFirebase().timeout(const Duration(seconds: 2));
          await _auth
              ?.signInWithEmailAndPassword(
                email: email.trim(),
                password: password,
              )
              .timeout(const Duration(seconds: 3));
        } catch (_) {}
      });

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  /// Sign Out from Google and Firebase
  static Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    try {
      await _auth?.signOut();
    } catch (_) {}
    await UserStorageService.logout();
  }
}
