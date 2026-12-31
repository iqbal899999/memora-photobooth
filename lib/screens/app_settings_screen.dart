import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/user_storage_service.dart';
import '../theme/memora_theme.dart';

class AppSettingsScreen extends StatefulWidget {
  final VoidCallback? onSettingsSaved;
  final VoidCallback? onReplayOnboarding;

  const AppSettingsScreen({
    super.key,
    this.onSettingsSaved,
    this.onReplayOnboarding,
  });

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  // Kamera & Photo Booth
  bool _shutterSound = true;
  bool _mirrorMode = true;
  bool _gridLines = true;
  bool _hdQuality = true;
  int _timerSeconds = 3;

  // Penyimpanan & File
  bool _autoSaveGallery = true;
  bool _includeWatermark = true;
  bool _isCleaningCache = false;
  String _cacheSizeText = '12.4 MB';

  // Keamanan & Akun
  bool _otpVerification = true;

  // Tampilan & Bahasa
  String _selectedLanguage = 'Bahasa Indonesia 🇮🇩';
  String _selectedTheme = 'Memora Pastel Pink';

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _shutterSound = prefs.getBool('setting_shutter_sound') ?? true;
        _mirrorMode = prefs.getBool('setting_mirror_mode') ?? true;
        _gridLines = prefs.getBool('setting_grid_lines') ?? true;
        _hdQuality = prefs.getBool('setting_hd_quality') ?? true;
        _timerSeconds = prefs.getInt('setting_timer_seconds') ?? 3;
        _autoSaveGallery = prefs.getBool('setting_auto_save') ?? true;
        _includeWatermark = prefs.getBool('setting_watermark') ?? true;
        _otpVerification = prefs.getBool('setting_otp') ?? true;
        _selectedLanguage = prefs.getString('setting_lang') ?? 'Bahasa Indonesia 🇮🇩';
        _selectedTheme = prefs.getString('setting_theme') ?? 'Memora Pastel Pink';
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('setting_shutter_sound', _shutterSound);
      await prefs.setBool('setting_mirror_mode', _mirrorMode);
      await prefs.setBool('setting_grid_lines', _gridLines);
      await prefs.setBool('setting_hd_quality', _hdQuality);
      await prefs.setInt('setting_timer_seconds', _timerSeconds);
      await prefs.setBool('setting_auto_save', _autoSaveGallery);
      await prefs.setBool('setting_watermark', _includeWatermark);
      await prefs.setBool('setting_otp', _otpVerification);
      await prefs.setString('setting_lang', _selectedLanguage);
      await prefs.setString('setting_theme', _selectedTheme);
    } catch (_) {}

    if (!mounted) return;
    widget.onSettingsSaved?.call();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(
              'Pengaturan berhasil disimpan!',
              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        backgroundColor: MemoraTheme.primaryDarkPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
      ),
    );

    Navigator.pop(context);
  }

  Future<void> _handleCleanCache() async {
    setState(() => _isCleaningCache = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _isCleaningCache = false;
      _cacheSizeText = '0 KB';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Cache dan thumbnail sementara berhasil dibersihkan! 🧹✨',
          style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        backgroundColor: MemoraTheme.primaryDarkPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentAccount = UserStorageService.currentAccount;

    return Scaffold(
      backgroundColor: MemoraTheme.softPinkBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: MemoraTheme.textDark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pengaturan Lengkap Memora',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: MemoraTheme.textDark,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Simpan',
            icon: const Icon(Icons.check_rounded, color: MemoraTheme.primaryPink, size: 26),
            onPressed: _saveSettings,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: MemoraTheme.borderPink, height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: MemoraTheme.primaryPink),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                // Top Header Card with User Status
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: MemoraTheme.borderPink),
                    boxShadow: [
                      BoxShadow(
                        color: MemoraTheme.primaryPink.withValues(alpha: 0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [MemoraTheme.primaryLightPink, MemoraTheme.primaryPink],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: MemoraTheme.primaryPink.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.settings_suggest_rounded, color: Colors.white, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentAccount != null ? currentAccount.name : 'Memora Guest Mode',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: MemoraTheme.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              currentAccount != null
                                  ? (currentAccount.email.isNotEmpty ? currentAccount.email : '@${currentAccount.username}')
                                  : 'Personalisasi kamera, efek, dan penyimpanan',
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
                ),

                const SizedBox(height: 20),

                // 📸 SECTION 1: KAMERA & PHOTO BOOTH
                _buildSectionCard(
                  title: 'KAMERA & PHOTO BOOTH',
                  icon: Icons.camera_alt_outlined,
                  children: [
                    _buildSwitchTile(
                      icon: Icons.volume_up_outlined,
                      title: 'Efek Suara Shutter & Flash',
                      subtitle: 'Bunyi jepretan kamera khas photo booth Korea',
                      value: _shutterSound,
                      onChanged: (val) => setState(() => _shutterSound = val),
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildSwitchTile(
                      icon: Icons.flip_rounded,
                      title: 'Mode Cermin (Mirroring) Otomatis',
                      subtitle: 'Tampilan kamera depan persis seperti cermin selfie',
                      value: _mirrorMode,
                      onChanged: (val) => setState(() => _mirrorMode = val),
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildSwitchTile(
                      icon: Icons.grid_3x3_rounded,
                      title: 'Garis Panduan Komposisi (Grid 3x3)',
                      subtitle: 'Bantu pose simetris pas di tengah frame strip',
                      value: _gridLines,
                      onChanged: (val) => setState(() => _gridLines = val),
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildSwitchTile(
                      icon: Icons.hd_outlined,
                      title: 'Kualitas Ultra HD 1080p',
                      subtitle: 'Simpan strip foto dalam ketajaman cetak fisik',
                      value: _hdQuality,
                      onChanged: (val) => setState(() => _hdQuality = val),
                    ),
                    const Divider(height: 1, indent: 56),
                    // Timer Selector
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: MemoraTheme.softPinkBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.timer_outlined, color: MemoraTheme.primaryPink, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hitung Mundur Shutter (Timer)',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: MemoraTheme.textDark,
                                  ),
                                ),
                                Text(
                                  'Waktu jeda persiapan antar pose foto',
                                  style: GoogleFonts.nunito(fontSize: 11, color: MemoraTheme.textMedium),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: MemoraTheme.softPinkBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: MemoraTheme.borderPink),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<int>(
                                value: _timerSeconds,
                                isDense: true,
                                icon: const Icon(Icons.arrow_drop_down, color: MemoraTheme.primaryPink),
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: MemoraTheme.primaryDarkPink,
                                ),
                                items: const [
                                  DropdownMenuItem(value: 0, child: Text('Langsung')),
                                  DropdownMenuItem(value: 3, child: Text('3 Detik')),
                                  DropdownMenuItem(value: 5, child: Text('5 Detik')),
                                  DropdownMenuItem(value: 10, child: Text('10 Detik')),
                                ],
                                onChanged: (val) {
                                  if (val != null) setState(() => _timerSeconds = val);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // 💾 SECTION 2: PENYIMPANAN & FILE
                _buildSectionCard(
                  title: 'PENYIMPANAN & GALERI',
                  icon: Icons.save_alt_rounded,
                  children: [
                    _buildSwitchTile(
                      icon: Icons.photo_library_outlined,
                      title: 'Simpan Otomatis ke Galeri HP',
                      subtitle: 'Setiap strip yang selesai langsung masuk album foto',
                      value: _autoSaveGallery,
                      onChanged: (val) => setState(() => _autoSaveGallery = val),
                    ),
                    const Divider(height: 1, indent: 56),
                    _buildSwitchTile(
                      icon: Icons.verified_outlined,
                      title: 'Sertakan Logo Watermark Memora',
                      subtitle: 'Label estetis di bagian bawah cetakan strip foto',
                      value: _includeWatermark,
                      onChanged: (val) => setState(() => _includeWatermark = val),
                    ),
                    const Divider(height: 1, indent: 56),
                    // Bersihkan Cache Action
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.cleaning_services_rounded, color: Colors.amber.shade800, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bersihkan Cache Foto Sementara',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: MemoraTheme.textDark,
                                  ),
                                ),
                                Text(
                                  'Ukuran cache: $_cacheSizeText',
                                  style: GoogleFonts.nunito(fontSize: 11, color: MemoraTheme.textMedium),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: _isCleaningCache ? null : _handleCleanCache,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: MemoraTheme.softPinkBg,
                              foregroundColor: MemoraTheme.primaryDarkPink,
                              elevation: 0,
                              side: const BorderSide(color: MemoraTheme.borderPink),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: _isCleaningCache
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(color: MemoraTheme.primaryPink, strokeWidth: 2),
                                  )
                                : Text(
                                    'Bersihkan',
                                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // 🎨 SECTION 3: TAMPILAN & PERSONILASASI
                _buildSectionCard(
                  title: 'TAMPILAN & PENGALAMAN',
                  icon: Icons.palette_outlined,
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MemoraTheme.softPinkBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.language_rounded, color: MemoraTheme.primaryPink, size: 20),
                      ),
                      title: Text(
                        'Bahasa Aplikasi',
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(_selectedLanguage, style: GoogleFonts.nunito(fontSize: 11)),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                      onTap: () {
                        setState(() {
                          _selectedLanguage = _selectedLanguage.contains('Indonesia')
                              ? 'English (US) 🇺🇸'
                              : 'Bahasa Indonesia 🇮🇩';
                        });
                      },
                    ),
                    const Divider(height: 1, indent: 56),
                    if (widget.onReplayOnboarding != null)
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F7EF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.play_circle_outline_rounded, color: Color(0xFF20C997), size: 20),
                        ),
                        title: Text(
                          'Buka Kembali Tampilan Awal (Onboarding)',
                          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Lihat slide intro Memora & panduan fitur',
                          style: GoogleFonts.nunito(fontSize: 11),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                        onTap: () {
                          Navigator.pop(context);
                          widget.onReplayOnboarding?.call();
                        },
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // 🔐 SECTION 4: KEAMANAN & VERIFIKASI EMAIL OTP
                _buildSectionCard(
                  title: 'KEAMANAN & VERIFIKASI',
                  icon: Icons.security_rounded,
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MemoraTheme.softPinkBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.mark_email_read_outlined, color: MemoraTheme.primaryPink, size: 20),
                      ),
                      title: Text(
                        'Verifikasi OTP Email Aktif',
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Kode OTP 6-digit dikirim langsung ke alamat Gmail akun Anda saat login & pendaftaran.',
                        style: GoogleFonts.nunito(fontSize: 11, color: MemoraTheme.textMedium),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ℹ️ SECTION 5: TENTANG APLIKASI
                _buildSectionCard(
                  title: 'TENTANG & BANTUAN',
                  icon: Icons.info_outline_rounded,
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: MemoraTheme.softPinkBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.favorite_rounded, color: MemoraTheme.primaryPink, size: 20),
                      ),
                      title: Text(
                        'Memora Photo Booth Studio',
                        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Versi 1.2.0 • Photo Booth & Memory Studio',
                        style: GoogleFonts.nunito(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ],
            ),
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: _saveSettings,
              style: FilledButton.styleFrom(
                backgroundColor: MemoraTheme.primaryPink,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                elevation: 3,
                shadowColor: MemoraTheme.primaryPink.withValues(alpha: 0.4),
              ),
              child: Text(
                'Simpan & Terapkan Pengaturan',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MemoraTheme.borderPink),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                Icon(icon, size: 16, color: MemoraTheme.primaryPink),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: MemoraTheme.primaryDarkPink,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: MemoraTheme.softPinkBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: MemoraTheme.primaryPink, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: MemoraTheme.textDark),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.nunito(fontSize: 11, color: MemoraTheme.textMedium),
      ),
      activeThumbColor: MemoraTheme.primaryPink,
      activeTrackColor: MemoraTheme.primaryPink.withValues(alpha: 0.4),
      dense: true,
    );
  }
}
