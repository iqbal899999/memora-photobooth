import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../theme/memora_theme.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/memora_logo.dart';
import '../widgets/photo_strip_widget.dart';

class GalleryScreen extends StatefulWidget {
  final List<PhotoBoothItem> galleryItems;
  final VoidCallback onBack;
  final VoidCallback onGoToBooth;
  final Function(PhotoBoothItem) onSelectItem;
  final Function(PhotoBoothItem) onToggleFavorite;
  final Function(PhotoBoothItem) onDeleteItem;
  final int currentNavIndex;
  final ValueChanged<int> onNavTap;
  final VoidCallback? onToggleEmptyState;

  const GalleryScreen({
    super.key,
    required this.galleryItems,
    required this.onBack,
    required this.onGoToBooth,
    required this.onSelectItem,
    required this.onToggleFavorite,
    required this.onDeleteItem,
    required this.currentNavIndex,
    required this.onNavTap,
    this.onToggleEmptyState,
  });

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  int _selectedFilterIndex = 0; // 0: All, 1: Photo Booth, 2: Favorites
  final List<String> _filters = ['All', 'Photo Booth', 'Favorites'];

  @override
  Widget build(BuildContext context) {
    // Filter items based on selected tab
    final displayedItems = widget.galleryItems.where((item) {
      if (_selectedFilterIndex == 1) {
        return item.category == 'Photo Booth';
      }
      if (_selectedFilterIndex == 2) {
        return item.isFavorite;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: MemoraTheme.softPinkBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Back button & Title & Toggle Empty State / New Booth
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    onPressed: widget.onBack,
                  ),
                  Text(
                    'Gallery',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: MemoraTheme.textDark,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Buat Foto Booth Baru',
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: MemoraTheme.primaryPink,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add_a_photo_rounded, size: 16, color: Colors.white),
                    ),
                    onPressed: widget.onGoToBooth,
                  ),
                ],
              ),
            ),

            // Filter Tabs: All, Photo Booth, Favorites
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: List.generate(_filters.length, (index) {
                  final isSelected = _selectedFilterIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedFilterIndex = index;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: isSelected ? MemoraTheme.primaryPink : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? MemoraTheme.primaryPink : MemoraTheme.borderPink,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: MemoraTheme.primaryPink.withValues(alpha: 0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        _filters[index],
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : MemoraTheme.textMedium,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 10),

            // 2-Column Grid of Photos
            Expanded(
              child: displayedItems.isEmpty
                  ? _buildEmptyPlaceholder()
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.64,
                      ),
                      itemCount: displayedItems.length,
                      itemBuilder: (context, index) {
                        final item = displayedItems[index];
                        return _buildGalleryGridCard(item);
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: widget.currentNavIndex,
        onTap: widget.onNavTap,
      ),
    );
  }

  Widget _buildGalleryGridCard(PhotoBoothItem item) {
    return GestureDetector(
      onTap: () => widget.onSelectItem(item),
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.shade50.withValues(alpha: 0.6),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: MemoraTheme.borderPink.withValues(alpha: 0.5)),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Miniature Strip (Strictly clipped & scaled to never overflow card)
            Expanded(
              child: Container(
                width: double.infinity,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: MemoraTheme.softPinkBg.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(6),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: 165,
                      child: PhotoStripWidget(
                        template: item.template,
                        photoUrls: item.photoUrls,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: MemoraTheme.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.date,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunito(
                      fontSize: 10,
                      color: MemoraTheme.textLight,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Like button
                    GestureDetector(
                      onTap: () => widget.onToggleFavorite(item),
                      child: Row(
                        children: [
                          Icon(
                            item.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 14,
                            color: item.isFavorite ? MemoraTheme.primaryPink : MemoraTheme.textLight,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${item.likes}',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: MemoraTheme.textMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Delete button
                    GestureDetector(
                      onTap: () => _confirmDeleteItem(item),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        size: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteItem(PhotoBoothItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Foto?'),
        content: Text('Apakah kamu yakin ingin menghapus "${item.title}" dari galeri?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onDeleteItem(item);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Foto dihapus dari galeri')),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPlaceholder() {
    if (_selectedFilterIndex == 2) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  size: 48,
                  color: MemoraTheme.primaryLightPink,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Belum Ada Foto Favorit ♡',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: MemoraTheme.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tandai foto booth favoritmu dengan ikon hati agar muncul di sini!',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  color: MemoraTheme.textMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.shade100.withValues(alpha: 0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const MemoraLogo(
                size: 80,
                showText: false,
                showTagline: false,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Photos Yet',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: MemoraTheme.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mulai abadikan momen spesialmu\ndi photo booth sekarang!',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 13,
                color: MemoraTheme.textMedium,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: 220,
              height: 48,
              child: FilledButton.icon(
                onPressed: widget.onGoToBooth,
                icon: const Icon(Icons.camera_alt_rounded, size: 18),
                label: Text(
                  'Go to Photo Booth',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: MemoraTheme.primaryPink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
