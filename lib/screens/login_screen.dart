import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../services/email_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/user_storage_service.dart';
import '../theme/memora_theme.dart';
import '../widgets/memora_avatar.dart';
import '../widgets/memora_logo.dart';
import '../widgets/modern_animations.dart';
import '../widgets/smooth_click.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final Function([String? email, String? name, String? photoUrl]) onGoToRegister;

  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onGoToRegister,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final identifier = _identifierController.text.trim();

    final check = await UserStorageService.verifyCredentials(
      usernameOrEmail: identifier,
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (check.error != null || check.account == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = check.error ?? 'Username atau Password salah';
      });
      return;
    }

    await _startLoginOtpFlow(check.account!);
  }

  /// Mengirim OTP ke email akun lalu membuka modal verifikasi OTP
  Future<void> _startLoginOtpFlow(UserAccount account) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await EmailService.sendOtpToEmail(
        email: account.email,
        recipientName: account.name,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);

      _showOtpSentSnackbar('Kode OTP login dikirim ke ${account.email}');
      _showLoginOtpModal(account);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal mengirim OTP verifikasi: $e';
      });
    }
  }

  void _showOtpSentSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.mark_email_read_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: MemoraTheme.primaryDarkPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Penanganan Login Google:
  /// - Jika email belum terdaftar -> arahkan ke halaman Daftar Akun.
  /// - Jika sudah terdaftar -> tidak perlu ketik ulang email, cukup masukkan password akun + OTP.
  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isGoogleLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await FirebaseAuthService.signInWithGooglePrompt();

      if (!mounted) return;

      setState(() {
        _isGoogleLoading = false;
      });

      if (result.isCanceled) {
        return;
      }

      if (result.isNotRegistered && result.email != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Akun Google (${result.email}) belum terdaftar. Silakan lengkapi pendaftaran akun Anda',
              style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            backgroundColor: MemoraTheme.primaryDarkPink,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        widget.onGoToRegister(result.email, result.displayName, result.photoUrl);
        return;
      }

      if (result.isSuccess && result.account != null) {
        _showGooglePasswordVerificationModal(result.account!);
        return;
      }

      if (result.isConfigError || result.errorMessage != null) {
        await UserStorageService.init();
        if (!mounted) return;
        _showDirectGoogleEmailCheckModal(result.email);
      }
    } catch (e) {
      await UserStorageService.init();
      if (!mounted) return;
      setState(() {
        _isGoogleLoading = false;
      });
      _showDirectGoogleEmailCheckModal();
    }
  }

  /// Modal verifikasi password untuk akun Google yang sudah dipilih (email tidak perlu diketik ulang)
  void _showGooglePasswordVerificationModal(UserAccount account) {
    final passwordCtrl = TextEditingController();
    bool obscurePassword = true;
    String? localError;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Container(
            padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    MemoraAvatar(
                      avatarUrl: account.avatarUrl,
                      radius: 24,
                      borderWidth: 2,
                      borderColor: MemoraTheme.primaryPink,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Verifikasi Password Akun',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: MemoraTheme.textDark,
                            ),
                          ),
                          Text(
                            'Masukkan password untuk melanjutkan login Google',
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              color: MemoraTheme.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Info akun Google terpilih (read-only, tidak perlu ketik ulang email)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: MemoraTheme.softPinkBg.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: MemoraTheme.borderPink),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_user_rounded, color: MemoraTheme.primaryPink, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${account.name} (@${account.username})',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: MemoraTheme.textDark,
                              ),
                            ),
                            Text(
                              account.email,
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: MemoraTheme.primaryDarkPink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordCtrl,
                  obscureText: obscurePassword,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Password Akun Memora',
                    hintText: 'Masukkan password akun Anda',
                    prefixIcon: const Icon(Icons.lock_outline_rounded, color: MemoraTheme.primaryPink),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                        color: MemoraTheme.textMedium,
                        size: 20,
                      ),
                      onPressed: () {
                        setModalState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                    ),
                    filled: true,
                    fillColor: MemoraTheme.softPinkBg.withValues(alpha: 0.5),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: MemoraTheme.primaryPink, width: 2),
                    ),
                    errorText: localError,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            final enteredPassword = passwordCtrl.text;
                            if (enteredPassword.isEmpty) {
                              setModalState(() {
                                localError = 'Password wajib diisi';
                              });
                              return;
                            }
                            if (enteredPassword != account.password) {
                              setModalState(() {
                                localError = 'Password salah. Silakan periksa kembali.';
                              });
                              return;
                            }

                            setModalState(() {
                              isSubmitting = true;
                              localError = null;
                            });

                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            await _startLoginOtpFlow(account);
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: MemoraTheme.primaryPink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            'Lanjutkan & Kirim OTP',
                            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Modal verifikasi OTP Email saat login
  void _showLoginOtpModal(UserAccount account) {
    final otpController = TextEditingController();
    String? otpError;
    bool isVerifying = false;
    int resendCountdown = 60;
    Timer? countdownTimer;
    final destination = account.email;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          countdownTimer ??= Timer.periodic(const Duration(seconds: 1), (timer) {
            if (resendCountdown > 0) {
              setSheetState(() {
                resendCountdown--;
              });
            } else {
              timer.cancel();
            }
          });

          return Container(
            padding: EdgeInsets.fromLTRB(22, 16, 22, MediaQuery.of(ctx).viewInsets.bottom + 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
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
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: MemoraTheme.softPinkBg,
                          shape: BoxShape.circle,
                          border: Border.all(color: MemoraTheme.borderPink),
                        ),
                        child: const Icon(Icons.email_outlined, color: MemoraTheme.primaryPink, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verifikasi OTP Login',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: MemoraTheme.textDark,
                              ),
                            ),
                            Text(
                              'Masukkan 6 digit kode OTP yang dikirim ke email Anda',
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                color: MemoraTheme.textMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: MemoraTheme.textMedium),
                        onPressed: () {
                          countdownTimer?.cancel();
                          Navigator.pop(ctx);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: MemoraTheme.softPinkBg.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: MemoraTheme.primaryLightPink),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.email_outlined, color: MemoraTheme.primaryPink, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Username: @${account.username} • Via Email:',
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  color: MemoraTheme.textMedium,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                destination,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: MemoraTheme.primaryDarkPink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: resendCountdown > 10
                            ? MemoraTheme.softPinkBg.withValues(alpha: 0.5)
                            : Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: resendCountdown > 10 ? MemoraTheme.borderPink : Colors.orange.shade300,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 16,
                            color: resendCountdown > 10 ? MemoraTheme.primaryPink : Colors.orange.shade800,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            resendCountdown > 0
                                ? 'Waktu tersisa: $resendCountdown detik'
                                : 'Kode kedaluwarsa, kirim ulang OTP',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: resendCountdown > 10 ? MemoraTheme.primaryDarkPink : Colors.orange.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Masukkan Kode OTP 6-Digit:',
                    style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: MemoraTheme.textDark),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    autofocus: true,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 10,
                      color: MemoraTheme.primaryDarkPink,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '• • • • • •',
                      filled: true,
                      fillColor: MemoraTheme.softPinkBg.withValues(alpha: 0.5),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: MemoraTheme.primaryPink, width: 2),
                      ),
                      errorText: otpError,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: resendCountdown > 0
                          ? null
                          : () async {
                              await EmailService.resendOtp(
                                email: account.email,
                                recipientName: account.name,
                              );
                              setSheetState(() {
                                resendCountdown = 60;
                                otpError = null;
                              });
                              if (!ctx.mounted) return;
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(
                                  content: Text('Kode OTP baru telah dikirimkan ke $destination!'),
                                  backgroundColor: MemoraTheme.primaryDarkPink,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                      icon: Icon(
                        Icons.refresh_rounded,
                        size: 16,
                        color: resendCountdown > 0 ? Colors.grey : MemoraTheme.primaryPink,
                      ),
                      label: Text(
                        resendCountdown > 0 ? 'Kirim Ulang OTP ($resendCountdown detik)' : 'Kirim Ulang Kode OTP',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: resendCountdown > 0 ? Colors.grey : MemoraTheme.primaryPink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: isVerifying
                          ? null
                          : () async {
                              final code = otpController.text.trim();
                              if (code.isEmpty) {
                                setSheetState(() {
                                  otpError = 'Masukkan kode OTP 6 digit';
                                });
                                return;
                              }

                              setSheetState(() {
                                isVerifying = true;
                                otpError = null;
                              });

                              final isValid = await EmailService.verifyOtpAsync(
                                email: account.email,
                                inputOtp: code,
                              );

                              if (!isValid) {
                                if (!ctx.mounted) return;
                                setSheetState(() {
                                  isVerifying = false;
                                  otpError = 'Kode OTP salah. Periksa kode di email Anda.';
                                });
                                return;
                              }

                              await UserStorageService.completeLogin(account);
                              countdownTimer?.cancel();

                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);

                              if (mounted) {
                                _showSuccessLoginSnackbar(account.name);
                                widget.onLoginSuccess();
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: MemoraTheme.primaryPink,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      ),
                      child: isVerifying
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : Text(
                              'Verifikasi & Masuk Sekarang',
                              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ).whenComplete(() {
      countdownTimer?.cancel();
    });
  }

  /// Fallback jika pemilih akun Google sistem tidak tersedia:
  /// tampilkan akun terdaftar agar pengguna tidak perlu mengetik ulang email (langsung masuk ke password + OTP),
  /// atau masukkan email lain untuk cek pendaftaran / arahkan ke halaman Daftar.
  void _showDirectGoogleEmailCheckModal([String? initialEmail]) {
    final registeredAccounts = UserStorageService.allAccounts;
    final emailCtrl = TextEditingController(text: initialEmail ?? '');
    bool showEmailInput = registeredAccounts.isEmpty || (initialEmail != null && initialEmail.isNotEmpty);
    String? localError;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Container(
            padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: MemoraTheme.softPinkBg,
                          shape: BoxShape.circle,
                          border: Border.all(color: MemoraTheme.borderPink),
                        ),
                        child: const Icon(Icons.account_circle_outlined, color: MemoraTheme.primaryPink, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pilih Akun Google',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: MemoraTheme.textDark,
                              ),
                            ),
                            Text(
                              registeredAccounts.isNotEmpty && !showEmailInput
                                  ? 'Pilih akun terdaftar untuk langsung masukkan password & OTP'
                                  : 'Masukkan email Google Anda untuk melanjutkan',
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                color: MemoraTheme.textMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (registeredAccounts.isNotEmpty && !showEmailInput) ...[
                    ...registeredAccounts.map((acc) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.pop(ctx);
                            _showGooglePasswordVerificationModal(acc);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: MemoraTheme.softPinkBg.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: MemoraTheme.borderPink),
                            ),
                            child: Row(
                              children: [
                                MemoraAvatar(
                                  avatarUrl: acc.avatarUrl,
                                  radius: 20,
                                  borderWidth: 1.5,
                                  borderColor: MemoraTheme.primaryPink,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${acc.name} (@${acc.username})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: MemoraTheme.textDark,
                                        ),
                                      ),
                                      Text(
                                        acc.email,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: MemoraTheme.primaryDarkPink,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14,
                                  color: MemoraTheme.primaryDarkPink,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: () {
                        setModalState(() {
                          showEmailInput = true;
                        });
                      },
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 18, color: MemoraTheme.primaryPink),
                      label: Text(
                        'Gunakan Email Google Lain / Daftar Baru',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: MemoraTheme.primaryDarkPink,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: MemoraTheme.borderPink),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ] else ...[
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: 'Alamat Email Google (Gmail)',
                        hintText: 'nama@gmail.com',
                        prefixIcon: const Icon(Icons.email_outlined, color: MemoraTheme.primaryPink),
                        filled: true,
                        fillColor: MemoraTheme.softPinkBg.withValues(alpha: 0.5),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: MemoraTheme.primaryPink, width: 2),
                        ),
                        errorText: localError,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 50,
                      child: FilledButton(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final raw = emailCtrl.text.trim().toLowerCase();
                                if (raw.isEmpty || !raw.contains('@') || !raw.contains('.')) {
                                  setModalState(() {
                                    localError = 'Masukkan alamat email Google yang valid';
                                  });
                                  return;
                                }
                                setModalState(() {
                                  isSubmitting = true;
                                  localError = null;
                                });

                                final account = await UserStorageService.findAccountByEmail(raw);
                                if (!ctx.mounted) return;
                                Navigator.pop(ctx);

                                if (account == null) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Email $raw belum terdaftar. Silakan lengkapi pendaftaran akun',
                                        style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
                                      ),
                                      backgroundColor: MemoraTheme.primaryDarkPink,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                  widget.onGoToRegister(raw, raw.split('@').first);
                                } else {
                                  _showGooglePasswordVerificationModal(account);
                                }
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: MemoraTheme.primaryPink,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Text(
                                'Lanjutkan',
                                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                    if (registeredAccounts.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            showEmailInput = false;
                            localError = null;
                          });
                        },
                        child: Text(
                          'Kembali ke daftar akun terdaftar',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: MemoraTheme.primaryPink,
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSuccessLoginSnackbar(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Berhasil masuk sebagai $name! Selamat datang di Memora',
                style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: MemoraTheme.primaryDarkPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MemoraTheme.softPinkBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // App Brand Logo & Name
                  const ModernReveal(
                    duration: Duration(milliseconds: 580),
                    beginScale: 0.88,
                    child: Center(
                      child: MemoraLogo(
                        size: 95,
                        showTagline: false,
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Photo Booth & Memory Gallery',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.caveat(
                      fontSize: 18,
                      color: MemoraTheme.textMedium,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Card Container for Form
                  ModernReveal(
                    delay: const Duration(milliseconds: 110),
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: MemoraTheme.borderPink, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.shade50.withValues(alpha: 0.8),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Masuk Akun Memora',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: MemoraTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Masukkan username, email, atau no. HP dan password akun Anda',
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            color: MemoraTheme.textMedium,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Error Banner
                        if (_errorMessage != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline_rounded, color: Colors.red.shade600, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: GoogleFonts.nunito(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red.shade800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Username / Email / No. HP Field
                        Text(
                          'Username / Email / No. HP',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: MemoraTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _identifierController,
                          keyboardType: TextInputType.text,
                          decoration: InputDecoration(
                            hintText: 'Username, email, atau no. HP',
                            prefixIcon: const Icon(Icons.person_outline_rounded, color: MemoraTheme.primaryPink),
                            filled: true,
                            fillColor: MemoraTheme.softPinkBg.withValues(alpha: 0.5),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: MemoraTheme.borderPink),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: MemoraTheme.borderPink.withValues(alpha: 0.6)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: MemoraTheme.primaryPink, width: 1.8),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Harap masukkan username, email, atau no. HP';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // Password Field
                        Text(
                          'Password',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: MemoraTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            hintText: 'Masukkan password Anda',
                            prefixIcon: const Icon(Icons.lock_outline_rounded, color: MemoraTheme.primaryPink),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                                color: MemoraTheme.textMedium,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            filled: true,
                            fillColor: MemoraTheme.softPinkBg.withValues(alpha: 0.5),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: MemoraTheme.borderPink),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: MemoraTheme.borderPink.withValues(alpha: 0.6)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: MemoraTheme.primaryPink, width: 1.8),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password tidak boleh kosong';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // Submit Button
                        SmoothClick(
                          onTap: _isLoading ? null : _handleLogin,
                          child: Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [MemoraTheme.primaryLightPink, MemoraTheme.primaryPink],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: [
                                BoxShadow(
                                  color: MemoraTheme.primaryPink.withValues(alpha: 0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                                    )
                                  : Text(
                                      'Masuk Sekarang',
                                      style: GoogleFonts.poppins(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Or divider
                        Row(
                          children: [
                            Expanded(child: Divider(color: MemoraTheme.borderPink.withValues(alpha: 0.6))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                'atau masuk dengan',
                                style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  color: MemoraTheme.textMedium,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: MemoraTheme.borderPink.withValues(alpha: 0.6))),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // Google Sign-In Button with SmoothClick
                        SmoothClick(
                          onTap: (_isLoading || _isGoogleLoading) ? null : _handleGoogleSignIn,
                          child: Container(
                            width: double.infinity,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(color: MemoraTheme.borderPink, width: 1.2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.pink.shade50.withValues(alpha: 0.5),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _isGoogleLoading
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.redAccent,
                                          ),
                                        )
                                      : Container(
                                          width: 24,
                                          height: 24,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white,
                                          ),
                                          child: const Center(
                                            child: Text(
                                              'G',
                                              style: TextStyle(
                                                color: Colors.redAccent,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      _isGoogleLoading
                                          ? 'Menghubungkan Google...'
                                          : 'Masuk dengan Google',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: MemoraTheme.textDark,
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
                  ),
                  ),

                  const SizedBox(height: 20),

                  // Register Link
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Belum memiliki akun? ',
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          color: MemoraTheme.textMedium,
                        ),
                      ),
                      SmoothClick(
                        onTap: () => widget.onGoToRegister(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: Text(
                            'Daftar di sini',
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: MemoraTheme.primaryPink,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
