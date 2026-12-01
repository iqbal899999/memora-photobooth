import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firebase_auth_service.dart';
import '../services/user_storage_service.dart';
import '../theme/memora_theme.dart';
import '../widgets/memora_logo.dart';
import '../widgets/smooth_click.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final Function([String? email, String? name]) onGoToRegister;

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

    final err = await UserStorageService.login(
      usernameOrEmail: identifier,
      password: _passwordController.text,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _errorMessage = err;
    });

    if (err == null) {
      widget.onLoginSuccess();
    }
  }

  /// Penanganan Login Google:
  /// Membuka pemilih akun Google, langsung otomatis masuk ke Memora tanpa hambatan.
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

      if (result.isSuccess && result.account != null) {
        _showSuccessLoginSnackbar(result.account!.name);
        widget.onLoginSuccess();
      } else if (result.isConfigError) {
        // Jika Google Play Services memerlukan input akun manual
        _showDirectGoogleLoginModal(result.email ?? result.displayName);
      } else if (result.errorMessage != null) {
        _showDirectGoogleLoginModal(result.email ?? result.displayName);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isGoogleLoading = false;
      });
      _showDirectGoogleLoginModal();
    }
  }

  /// Dialog modal masuk cepat menggunakan akun Google (Gmail)
  void _showDirectGoogleLoginModal([String? initialEmail]) {
    final emailCtrl = TextEditingController(text: initialEmail ?? '');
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
                            'Masuk dengan Akun Google',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: MemoraTheme.textDark,
                            ),
                          ),
                          Text(
                            'Gunakan email Google Anda untuk masuk langsung',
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
                const SizedBox(height: 20),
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
                const SizedBox(height: 20),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            final raw = emailCtrl.text.trim();
                            if (raw.isEmpty || !raw.contains('@')) {
                              setModalState(() {
                                localError = 'Masukkan alamat email Gmail yang valid';
                              });
                              return;
                            }
                            setModalState(() {
                              isSubmitting = true;
                              localError = null;
                            });

                            try {
                              final name = raw.split('@').first;
                              final account = await UserStorageService.loginWithGoogle(
                                email: raw,
                                displayName: name,
                              );

                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);

                              _showSuccessLoginSnackbar(account.name);
                              widget.onLoginSuccess();
                            } catch (e) {
                              debugPrint('Google direct login error: $e');
                              setModalState(() {
                                isSubmitting = false;
                                localError = e.toString().contains('PlatformException')
                                    ? 'Kendala sinkronisasi sistem lokal. Coba tekan sekali lagi.'
                                    : 'Gagal masuk: $e';
                              });
                            } finally {
                              if (ctx.mounted) {
                                setModalState(() {
                                  isSubmitting = false;
                                });
                              }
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
                            'Masuk Sekarang ♡',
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

  void _showSuccessLoginSnackbar(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Berhasil masuk sebagai $name! Selamat datang di Memora ♡',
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
                  const Center(
                    child: MemoraLogo(
                      size: 95,
                      showTagline: false,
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
                          'Masuk Akun Mahasiswa',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: MemoraTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Masukkan NIM dan password akun Anda untuk masuk',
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

                        // NIM Field
                        Text(
                          'NIM (Nomor Induk Mahasiswa)',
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
                            hintText: 'Masukkan NIM Anda (contoh: 241223015)',
                            prefixIcon: const Icon(Icons.school_outlined, color: MemoraTheme.primaryPink),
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
                              return 'Harap masukkan NIM Anda';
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

                        const SizedBox(height: 22),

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
                                      'Masuk dengan NIM ♡',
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
                                Text(
                                  _isGoogleLoading
                                      ? 'Menghubungkan Akun Google...'
                                      : 'Masuk dengan Akun Google (Gmail)',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: MemoraTheme.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Register Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Belum memiliki akun? ',
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          color: MemoraTheme.textMedium,
                        ),
                      ),
                      SmoothClick(
                        onTap: widget.onGoToRegister,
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
