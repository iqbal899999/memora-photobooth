import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/memora_theme.dart';

class CameraSettingsData {
  int countdownDuration; // 0, 3, 5, 10
  bool isFrontCamera;
  bool isMirrorMode;
  bool showGridLines;
  bool shutterSound;
  bool hapticFeedback;
  bool saveOriginalPhotos;
  String resolution; // 'Medium (720p)', 'High (1080p)'

  CameraSettingsData({
    this.countdownDuration = 3,
    this.isFrontCamera = true,
    this.isMirrorMode = true,
    this.showGridLines = true,
    this.shutterSound = true,
    this.hapticFeedback = true,
    this.saveOriginalPhotos = true,
    this.resolution = 'High (1080p)',
  });

  CameraSettingsData copyWith({
    int? countdownDuration,
    bool? isFrontCamera,
    bool? isMirrorMode,
    bool? showGridLines,
    bool? shutterSound,
    bool? hapticFeedback,
    bool? saveOriginalPhotos,
    String? resolution,
  }) {
    return CameraSettingsData(
      countdownDuration: countdownDuration ?? this.countdownDuration,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      isMirrorMode: isMirrorMode ?? this.isMirrorMode,
      showGridLines: showGridLines ?? this.showGridLines,
      shutterSound: shutterSound ?? this.shutterSound,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      saveOriginalPhotos: saveOriginalPhotos ?? this.saveOriginalPhotos,
      resolution: resolution ?? this.resolution,
    );
  }
}

class CameraSettingsScreen extends StatefulWidget {
  final CameraSettingsData initialSettings;

  const CameraSettingsScreen({
    super.key,
    required this.initialSettings,
  });

  @override
  State<CameraSettingsScreen> createState() => _CameraSettingsScreenState();
}

class _CameraSettingsScreenState extends State<CameraSettingsScreen> {
  late CameraSettingsData _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings.copyWith();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141419),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E26),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context, _settings),
        ),
        title: Text(
          'Pengaturan Studio Booth',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, _settings);
            },
            child: Text(
              'Simpan',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: MemoraTheme.primaryPink,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        children: [
          // Section: Timer Hitung Mundur
          _buildSectionHeader('TIMER & HITUNG MUNDUR'),
          Container(
            decoration: _cardDecoration(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: MemoraTheme.primaryPink, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Durasi Timer per Pose',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Waktu persiapan sebelum jepretan otomatis',
                            style: GoogleFonts.nunito(fontSize: 12, color: Colors.white54),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _buildTimerOption(0, 'Instant'),
                    const SizedBox(width: 8),
                    _buildTimerOption(3, '3 Detik'),
                    const SizedBox(width: 8),
                    _buildTimerOption(5, '5 Detik'),
                    const SizedBox(width: 8),
                    _buildTimerOption(10, '10 Detik'),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Section: Kamera & Komposisi
          _buildSectionHeader('KAMERA & KOMPOSISI'),
          Container(
            decoration: _cardDecoration(),
            child: Column(
              children: [
                _buildSwitchTile(
                  icon: Icons.flip_camera_ios_outlined,
                  title: 'Cermin Kamera Depan (Mirror Selfie)',
                  subtitle: 'Hasil foto depan searah seperti melihat cermin',
                  value: _settings.isMirrorMode,
                  onChanged: (val) {
                    setState(() {
                      _settings.isMirrorMode = val;
                    });
                  },
                ),
                _divider(),
                _buildSwitchTile(
                  icon: Icons.grid_3x3_rounded,
                  title: 'Garis Kisi Panduan (Grid 3x3)',
                  subtitle: 'Membantu memposisikan kepala pas di tengah frame',
                  value: _settings.showGridLines,
                  onChanged: (val) {
                    setState(() {
                      _settings.showGridLines = val;
                    });
                  },
                ),
                _divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.high_quality_outlined, color: MemoraTheme.primaryPink, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kualitas Jepretan',
                              style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                            Text(
                              'Resolusi sensor kamera yang digunakan',
                              style: GoogleFonts.nunito(fontSize: 12, color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                      DropdownButton<String>(
                        value: _settings.resolution,
                        dropdownColor: const Color(0xFF282834),
                        underline: const SizedBox(),
                        icon: const Icon(Icons.arrow_drop_down, color: MemoraTheme.primaryPink),
                        items: ['Standar (480p)', 'Medium (720p)', 'High (1080p)'].map((e) {
                          return DropdownMenuItem<String>(
                            value: e,
                            child: Text(e, style: GoogleFonts.nunito(color: Colors.white, fontSize: 13)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _settings.resolution = val;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Section: Efek & Umpan Balik
          _buildSectionHeader('EFEK & SUARA'),
          Container(
            decoration: _cardDecoration(),
            child: Column(
              children: [
                _buildSwitchTile(
                  icon: Icons.volume_up_outlined,
                  title: 'Suara Shutter "Cekrek"',
                  subtitle: 'Efek suara kamera foto booth otentik saat jepret',
                  value: _settings.shutterSound,
                  onChanged: (val) {
                    setState(() {
                      _settings.shutterSound = val;
                    });
                  },
                ),
                _divider(),
                _buildSwitchTile(
                  icon: Icons.vibration_rounded,
                  title: 'Getaran Haptik Saat Hitung Mundur',
                  subtitle: 'Memberikan getaran setiap detik hitungan mundur',
                  value: _settings.hapticFeedback,
                  onChanged: (val) {
                    setState(() {
                      _settings.hapticFeedback = val;
                    });
                  },
                ),
                _divider(),
                _buildSwitchTile(
                  icon: Icons.save_alt_rounded,
                  title: 'Simpan Foto Asli ke Galeri HP',
                  subtitle: 'Menyimpan 4 jepretan mentah secara otomatis',
                  value: _settings.saveOriginalPhotos,
                  onChanged: (val) {
                    setState(() {
                      _settings.saveOriginalPhotos = val;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Section: Info Booth & Reset
          _buildSectionHeader('INFORMASI BOOTH'),
          Container(
            decoration: _cardDecoration(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildInfoRow('Engine Booth', 'Memora CameraX v2.4.0'),
                const SizedBox(height: 10),
                _buildInfoRow('Mode Frame', 'Life Four Cuts Korea (Haru Film)'),
                const SizedBox(height: 10),
                _buildInfoRow('Rasio Foto Sel', '3:4 Portrait Optimal'),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _settings = CameraSettingsData();
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Pengaturan dikembalikan ke setelan default ♡', style: GoogleFonts.nunito()),
                          backgroundColor: MemoraTheme.primaryDarkPink,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.white70),
                    label: Text(
                      'Kembalikan ke Setelan Awal',
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: const Color(0xFF1E1E26),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: MemoraTheme.primaryPink,
        ),
      ),
    );
  }

  Widget _buildTimerOption(int duration, String label) {
    final isSelected = _settings.countdownDuration == duration;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _settings.countdownDuration = duration;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? MemoraTheme.primaryPink : const Color(0xFF282834),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? MemoraTheme.primaryPink : Colors.white12,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : Colors.white70,
            ),
          ),
        ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: MemoraTheme.primaryPink, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.nunito(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: MemoraTheme.primaryPink,
            activeTrackColor: MemoraTheme.primaryPink.withValues(alpha: 0.4),
            inactiveThumbColor: Colors.grey.shade400,
            inactiveTrackColor: Colors.white12,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Divider(color: Colors.white12, height: 1, indent: 48);
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.nunito(fontSize: 13, color: Colors.white60)),
        Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
      ],
    );
  }
}
