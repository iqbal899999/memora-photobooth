import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../services/camera_helper.dart';
import '../services/user_storage_service.dart';
import '../theme/memora_theme.dart';
import '../widgets/about_creators_sheet.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/memora_avatar.dart';
import '../widgets/modern_animations.dart';
import '../widgets/smooth_click.dart';
import 'app_settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  final UserProfile profile;
  final int currentNavIndex;
  final ValueChanged<int> onNavTap;
  final VoidCallback onOpenMyPhotos;
  final VoidCallback onOpenMyTemplates;
  final Function(UserProfile) onUpdateProfile;
  final VoidCallback? onLogout;
  final VoidCallback? onReplayOnboarding;
  final int totalPhotos;
  final int totalCollections;
  final int totalFavorites;

  const ProfileScreen({
    super.key,
    required this.profile,
    required this.currentNavIndex,
    required this.onNavTap,
    required this.onOpenMyPhotos,
    required this.onOpenMyTemplates,
    required this.onUpdateProfile,
    this.onLogout,
    this.onReplayOnboarding,
    this.totalPhotos = 0,
    this.totalCollections = 0,
    this.totalFavorites = 0,
  });

  Future<void> _pickGalleryPhotoForProfile(BuildContext context) async {
    final img = await CameraHelper.pickLocalImage();
    if (img != null) {
      final updated = profile.copyWith(avatarUrl: img);
      onUpdateProfile(updated);
      await UserStorageService.updateCurrentAccount(avatarUrl: img);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto profil berhasil diubah dari galeri! 📸')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MemoraTheme.softPinkBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // User Avatar & Info
              ModernReveal(
                delay: const Duration(milliseconds: 40),
                child: Center(
                  child: Column(
                  children: [
                    Stack(
                      children: [
                        MemoraAvatar(
                          avatarUrl: profile.avatarUrl,
                          radius: 44,
                          borderWidth: 3,
                          borderColor: MemoraTheme.primaryPink,
                          onTap: () => _pickGalleryPhotoForProfile(context),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => _pickGalleryPhotoForProfile(context),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: MemoraTheme.primaryPink,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      profile.name,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: MemoraTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: MemoraTheme.borderPink.withValues(alpha: 0.8)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.alternate_email_rounded,
                            size: 13,
                            color: MemoraTheme.primaryDarkPink,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            profile.username.startsWith('@')
                                ? profile.username
                                : '@${profile.username}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: MemoraTheme.primaryDarkPink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (profile.bio.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        profile.bio,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: MemoraTheme.textLight,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    SmoothClick(
                      onTap: () => _showEditProfileDialog(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: MemoraTheme.borderPink, width: 1.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.edit_outlined, size: 13, color: MemoraTheme.primaryDarkPink),
                            const SizedBox(width: 5),
                            Text(
                              'Edit Profil',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: MemoraTheme.primaryDarkPink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ),

              const SizedBox(height: 22),

              // Dynamic Stats Row
              ModernReveal(
                delay: const Duration(milliseconds: 110),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: MemoraTheme.borderPink.withValues(alpha: 0.6)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.shade50.withValues(alpha: 0.5),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem('$totalPhotos', 'Photos'),
                    _buildDivider(),
                    _buildStatItem('$totalCollections', 'Collections'),
                    _buildDivider(),
                    _buildStatItem('$totalFavorites', 'Favorites'),
                  ],
                ),
              ),
              ),

              const SizedBox(height: 24),

              // Menu List Items: Tentang Aplikasi, My Photos, My Templates, Settings, Help & Support
              _buildMenuItem(
                icon: Icons.auto_awesome_rounded,
                title: 'Tentang Aplikasi & Tim Pembuat',
                subtitle: 'Informasi aplikasi & tim pengembang Memora ✨',
                onTap: () => AboutCreatorsSheet.show(context),
                iconColor: const Color(0xFFFF5D8F),
                badgeText: 'Tim Kami',
                badgeColor: const Color(0xFFFF5D8F),
              ),
              _buildMenuItem(
                icon: Icons.photo_library_outlined,
                title: 'My Photos',
                subtitle: 'Lihat koleksi foto booth tersimpan',
                onTap: onOpenMyPhotos,
              ),
              _buildMenuItem(
                icon: Icons.grid_view_outlined,
                title: 'My Templates',
                subtitle: 'Jelajahi koleksi bingkai & layout',
                onTap: onOpenMyTemplates,
              ),
              _buildMenuItem(
                icon: Icons.settings_outlined,
                title: 'Settings',
                subtitle: 'Pengaturan kamera, kualitas, & efek',
                onTap: () => _openSettings(context),
              ),
              _buildMenuItem(
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
                subtitle: 'Panduan penggunaan & bantuan Memora',
                onTap: () => _showHelpSupportSheet(context),
              ),
              if (onLogout != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          title: Text(
                            'Keluar Akun?',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                          ),
                          content: Text(
                            'Kamu akan keluar dari akun ${profile.username}. Foto dan galeri tetap tersimpan dengan aman.',
                            style: GoogleFonts.nunito(),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Batal'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
                              onPressed: () {
                                Navigator.pop(ctx);
                                onLogout!();
                              },
                              child: const Text('Keluar'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
                    label: Text(
                      'Logout (${profile.username})',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.redAccent,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.red.shade200, width: 1.4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: currentNavIndex,
        onTap: onNavTap,
      ),
    );
  }

  Widget _buildStatItem(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: MemoraTheme.textDark,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 12,
            color: MemoraTheme.textMedium,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 28,
      color: MemoraTheme.borderPink,
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Color? badgeColor,
    String? badgeText,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SmoothClick(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: MemoraTheme.borderPink.withValues(alpha: 0.6)),
            boxShadow: [
              BoxShadow(
                color: Colors.pink.shade50.withValues(alpha: 0.5),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (iconColor ?? MemoraTheme.primaryPink).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor ?? MemoraTheme.primaryPink, size: 22),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: MemoraTheme.textDark,
                    ),
                  ),
                ),
                if (badgeText != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor ?? MemoraTheme.primaryLightPink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badgeText,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Text(
              subtitle,
              style: GoogleFonts.nunito(
                fontSize: 11,
                color: MemoraTheme.textMedium,
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: MemoraTheme.textLight,
            ),
          ),
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: profile.name);
    final userCtrl = TextEditingController(text: profile.username.replaceAll(RegExp(r'^@+'), ''));
    final phoneCtrl = TextEditingController(
      text: UserStorageService.currentAccount?.phoneNumber ?? '',
    );
    final bioCtrl = TextEditingController(text: profile.bio);
    String selectedAvatar = profile.avatarUrl;

    final avatarOptions = [
      'cute:bunny',
      'cute:kitty',
      'cute:bear',
      'cute:panda',
      'cute:fox',
      'cute:puppy',
      'cute:chick',
      'cute:sakura',
      'cute:heart',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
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
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Edit Profile Akun Memora',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: MemoraTheme.textDark,
                  ),
                ),
                const SizedBox(height: 14),

                // Current Avatar & Upload from Gallery Button
                Center(
                  child: Column(
                    children: [
                      MemoraAvatar(
                        avatarUrl: selectedAvatar,
                        radius: 38,
                        borderWidth: 3,
                        borderColor: MemoraTheme.primaryPink,
                      ),
                      const SizedBox(height: 8),
                      FilledButton.tonalIcon(
                        onPressed: () async {
                          final img = await CameraHelper.pickLocalImage();
                          if (img != null) {
                            setSheetState(() {
                              selectedAvatar = img;
                            });
                          }
                        },
                        icon: const Icon(Icons.add_photo_alternate_rounded, size: 16),
                        label: Text(
                          'Pilih Foto dari Galeri HP 📸',
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Avatar presets
                Text(
                  'Atau Pilih Avatar Karakter Lucu:',
                  style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: MemoraTheme.textDark),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: avatarOptions.map((url) {
                      final isSel = selectedAvatar == url;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: GestureDetector(
                          onTap: () {
                            setSheetState(() {
                              selectedAvatar = url;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSel ? MemoraTheme.primaryPink : Colors.transparent,
                                width: 2.5,
                              ),
                              boxShadow: isSel
                                  ? [
                                      BoxShadow(
                                        color: MemoraTheme.primaryPink.withValues(alpha: 0.35),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: MemoraAvatar(
                              avatarUrl: url,
                              radius: 22,
                              borderWidth: 0,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: const Icon(Icons.person_rounded, color: MemoraTheme.primaryPink),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: userCtrl,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    hintText: 'Contoh: memora_user',
                    prefixIcon: const Icon(Icons.alternate_email_rounded, color: MemoraTheme.primaryPink),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'No. HP / WhatsApp',
                    hintText: 'Contoh: 081234567890',
                    prefixIcon: const Icon(Icons.phone_outlined, color: MemoraTheme.primaryPink),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bioCtrl,
                  decoration: InputDecoration(
                    labelText: 'Bio / Tagline',
                    prefixIcon: const Icon(Icons.format_quote_rounded, color: MemoraTheme.primaryPink),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () async {
                      final cleanUser = userCtrl.text.trim().replaceAll(RegExp(r'^@+'), '');
                      final finalUsername = cleanUser.isNotEmpty ? cleanUser : 'memora_user';
                      final updated = profile.copyWith(
                        name: nameCtrl.text.trim().isNotEmpty ? nameCtrl.text.trim() : 'Pengguna Memora',
                        username: '@$finalUsername',
                        bio: bioCtrl.text.trim(),
                        avatarUrl: selectedAvatar,
                      );
                      onUpdateProfile(updated);
                      await UserStorageService.updateCurrentAccount(
                        name: updated.name,
                        username: finalUsername,
                        phoneNumber: phoneCtrl.text.trim().isNotEmpty ? phoneCtrl.text.trim() : null,
                        bio: updated.bio,
                        avatarUrl: updated.avatarUrl,
                      );
                      if (context.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profil berhasil disimpan!')),
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: MemoraTheme.primaryPink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      'Simpan Perubahan',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MemoraPageRoute(
        builder: (ctx) => AppSettingsScreen(
          onReplayOnboarding: onReplayOnboarding,
        ),
      ),
    );
  }

  void _showHelpSupportSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Panduan & Bantuan Memora 🌸',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            _buildFaqItem(
              q: 'Bagaimana cara mengambil foto photo booth?',
              a: 'Tekan "+ New Photo Booth" di beranda. Kamera akan memandu Anda mengambil 4 pose berurutan dengan hitungan mundur 3 detik.',
            ),
            _buildFaqItem(
              q: 'Bisakah menggunakan webcam langsung atau upload foto?',
              a: 'Bisa! Memora mendukung kamera langsung (Live Cam), mode upload foto dari galeri/laptop, dan preset studio.',
            ),
            _buildFaqItem(
              q: 'Bagaimana cara mengedit dan mencetak strip foto?',
              a: 'Di layar Preview & Edit, pilih template warna, filter pastel, tempel stiker lucu, dan ubah teks. Di layar Save/Share, Anda dapat mengunduh PNG atau mencetak fisik.',
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                style: FilledButton.styleFrom(backgroundColor: MemoraTheme.primaryPink),
                child: const Text('Mengerti'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqItem({required String q, required String a}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(a, style: GoogleFonts.nunito(fontSize: 12, color: MemoraTheme.textMedium)),
        ],
      ),
    );
  }
}
