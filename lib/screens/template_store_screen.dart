import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/sample_data.dart';
import '../models/models.dart';
import '../theme/memora_theme.dart';
import '../widgets/photo_strip_widget.dart';

class TemplateStoreScreen extends StatefulWidget {
  final VoidCallback onBack;
  final Function(PhotoBoothTemplate) onSelectTemplate;

  const TemplateStoreScreen({
    super.key,
    required this.onBack,
    required this.onSelectTemplate,
  });

  @override
  State<TemplateStoreScreen> createState() => _TemplateStoreScreenState();
}

class _TemplateStoreScreenState extends State<TemplateStoreScreen> {
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Popular',
    'K-Pop',
    'Cute',
    'Classic',
    'Y2K',
    'Celebration',
    'Aesthetic',
    'Minimal',
    'Seasonal'
  ];
  String _searchQuery = '';
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _likedTemplateIds = {};

  @override
  void initState() {
    super.initState();
    for (final tpl in SampleData.templates) {
      if (tpl.isLiked) {
        _likedTemplateIds.add(tpl.id);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleLike(PhotoBoothTemplate tpl) {
    setState(() {
      if (_likedTemplateIds.contains(tpl.id)) {
        _likedTemplateIds.remove(tpl.id);
      } else {
        _likedTemplateIds.add(tpl.id);
      }
    });

    final isLikedNow = _likedTemplateIds.contains(tpl.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isLikedNow
              ? 'Template "${tpl.name}" ditambahkan ke favorit! ♡'
              : 'Template "${tpl.name}" dihapus dari favorit',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showTemplateDetailModal(PhotoBoothTemplate tpl) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final modalLiked = _likedTemplateIds.contains(tpl.id);
          return Container(
            height: MediaQuery.of(context).size.height * 0.78,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
            ),
            child: Column(
              children: [
                // Drag handle
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 10, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),

                // Modal Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Preview Template',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: MemoraTheme.textDark,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          modalLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: modalLiked ? MemoraTheme.primaryPink : MemoraTheme.textLight,
                          size: 24,
                        ),
                        onPressed: () {
                          _toggleLike(tpl);
                          setModalState(() {});
                        },
                      ),
                    ],
                  ),
                ),

                // Center Preview
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 220,
                            child: PhotoStripWidget(
                              template: tpl,
                              photoUrls: SampleData.mockPortraits,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Template Title & Tags
                          Text(
                            tpl.name,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: MemoraTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tpl.subtitle,
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              color: MemoraTheme.textMedium,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Layout & Category Badges
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: MemoraTheme.softPinkBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  tpl.category,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: MemoraTheme.primaryDarkPink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  tpl.layout == '2x2' ? 'Layout: 2x2 Grid' : 'Layout: 4-Photo Strip',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: MemoraTheme.textDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Color Swatches
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Warna Frame: ',
                                style: GoogleFonts.nunito(fontSize: 12, color: MemoraTheme.textMedium),
                              ),
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: tpl.frameColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.black12),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                'Aksen: ',
                                style: GoogleFonts.nunito(fontSize: 12, color: MemoraTheme.textMedium),
                              ),
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: tpl.accentColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.black12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom Action: Use Template
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        widget.onSelectTemplate(tpl);
                      },
                      icon: const Icon(Icons.camera_alt_rounded, size: 18),
                      label: Text(
                        'Gunakan Template Ini ♡',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: MemoraTheme.primaryPink,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 3,
                      ),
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

  @override
  Widget build(BuildContext context) {
    final filteredTemplates = SampleData.templates.where((t) {
      final matchesCategory = _selectedCategory == 'All' ||
          (_selectedCategory == 'Popular' ? t.isPopular : t.category == _selectedCategory);
      final matchesSearch = _searchQuery.isEmpty ||
          t.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.subtitle.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.category.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: MemoraTheme.softPinkBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Back (←), Title "Templates", Search (🔍)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    onPressed: widget.onBack,
                  ),
                  if (!_isSearching) ...[
                    Text(
                      'Templates',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: MemoraTheme.textDark,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.search_rounded, size: 24, color: MemoraTheme.textDark),
                      onPressed: () {
                        setState(() {
                          _isSearching = true;
                        });
                      },
                    ),
                  ] else ...[
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: 'Cari template (contoh: Pink, Strip, Y2K)...',
                          border: InputBorder.none,
                          hintStyle: GoogleFonts.nunito(color: MemoraTheme.textLight, fontSize: 13),
                        ),
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val;
                          });
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 22),
                      onPressed: () {
                        setState(() {
                          _isSearching = false;
                          _searchQuery = '';
                          _searchController.clear();
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),

            // Category Chips: All, Classic, Cute, Minimal, Seasonal
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat == _selectedCategory;
                  final count = cat == 'All'
                      ? SampleData.templates.length
                      : SampleData.templates.where((t) => t.category == cat).length;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = cat;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            cat,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : MemoraTheme.textMedium,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white.withValues(alpha: 0.25) : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : MemoraTheme.textMedium,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // 2-Column Grid of Templates or Empty Search
            Expanded(
              child: filteredTemplates.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded, size: 56, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            'Template Tidak Ditemukan',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: MemoraTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Coba kata kunci lain atau pilih kategori lain.',
                            style: GoogleFonts.nunito(fontSize: 13, color: MemoraTheme.textMedium),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _searchQuery = '';
                                _selectedCategory = 'All';
                                _isSearching = false;
                                _searchController.clear();
                              });
                            },
                            child: const Text('Reset Filter'),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.54,
                      ),
                      itemCount: filteredTemplates.length,
                      itemBuilder: (context, index) {
                        final tpl = filteredTemplates[index];
                        return _buildTemplateGridCard(tpl);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Desain kartu template dengan preview aesthetic
  Widget _buildTemplateGridCard(PhotoBoothTemplate tpl) {
    final isLiked = _likedTemplateIds.contains(tpl.id);
    return GestureDetector(
      onTap: () => _showTemplateDetailModal(tpl),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: MemoraTheme.borderPink.withValues(alpha: 0.8), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.shade50.withValues(alpha: 0.7),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Preview Bingkai Foto Miniatur
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: MemoraTheme.softPinkBg.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: 140,
                            child: PhotoStripWidget(
                              template: tpl,
                              photoUrls: SampleData.mockPortraits,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Label Tipe Layout
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tpl.layout == '2x2' ? 'Grid 2x2' : 'Strip 4',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    // Tombol Favorit
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _toggleLike(tpl),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Icon(
                            isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 15,
                            color: isLiked ? MemoraTheme.primaryPink : MemoraTheme.textLight,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Informasi Nama Template & Keterangan
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tpl.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: MemoraTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        tpl.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.nunito(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: MemoraTheme.textMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => widget.onSelectTemplate(tpl),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: MemoraTheme.primaryLightPink.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 13,
                      color: MemoraTheme.primaryDarkPink,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
