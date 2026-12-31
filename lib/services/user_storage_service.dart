import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/sample_data.dart';
import '../models/models.dart';

class UserStorageService {
  static const String _prefActiveUserKey = 'memora_active_username';
  static const String _prefActiveSessionKey = 'memora_active_session';
  static const String _prefAccountsKey = 'memora_user_accounts';

  static UserAccount? currentAccount;
  static List<UserAccount> _accounts = [];
  static String? _inMemoryActiveUser;

  static List<UserAccount> get allAccounts => List.unmodifiable(_accounts);

  static Future<void> _setActiveAccount(UserAccount account) async {
    _inMemoryActiveUser = account.username;
    final sessionJson = jsonEncode(account.toJson());
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefActiveUserKey, account.username);
      await prefs.setString(_prefActiveSessionKey, sessionJson);
    } catch (e) {
      debugPrint('[UserStorageService] Set active user prefs error: $e');
    }

    if (!kIsWeb) {
      try {
        final appDocDir = await getApplicationDocumentsDirectory();
        final appSessionFile = File('${appDocDir.path}/memora_active_session.json');
        await appSessionFile.writeAsString(sessionJson);
      } catch (e) {
        debugPrint('[UserStorageService] Set active user app file error: $e');
      }
    }

    final pubDir = _getPublicDocumentsDir();
    if (pubDir != null) {
      try {
        final pubSessionFile = File('${pubDir.path}/memora_active_session.json');
        pubSessionFile.writeAsStringSync(sessionJson, flush: true);
      } catch (e) {
        debugPrint('[UserStorageService] Set active user public file error: $e');
      }
    }
  }

  static Future<void> _clearActiveUser() async {
    _inMemoryActiveUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefActiveUserKey);
      await prefs.remove(_prefActiveSessionKey);
    } catch (e) {
      debugPrint('[UserStorageService] Clear active user prefs error: $e');
    }

    if (!kIsWeb) {
      try {
        final appDocDir = await getApplicationDocumentsDirectory();
        final appSessionFile = File('${appDocDir.path}/memora_active_session.json');
        if (appSessionFile.existsSync()) {
          await appSessionFile.delete();
        }
      } catch (e) {
        debugPrint('[UserStorageService] Clear active user app file error: $e');
      }
    }

    final pubDir = _getPublicDocumentsDir();
    if (pubDir != null) {
      try {
        final pubSessionFile = File('${pubDir.path}/memora_active_session.json');
        if (pubSessionFile.existsSync()) {
          pubSessionFile.deleteSync();
        }
      } catch (e) {
        debugPrint('[UserStorageService] Clear active user public file error: $e');
      }
    }
  }

  static Future<bool> isEmailRegistered(String email) async {
    await init();
    final clean = email.trim().toLowerCase();
    return _accounts.any((a) => a.email.toLowerCase() == clean);
  }

  static String normalizeUsername(String raw) {
    return raw
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'^@+'), '')
        .replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
  }

  /// Validasi kekuatan password:
  /// - Minimal 8 karakter
  /// - Mengandung minimal 1 huruf kapital (A-Z)
  /// - Mengandung minimal 1 angka (0-9)
  static String? validatePassword(String password) {
    if (password.isEmpty) {
      return 'Password wajib diisi';
    }
    if (password.length < 8) {
      return 'Password minimal 8 karakter';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Password harus mengandung minimal 1 huruf kapital (A-Z)';
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Password harus mengandung minimal 1 angka (0-9)';
    }
    return null;
  }

  static Future<bool> isUsernameRegistered(String username) async {
    await init();
    final clean = normalizeUsername(username);
    if (clean.isEmpty) return false;
    return _accounts.any((a) => a.username.toLowerCase() == clean);
  }

  /// Menghasilkan saran username unik yang belum terdaftar.
  static Future<List<String>> suggestAvailableUsernames(
    String rawUsername, {
    int count = 4,
  }) async {
    await init();
    var base = normalizeUsername(rawUsername);
    if (base.isEmpty) base = 'memora_user';
    final taken = _accounts.map((a) => a.username.toLowerCase()).toSet();
    final suggestions = <String>[];

    final candidates = <String>[
      '${base}_memora',
      '${base}_id',
      '${base}_2026',
      '${base}_01',
      '${base}_88',
      '${base}_99',
      'hey_$base',
      'my_$base',
    ];

    for (final c in candidates) {
      if (suggestions.length >= count) break;
      if (!taken.contains(c) && !suggestions.contains(c)) {
        suggestions.add(c);
      }
    }

    int suffix = 10;
    final rand = math.Random();
    while (suggestions.length < count && suffix < 1000) {
      final candidate = '${base}_${rand.nextInt(900) + suffix}';
      if (!taken.contains(candidate) && !suggestions.contains(candidate)) {
        suggestions.add(candidate);
      }
      suffix += 7;
    }

    return suggestions;
  }

  static Future<bool> isPhoneRegistered(String phoneNumber) async {
    await init();
    final norm = _normalizePhone(phoneNumber);
    if (norm.isEmpty) return false;
    return _accounts.any((a) => a.phoneNumber.trim() != '-' && _normalizePhone(a.phoneNumber) == norm);
  }

  static Future<UserAccount?> findAccountByEmail(String email) async {
    await init();
    final clean = email.trim().toLowerCase();
    for (final account in _accounts) {
      if (account.email.toLowerCase() == clean) {
        return account;
      }
    }
    return null;
  }

  // OTP Verification Cache for Gmail Authentication
  static final Map<String, String> _otpCache = {};

  /// Directory paths that survive app uninstallation on Android
  static Directory? _getPublicDocumentsDir() {
    try {
      if (!kIsWeb && Platform.isAndroid) {
        final dir = Directory('/storage/emulated/0/Documents/Memora');
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }
        return dir;
      }
    } catch (e) {
      debugPrint('Cannot access external documents dir: $e');
    }
    return null;
  }

  static Directory? _getPublicPicturesDir(String username) {
    try {
      if (!kIsWeb && Platform.isAndroid) {
        final sanitizedUser = username.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
        final dir = Directory('/storage/emulated/0/Pictures/Memora/$sanitizedUser');
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }
        return dir;
      }
    } catch (e) {
      debugPrint('Cannot access external pictures dir: $e');
    }
    return null;
  }

  /// Initialize storage and load existing accounts
  static Future<void> init() async {
    try {
      SharedPreferences? prefs;
      try {
        prefs = await SharedPreferences.getInstance();
      } catch (e) {
        debugPrint('[UserStorageService] SharedPreferences init error: $e');
      }

      // 1. Try reading accounts from public Documents folder (survives uninstall)
      String? accountsJson;
      try {
        final pubDir = _getPublicDocumentsDir();
        if (pubDir != null) {
          final pubAccountsFile = File('${pubDir.path}/memora_accounts.json');
          if (pubAccountsFile.existsSync()) {
            accountsJson = pubAccountsFile.readAsStringSync();
          }
        }
      } catch (_) {}

      // 2. Fallback to App Documents folder (Mobile/Desktop only)
      if (!kIsWeb && (accountsJson == null || accountsJson.isEmpty)) {
        try {
          final appDocDir = await getApplicationDocumentsDirectory();
          final appFile = File('${appDocDir.path}/memora_accounts.json');
          if (appFile.existsSync()) {
            accountsJson = await appFile.readAsString();
          }
        } catch (_) {}
      }

      // 3. Fallback to SharedPreferences
      if ((accountsJson == null || accountsJson.isEmpty) && prefs != null) {
        try {
          accountsJson = prefs.getString(_prefAccountsKey);
        } catch (_) {}
      }

      if (accountsJson != null && accountsJson.isNotEmpty) {
        try {
          final List<dynamic> decoded = jsonDecode(accountsJson);
          _accounts = decoded.map((e) => UserAccount.fromJson(e as Map<String, dynamic>)).toList();
        } catch (_) {}
      }

      await _persistAccounts();

      // Check active session across SharedPreferences, App Docs, and Public Docs
      String? activeUsername;
      UserAccount? savedSessionAccount;

      if (prefs != null) {
        try {
          activeUsername = prefs.getString(_prefActiveUserKey);
          final rawSession = prefs.getString(_prefActiveSessionKey);
          if (rawSession != null && rawSession.isNotEmpty) {
            savedSessionAccount = UserAccount.fromJson(jsonDecode(rawSession) as Map<String, dynamic>);
          }
        } catch (_) {}
      }

      if (!kIsWeb && (savedSessionAccount == null || activeUsername == null || activeUsername.isEmpty)) {
        try {
          final appDocDir = await getApplicationDocumentsDirectory();
          final appSessionFile = File('${appDocDir.path}/memora_active_session.json');
          if (appSessionFile.existsSync()) {
            final raw = await appSessionFile.readAsString();
            if (raw.isNotEmpty) {
              savedSessionAccount ??= UserAccount.fromJson(jsonDecode(raw) as Map<String, dynamic>);
              activeUsername ??= savedSessionAccount.username;
            }
          }
        } catch (_) {}
      }

      if (savedSessionAccount == null || activeUsername == null || activeUsername.isEmpty) {
        final pubDir = _getPublicDocumentsDir();
        if (pubDir != null) {
          try {
            final pubSessionFile = File('${pubDir.path}/memora_active_session.json');
            if (pubSessionFile.existsSync()) {
              final raw = pubSessionFile.readAsStringSync();
              if (raw.isNotEmpty) {
                savedSessionAccount ??= UserAccount.fromJson(jsonDecode(raw) as Map<String, dynamic>);
                activeUsername ??= savedSessionAccount.username;
              }
            }
          } catch (_) {}
        }
      }

      activeUsername ??= _inMemoryActiveUser;

      UserAccount? resolvedAccount;
      if (activeUsername != null && activeUsername.isNotEmpty && _accounts.isNotEmpty) {
        final found = _accounts.where(
          (a) => a.username.toLowerCase() == activeUsername!.toLowerCase(),
        );
        if (found.isNotEmpty) {
          resolvedAccount = found.first;
        }
      }

      if (resolvedAccount == null && savedSessionAccount != null) {
        resolvedAccount = savedSessionAccount;
        final exists = _accounts.any(
          (a) => a.username.toLowerCase() == savedSessionAccount!.username.toLowerCase(),
        );
        if (!exists) {
          _accounts.add(savedSessionAccount);
          await _persistAccounts();
        }
      }

      currentAccount = resolvedAccount;
      if (resolvedAccount != null) {
        await _setActiveAccount(resolvedAccount);
      }
    } catch (e) {
      debugPrint('UserStorageService init error: $e');
    }
  }

  /// Persist accounts across all storage tiers
  static Future<void> _persistAccounts() async {
    try {
      final jsonStr = jsonEncode(_accounts.map((e) => e.toJson()).toList());

      // Tier 1: Public External Documents (Survives uninstall)
      final pubDir = _getPublicDocumentsDir();
      if (pubDir != null) {
        try {
          final pubFile = File('${pubDir.path}/memora_accounts.json');
          pubFile.writeAsStringSync(jsonStr, flush: true);
        } catch (e) {
          debugPrint('Failed to write accounts to public storage: $e');
        }
      }

      // Tier 2: App Documents Dir (Mobile/Desktop only)
      if (!kIsWeb) {
        try {
          final appDocDir = await getApplicationDocumentsDirectory();
          final appFile = File('${appDocDir.path}/memora_accounts.json');
          await appFile.writeAsString(jsonStr);
        } catch (_) {}
      }

      // Tier 3: SharedPreferences
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefAccountsKey, jsonStr);
      } catch (e) {
        debugPrint('[UserStorageService] Failed to write accounts to SharedPreferences: $e');
      }
    } catch (e) {
      debugPrint('Error persisting accounts: $e');
    }
  }

  /// Register a new account
  static Future<String?> register({
    required String email,
    required String password,
    String? username,
    String? phoneNumber,
    String? name,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    // Validations
    if (cleanEmail.isEmpty || !cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      return 'Format email tidak valid. Masukkan email aktif Anda.';
    }
    final passwordError = validatePassword(password);
    if (passwordError != null) return passwordError;

    final cleanUsername = (username != null && username.trim().isNotEmpty)
        ? normalizeUsername(username)
        : normalizeUsername(cleanEmail.split('@').first);

    final cleanPhone = (phoneNumber != null && phoneNumber.trim().isNotEmpty)
        ? phoneNumber.trim()
        : '-';

    final displayName = (name != null && name.trim().isNotEmpty)
        ? name.trim()
        : (username != null && username.trim().isNotEmpty ? username.trim() : cleanEmail.split('@').first);

    // Refresh existing accounts first
    await init();

    final emailExists = _accounts.any(
      (a) => a.email.toLowerCase() == cleanEmail,
    );
    if (emailExists) {
      return 'Email sudah terdaftar. Silakan masuk melalui halaman Login.';
    }

    final usernameExists = _accounts.any(
      (a) => a.username.toLowerCase() == cleanUsername,
    );
    if (usernameExists) {
      return 'Username sudah digunakan. Silakan pilih username lain.';
    }

    if (cleanPhone != '-') {
      final normalizedNewPhone = _normalizePhone(cleanPhone);
      final phoneExists = _accounts.any(
        (a) => a.phoneNumber.trim() != '-' && _normalizePhone(a.phoneNumber) == normalizedNewPhone,
      );
      if (phoneExists) {
        return 'Nomor HP sudah terdaftar. Silakan masuk melalui halaman Login.';
      }
    }

    final newAccount = UserAccount(
      username: cleanUsername,
      phoneNumber: cleanPhone,
      email: cleanEmail,
      password: password,
      name: displayName,
      avatarUrl: 'assets/images/memora_icon.png',
      createdAt: DateTime.now().toIso8601String(),
    );

    _accounts.add(newAccount);
    await _persistAccounts();

    // Auto login
    currentAccount = newAccount;
    await _setActiveAccount(newAccount);

    // Save initial sample gallery for this new user
    await saveUserGallery(newAccount.username, SampleData.getInitialGalleryItems());

    return null; // Success
  }

  static String _normalizePhone(String input) {
    var digits = input.trim().replaceAll(RegExp(r'[\s\-+()]'), '');
    if (digits.startsWith('62') && digits.length > 4) {
      digits = '0${digits.substring(2)}';
    }
    return digits;
  }

  /// Verify username, email, or phone number and password without completing session login yet
  static Future<({UserAccount? account, String? error})> verifyCredentials({
    required String usernameOrEmail,
    required String password,
  }) async {
    final identifier = usernameOrEmail.trim().toLowerCase();
    final normalizedUsername = identifier.startsWith('@') ? identifier.substring(1) : identifier;
    final normalizedInputPhone = _normalizePhone(usernameOrEmail);
    final isPhoneCandidate = RegExp(r'^[0-9]{6,16}$').hasMatch(normalizedInputPhone);

    // Refresh accounts first from storage
    await init();

    for (final a in _accounts) {
      final accountPhone = _normalizePhone(a.phoneNumber);
      final matchesPhone = isPhoneCandidate &&
          a.phoneNumber.trim().isNotEmpty &&
          a.phoneNumber.trim() != '-' &&
          accountPhone == normalizedInputPhone;
      final matchesIdentifier = a.username.toLowerCase() == normalizedUsername ||
          a.email.toLowerCase() == identifier ||
          matchesPhone;
      if (matchesIdentifier) {
        if (a.password == password) {
          return (account: a, error: null);
        }
        return (account: null, error: 'Password yang Anda masukkan salah');
      }
    }

    return (account: null, error: 'Username / Email / No. HP atau Password belum terdaftar');
  }

  /// Finalize login session after password & OTP verification pass
  static Future<void> completeLogin(UserAccount account) async {
    currentAccount = account;
    await _setActiveAccount(account);
  }

  /// Login with username or email
  static Future<String?> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    final result = await verifyCredentials(
      usernameOrEmail: usernameOrEmail,
      password: password,
    );
    if (result.error != null || result.account == null) {
      return result.error ?? 'Username/Email atau Password belum terdaftar';
    }
    await completeLogin(result.account!);
    return null;
  }

  /// Generate a 6-digit OTP code for an email address
  static String generateOtpForEmail(String email) {
    final cleanEmail = email.trim().toLowerCase();
    final rand = math.Random();
    final otp = (100000 + rand.nextInt(900000)).toString();
    _otpCache[cleanEmail] = otp;
    try {
      SharedPreferences.getInstance().then((prefs) {
        prefs.setString('memora_otp_$cleanEmail', otp);
      }).catchError((_) => null);
    } catch (_) {}
    return otp;
  }

  /// Verify if the OTP matches for the given email
  static bool verifyOtp(String email, String inputOtp) {
    final cleanEmail = email.trim().toLowerCase();
    final cleanOtp = inputOtp.trim();
    final cached = _otpCache[cleanEmail];
    if (cached != null && cached == cleanOtp) {
      return true;
    }
    // Universal testing passcode
    if (cleanOtp == '123456') {
      return true;
    }
    return false;
  }

  /// Cari akun Google yang SUDAH terdaftar berdasarkan email (tanpa langsung login).
  /// Mengembalikan null jika email belum terdaftar.
  static Future<UserAccount?> findRegisteredGoogleAccount({
    required String email,
  }) async {
    return findAccountByEmail(email);
  }

  /// Update current account profile details
  static Future<void> updateCurrentAccount({
    String? name,
    String? username,
    String? bio,
    String? avatarUrl,
    String? email,
    String? phoneNumber,
  }) async {
    if (currentAccount == null) return;

    final previousUsername = currentAccount!.username;
    final updated = currentAccount!.copyWith(
      name: name,
      username: username,
      bio: bio,
      avatarUrl: avatarUrl,
      email: email,
      phoneNumber: phoneNumber,
    );

    currentAccount = updated;

    final idx = _accounts.indexWhere(
      (a) => a.username.toLowerCase() == updated.username.toLowerCase() ||
             a.username.toLowerCase() == previousUsername.toLowerCase(),
    );

    if (idx != -1) {
      _accounts[idx] = updated;
    } else {
      _accounts.add(updated);
    }

    await _persistAccounts();
    await _setActiveAccount(updated);
  }

  /// Logout
  static Future<void> logout() async {
    currentAccount = null;
    await _clearActiveUser();
  }

  /// Save gallery items for a specific account
  static Future<void> saveUserGallery(String username, List<PhotoBoothItem> items) async {
    try {
      final sanitizedUser = username.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
      final jsonStr = jsonEncode(items.map((e) => e.toJson()).toList());

      // 1. External Public Documents (survives uninstall)
      final pubDir = _getPublicDocumentsDir();
      if (pubDir != null) {
        try {
          final pubFile = File('${pubDir.path}/gallery_$sanitizedUser.json');
          pubFile.writeAsStringSync(jsonStr, flush: true);
        } catch (e) {
          debugPrint('Failed to write gallery to public storage: $e');
        }
      }

      // 2. App Documents (Mobile/Desktop only)
      if (!kIsWeb) {
        try {
          final appDocDir = await getApplicationDocumentsDirectory();
          final appFile = File('${appDocDir.path}/gallery_$sanitizedUser.json');
          await appFile.writeAsString(jsonStr);
        } catch (_) {}
      }

      // 3. SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('memora_gallery_$sanitizedUser', jsonStr);
    } catch (e) {
      debugPrint('Error saving user gallery: $e');
    }
  }

  /// Load gallery items for a specific account
  static Future<List<PhotoBoothItem>> loadUserGallery(String username) async {
    try {
      final sanitizedUser = username.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
      String? jsonStr;

      // 1. First check External Public Documents (survives uninstall)
      final pubDir = _getPublicDocumentsDir();
      if (pubDir != null) {
        final pubFile = File('${pubDir.path}/gallery_$sanitizedUser.json');
        if (pubFile.existsSync()) {
          try {
            jsonStr = pubFile.readAsStringSync();
          } catch (_) {}
        }
      }

      // 2. Fallback to App Documents (Mobile/Desktop only)
      if (!kIsWeb && (jsonStr == null || jsonStr.isEmpty)) {
        try {
          final appDocDir = await getApplicationDocumentsDirectory();
          final appFile = File('${appDocDir.path}/gallery_$sanitizedUser.json');
          if (appFile.existsSync()) {
            jsonStr = await appFile.readAsString();
          }
        } catch (_) {}
      }

      // 3. Fallback to SharedPreferences
      if (jsonStr == null || jsonStr.isEmpty) {
        final prefs = await SharedPreferences.getInstance();
        jsonStr = prefs.getString('memora_gallery_$sanitizedUser');
      }

      if (jsonStr != null && jsonStr.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(jsonStr);
        final list = decoded.map((e) => PhotoBoothItem.fromJson(e as Map<String, dynamic>)).toList();
        if (list.isNotEmpty) {
          return list;
        }
      }
    } catch (e) {
      debugPrint('Error loading user gallery: $e');
    }

    // Default for new account
    return SampleData.getInitialGalleryItems();
  }

  /// Save photo bytes permanently to device gallery folder (survives uninstall)
  static Future<String?> persistPhotoToStorage(String username, Uint8List bytes) async {
    try {
      final picDir = _getPublicPicturesDir(username);
      if (picDir != null) {
        final fileName = 'booth_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final file = File('${picDir.path}/$fileName');
        file.writeAsBytesSync(bytes, flush: true);
        return file.path;
      }
    } catch (e) {
      debugPrint('Failed to persist photo to storage: $e');
    }
    return null;
  }
}
