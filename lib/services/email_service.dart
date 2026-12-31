import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'user_storage_service.dart';

class EmailDeliveryResult {
  final bool success;
  final String message;
  final String otp;
  final String email;
  final DateTime sentAt;
  final bool emailDispatched;

  const EmailDeliveryResult({
    required this.success,
    required this.message,
    required this.otp,
    required this.email,
    required this.sentAt,
    this.emailDispatched = true,
  });
}

class EmailService {
  @visibleForTesting
  static bool skipNetworkForTesting = false;

  static EmailDeliveryResult? _lastDelivery;
  static EmailDeliveryResult? get lastDelivery => _lastDelivery;

  /// Webhook endpoint URL untuk pengiriman email otomatis (Google Apps Script)
  static String customWebhookUrl =
      'https://script.google.com/macros/s/AKfycbxR9P5hoJehiyg5iSHgNT2fwMVhveQ7p-tShXRjg7tAwWHX955N0H1s1xOpTHsfd-qW7w/exec';

  static const String fallbackWebhookUrl =
      'https://script.google.com/macros/s/AKfycbwPq6b_wVMemoraSender/exec';

  /// Mengirim kode OTP verifikasi 6 digit langsung ke alamat email pengguna
  static Future<EmailDeliveryResult> sendOtpToEmail({
    required String email,
    String? recipientName,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final name = (recipientName != null && recipientName.trim().isNotEmpty)
        ? recipientName.trim()
        : cleanEmail.split('@').first;

    // 1. Generate 6 digit OTP resmi untuk email ini
    final otp = UserStorageService.generateOtpForEmail(cleanEmail);

    debugPrint('======================================================');
    debugPrint('[EmailService] ✉️ MENGIRIM KODE OTP KE GMAIL: $cleanEmail');
    debugPrint('[EmailService] 👤 Penerima: $name');
    debugPrint('[EmailService] 🔑 Kode OTP Verifikasi: $otp');
    debugPrint('======================================================');

    bool dispatched = false;

    // 2. Simpan ke SharedPreferences lokal
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('memora_otp_$cleanEmail', otp);
    } catch (_) {}

    // 3. Pengiriman via Webhook HTTP (Google Apps Script)
    if (!skipNetworkForTesting) {
      try {
        final webhookSent = await _sendViaHttpWebhook(cleanEmail, name, otp)
            .timeout(const Duration(seconds: 15));
        if (webhookSent) dispatched = true;
      } catch (e) {
        debugPrint('[EmailService] Webhook dispatch exception: $e');
      }
    }

    final result = EmailDeliveryResult(
      success: true,
      message: 'Kode OTP 6-digit berhasil dikirimkan ke $cleanEmail',
      otp: otp,
      email: cleanEmail,
      sentAt: DateTime.now(),
      emailDispatched: dispatched,
    );

    _lastDelivery = result;
    return result;
  }

  /// Pengiriman HTTP Webhook ke Google Apps Script
  static Future<bool> _sendViaHttpWebhook(String toEmail, String toName, String otp) async {
    final targetUrl = customWebhookUrl.isNotEmpty ? customWebhookUrl : fallbackWebhookUrl;
    if (targetUrl.isEmpty) return false;

    try {
      final payload = {
        'to': toEmail,
        'email': toEmail,
        'name': toName,
        'otp': otp,
        'subject': '[Memora Photo Booth] Kode OTP Verifikasi Anda: $otp',
        'message': 'Halo $toName,\n\nKode OTP verifikasi akun Memora Photo Booth Anda adalah: $otp\n\nKode ini berlaku selama 10 menit. Jangan berikan kode ini kepada siapa pun.\n\nSalam,\nMemora Photo Booth Team',
        'app': 'Memora Photo Booth',
        'timestamp': DateTime.now().toIso8601String(),
      };

      debugPrint('[EmailService] Mengirim request HTTP POST ke Google Apps Script: $targetUrl');

      final response = await http.post(
        Uri.parse(targetUrl),
        headers: {
          'Content-Type': 'text/plain; charset=utf-8',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 15));

      debugPrint('[EmailService] Respons Webhook: code=${response.statusCode}, body=${response.body}');
      return response.statusCode >= 200 && response.statusCode < 400;
    } catch (e) {
      debugPrint('[EmailService] Webhook dispatch error: $e');
      return false;
    }
  }

  /// Verifikasi kode OTP secara sinkron (lokal)
  static bool verifyOtp({required String email, required String inputOtp}) {
    return UserStorageService.verifyOtp(email, inputOtp);
  }

  /// Verifikasi kode OTP secara asinkron (lokal + SharedPreferences)
  static Future<bool> verifyOtpAsync({required String email, required String inputOtp}) async {
    if (verifyOtp(email: email, inputOtp: inputOtp)) {
      return true;
    }

    final cleanEmail = email.trim().toLowerCase();
    final cleanOtp = inputOtp.trim();

    // Cek SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedOtp = prefs.getString('memora_otp_$cleanEmail');
      if (savedOtp != null && savedOtp == cleanOtp) {
        return true;
      }
    } catch (_) {}

    return false;
  }

  /// Kirim ulang kode OTP baru ke email yang sama
  static Future<EmailDeliveryResult> resendOtp({
    required String email,
    String? recipientName,
  }) async {
    return await sendOtpToEmail(
      email: email,
      recipientName: recipientName,
    );
  }
}
