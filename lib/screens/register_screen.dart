import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/camera_helper.dart';
import '../services/email_service.dart';
import '../services/user_storage_service.dart';
import '../theme/memora_theme.dart';
import '../widgets/memora_avatar.dart';
import '../widgets/smooth_click.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback onRegisterSuccess;
  final VoidCallback onGoToLogin;
  final String? initialEmail;
  final String? initialName;

  const RegisterScreen({
    super.key,
    required this.onRegisterSuccess,
    required this.onGoToLogin,
    this.initialEmail,
    this.initialName,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  // Controller input form registrasi
  final _nimController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSendingOtp = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null && widget.initialEmail!.isNotEmpty) {
      _emailController.text = widget.initialEmail!;
    }
    if (widget.initialName != null && widget.initialName!.isNotEmpty) {
      _nameController.text = widget.initialName!;
    }
  }

  @override
  void dispose() {
    _nimController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Menangani proses registrasi akun baru dan pengiriman OTP
  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = 'Konfirmasi password tidak cocok dengan password';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _isSendingOtp = true;
    });

    final email = _emailController.text.trim();
    final nim = _nimController.text.trim();
    final studentName = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : 'Mahasiswa ($nim)';

    try {
      // Mengirimkan kode OTP verifikasi ke email
      final delivery = await EmailService.sendOtpToEmail(
        email: email,
        recipientName: studentName,
      );

      if (!mounted) return;

      setState(() {
        _isSendingOtp = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.mark_email_read_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kode OTP berhasil dikirim ke $email! Cek kotak masuk Anda ♡',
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

      // Menampilkan modal verifikasi OTP
      _showOtpAndProfileSheet(delivery.otp);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSendingOtp = false;
        _errorMessage = 'Gagal mengirim OTP ke email: $e';
      });
    }
  }

  void _showOtpAndProfileSheet(String _) {
    final otpController = TextEditingController();
    String selectedAvatar = 'assets/images/memora_icon.png';
    String? otpError;
    bool isVerifying = false;
    int resendCountdown = 60;
    Timer? countdownTimer;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          // Inisialisasi countdown jika belum berjalan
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
            padding: EdgeInsets.fromLTRB(22, 16, 22, MediaQuery.of(ctx).viewInsets.bottom + 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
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

                  // Header Icon & Title
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: MemoraTheme.softPinkBg,
                          shape: BoxShape.circle,
                          border: Border.all(color: MemoraTheme.borderPink),
                        ),
                        child: const Icon(Icons.mark_email_unread_rounded, color: MemoraTheme.primaryPink, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verifikasi Kode OTP Email',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: MemoraTheme.textDark,
                              ),
                            ),
                            Text(
                              'Kode telah dikirim ke alamat email Anda',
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

                  const SizedBox(height: 14),

                  // Highlight Alamat Email Tujuan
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
                                'NIM: ${_nimController.text.trim()} • Kirim ke Gmail:',
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  color: MemoraTheme.textMedium,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                _emailController.text.trim(),
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: MemoraTheme.primaryDarkPink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.green.shade300),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded, size: 14, color: Colors.green.shade700),
                              const SizedBox(width: 4),
                              Text(
                                'Terkirim',
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Instruksi Buka Aplikasi Gmail Langsung
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.shade600,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.mark_email_read_rounded, color: Colors.white, size: 16),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cek Aplikasi Gmail Anda',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Buka aplikasi Gmail pada perangkat Anda, periksa folder Kotak Masuk (Inbox) atau folder Spam/Promosi, lalu masukkan 6 digit kode OTP di bawah ini.',
                                style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  color: Colors.green.shade900.withValues(alpha: 0.8),
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.amber.shade300),
                                ),
                                child: Text(
                                  '💡 Tips: Cek folder SPAM / Sampah di Gmail jika email belum masuk di tab Utama.',
                                  style: GoogleFonts.nunito(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.amber.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Timer Countdown Visual (60 Detik)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: resendCountdown > 10
                            ? MemoraTheme.softPinkBg.withValues(alpha: 0.5)
                            : Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: resendCountdown > 10
                              ? MemoraTheme.borderPink
                              : Colors.orange.shade300,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 18,
                            color: resendCountdown > 10
                                ? MemoraTheme.primaryPink
                                : Colors.orange.shade800,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            resendCountdown > 0
                                ? 'Waktu tersisa: $resendCountdown detik'
                                : 'Kode telah kedaluwarsa',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: resendCountdown > 10
                                  ? MemoraTheme.primaryDarkPink
                                  : Colors.orange.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Input Field OTP 6 Digit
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

                  // Tombol Kirim Ulang OTP dengan Countdown 60 detik
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: resendCountdown > 0
                          ? null
                          : () async {
                              final currentName = _nameController.text.trim().isNotEmpty
                                  ? _nameController.text.trim()
                                  : 'Mahasiswa (${_nimController.text.trim()})';
                              await EmailService.resendOtp(
                                email: _emailController.text.trim(),
                                recipientName: currentName,
                              );
                              setSheetState(() {
                                resendCountdown = 60;
                                otpError = null;
                              });
                              if (!ctx.mounted) return;
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(
                                  content: Text('Kode OTP baru telah dikirimkan ke ${_emailController.text.trim()}!'),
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
                        resendCountdown > 0
                            ? 'Kirim Ulang OTP ($resendCountdown detik)'
                            : 'Kirim Ulang Kode OTP',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: resendCountdown > 0 ? Colors.grey : MemoraTheme.primaryPink,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Profile Avatar Selector (Pilih dari Galeri HP - Tanpa Foto Pembuat)
                  Text(
                    'Pilih Foto Profil Anda:',
                    style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: MemoraTheme.textDark),
                  ),
                  const SizedBox(height: 10),

                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () async {
                            final dataUrl = await CameraHelper.pickLocalImage();
                            if (dataUrl != null) {
                              setSheetState(() {
                                selectedAvatar = dataUrl;
                              });
                            }
                          },
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              MemoraAvatar(
                                avatarUrl: selectedAvatar,
                                radius: 38,
                                borderWidth: 3,
                                borderColor: MemoraTheme.primaryPink,
                              ),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: MemoraTheme.primaryPink,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(Icons.add_a_photo_rounded, size: 14, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final dataUrl = await CameraHelper.pickLocalImage();
                            if (dataUrl != null) {
                              setSheetState(() {
                                selectedAvatar = dataUrl;
                              });
                            }
                          },
                          icon: const Icon(Icons.photo_library_rounded, size: 16, color: MemoraTheme.primaryPink),
                          label: Text(
                            'Pilih dari Galeri HP',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: MemoraTheme.primaryDarkPink,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: MemoraTheme.primaryPink),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Confirm and Verify Button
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

                              try {
                                final email = _emailController.text.trim();
                                final isValid = await EmailService.verifyOtpAsync(email: email, inputOtp: code);

                                if (!isValid) {
                                  setSheetState(() {
                                    isVerifying = false;
                                    otpError = 'Kode OTP salah. Periksa kode di aplikasi email Anda.';
                                  });
                                  return;
                                }

                                // Simpan akun mahasiswa ke sistem lokal
                                final studentName = _nameController.text.trim().isNotEmpty
                                    ? _nameController.text.trim()
                                    : 'Mahasiswa (${_nimController.text.trim()})';

                                final localErr = await UserStorageService.register(
                                  email: email,
                                  password: _passwordController.text,
                                  username: _nimController.text.trim(),
                                  name: studentName,
                                );

                                if (localErr != null) {
                                  setSheetState(() {
                                    isVerifying = false;
                                    otpError = localErr;
                                  });
                                  return;
                                }

                                // Pasang foto profil yang dipilih
                                await UserStorageService.updateCurrentAccount(
                                  avatarUrl: selectedAvatar,
                                  name: studentName,
                                  username: _nimController.text.trim(),
                                );

                                countdownTimer?.cancel();

                                if (!ctx.mounted) return;
                                Navigator.pop(ctx);

                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Akun NIM ${_nimController.text.trim()} berhasil diverifikasi! Selamat datang di Memora ♡'),
                                      backgroundColor: MemoraTheme.primaryDarkPink,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                  widget.onRegisterSuccess();
                                }
                              } catch (e) {
                                debugPrint('[RegisterScreen] Error verifying OTP: $e');
                                setSheetState(() {
                                  isVerifying = false;
                                  otpError = e.toString().contains('PlatformException')
                                      ? 'Kendala sinkronisasi sistem lokal. Coba tekan sekali lagi.'
                                      : 'Terjadi kesalahan: $e';
                                });
                              } finally {
                                if (ctx.mounted) {
                                  setSheetState(() {
                                    isVerifying = false;
                                  });
                                }
                              }
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: MemoraTheme.primaryPink,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        elevation: 3,
                      ),
                      child: isVerifying
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : Text(
                              'Verifikasi & Masuk Sekarang ♡',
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
                  // Back to Login icon
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SmoothClick(
                      onTap: widget.onGoToLogin,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: MemoraTheme.borderPink.withValues(alpha: 0.8)),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: MemoraTheme.textDark),
                      ),
                    ),
                  ),

                  // Brand Icon & Title
                  Center(
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [MemoraTheme.primaryLightPink, MemoraTheme.primaryPink],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: MemoraTheme.primaryPink.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.mark_email_read_rounded,
                          size: 36,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Daftar dengan Email',
                        style: GoogleFonts.sniglet(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: MemoraTheme.primaryDarkPink,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        '♡',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: MemoraTheme.primaryPink,
                        ),
                      ),
                    ],
                  ),

                  Text(
                    'Kode OTP akan langsung dikirim ke email yang dimasukkan',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: MemoraTheme.textMedium,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Card Container for Form
                  Container(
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
                          'Pendaftaran Akun Mahasiswa',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: MemoraTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Daftarkan NIM dan email Gmail aktif untuk menerima kode OTP',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            color: MemoraTheme.textMedium,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Error Banner
                        if (_errorMessage != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(12),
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

                        // 1. NIM Mahasiswa
                        _buildLabel('NIM (Nomor Induk Mahasiswa)'),
                        TextFormField(
                          controller: _nimController,
                          keyboardType: TextInputType.text,
                          decoration: _inputDecoration(
                            hint: 'Masukkan NIM Anda (contoh: 241223015)',
                            icon: Icons.school_outlined,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'NIM wajib diisi';
                            }
                            if (value.trim().length < 3) {
                              return 'NIM minimal 3 karakter';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // 2. Nama Lengkap Mahasiswa
                        _buildLabel('Nama Lengkap Mahasiswa'),
                        TextFormField(
                          controller: _nameController,
                          keyboardType: TextInputType.name,
                          decoration: _inputDecoration(
                            hint: 'Contoh: Iqbal Tio Rivana',
                            icon: Icons.person_outline_rounded,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nama lengkap wajib diisi';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // 3. Email Gmail Aktif (Untuk OTP)
                        _buildLabel('Alamat Email (Gmail Aktif)'),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: _inputDecoration(
                            hint: 'Contoh: nama@gmail.com',
                            icon: Icons.alternate_email_rounded,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email wajib diisi';
                            }
                            if (!value.contains('@') || !value.contains('.')) {
                              return 'Format email tidak valid (contoh: nama@gmail.com)';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // 3. Password Field
                        _buildLabel('Password'),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: _inputDecoration(
                            hint: 'Minimal 6 karakter',
                            icon: Icons.lock_outline_rounded,
                            suffix: IconButton(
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
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password wajib diisi';
                            }
                            if (value.length < 6) {
                              return 'Password minimal 6 karakter';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 14),

                        // 4. Confirm Password Field
                        _buildLabel('Konfirmasi Password'),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          decoration: _inputDecoration(
                            hint: 'Ulangi password di atas',
                            icon: Icons.lock_reset_rounded,
                            suffix: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                                color: MemoraTheme.textMedium,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword = !_obscureConfirmPassword;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Konfirmasi password wajib diisi';
                            }
                            if (value != _passwordController.text) {
                              return 'Password konfirmasi tidak cocok';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 22),

                        // Submit Button
                        SmoothClick(
                          onTap: _isSendingOtp ? null : _handleRegister,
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
                              child: _isSendingOtp
                                  ? const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          'Mengirim OTP ke Email...',
                                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    )
                                  : Text(
                                      'Daftar NIM & Kirim Kode OTP Gmail ♡',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Already have account link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah memiliki akun? ',
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          color: MemoraTheme.textMedium,
                        ),
                      ),
                      SmoothClick(
                        onTap: widget.onGoToLogin,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: Text(
                            'Masuk di sini',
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

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: MemoraTheme.textDark,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint, required IconData icon, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: MemoraTheme.primaryPink, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: MemoraTheme.softPinkBg.withValues(alpha: 0.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
    );
  }
}
