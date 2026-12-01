import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/sample_data.dart';
import '../models/models.dart';
import '../theme/memora_theme.dart';
import '../widgets/photo_strip_widget.dart';

class PreviewEditScreen extends StatefulWidget {
  final List<String> capturedPhotos;
  final PhotoBoothTemplate initialTemplate;
  final Function(PhotoBoothTemplate template, FilterPreset? filter, List<PlacedSticker> stickers, String? customText) onSave;
  final VoidCallback onClose;

  const PreviewEditScreen({
    super.key,
    required this.capturedPhotos,
    required this.initialTemplate,
    required this.onSave,
    required this.onClose,
  });

  @override
  State<PreviewEditScreen> createState() => _PreviewEditScreenState();
}

class _PreviewEditScreenState extends State<PreviewEditScreen> {
  late PhotoBoothTemplate _selectedTemplate;
  FilterPreset _selectedFilter = SampleData.filters[0]; // Natural
  final List<PlacedSticker> _placedStickers = [];
  String _customText = 'sweet memories ♡';
  int _activeToolIndex = 0; // 0: Template, 1: Filter, 2: Sticker, 3: Text

  final TextEditingController _textController = TextEditingController(text: 'sweet memories ♡');

  int? _selectedStickerIndex;

  @override
  void initState() {
    super.initState();
    _selectedTemplate = widget.initialTemplate;
    // Tambahkan stiker hati default pada awal layar dimuat
    _placedStickers.add(
      PlacedSticker(
        sticker: SampleData.stickers[0], // Hati ♡
        position: const Offset(15, 15),
        size: 24,
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onStickerMoved(int index, Offset newPos) {
    if (index < 0 || index >= _placedStickers.length) return;
    final clampedX = newPos.dx.clamp(0.0, 220.0);
    final clampedY = newPos.dy.clamp(0.0, 440.0);
    setState(() {
      _placedStickers[index] = _placedStickers[index].copyWith(
        position: Offset(clampedX, clampedY),
      );
      _selectedStickerIndex = index;
    });
  }

  void _onStickerDeleted(int index) {
    if (index < 0 || index >= _placedStickers.length) return;
    setState(() {
      _placedStickers.removeAt(index);
      _selectedStickerIndex = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Stiker dihapus'), duration: Duration(milliseconds: 700)),
    );
  }

  void _addSticker(StickerItem sticker) {
    setState(() {
      final double x = 20.0 + (_placedStickers.length * 25.0) % 180;
      final double y = 20.0 + (_placedStickers.length * 30.0) % 260;
      final newStk = PlacedSticker(
        sticker: sticker,
        position: Offset(x, y),
        size: 26,
      );
      _placedStickers.add(newStk);
      _selectedStickerIndex = _placedStickers.length - 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Stiker ${sticker.symbol} ditambahkan! Kamu bisa geser stikernya di foto ♡'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MemoraTheme.softPinkBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Close (X) & Save button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 24, color: MemoraTheme.textDark),
                    onPressed: widget.onClose,
                  ),
                  Text(
                    'Preview & Edit',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: MemoraTheme.textDark,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      widget.onSave(
                        _selectedTemplate,
                        _selectedFilter,
                        _placedStickers,
                        _customText,
                      );
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: MemoraTheme.primaryPink,
                    ),
                    child: Text(
                      'Save',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: MemoraTheme.primaryDarkPink,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Central Canvas: Decorated Photo Strip Preview
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
                    child: SizedBox(
                      width: 250,
                      child: PhotoStripWidget(
                        template: _selectedTemplate,
                        photoUrls: widget.capturedPhotos.isNotEmpty
                            ? widget.capturedPhotos
                            : SampleData.mockPortraits,
                        filter: _selectedFilter,
                        stickers: _placedStickers,
                        customText: _customText,
                        onStickerMoved: _onStickerMoved,
                        onStickerDeleted: _onStickerDeleted,
                        selectedStickerIndex: _selectedStickerIndex,
                        onStickerSelected: (idx) {
                          setState(() {
                            _selectedStickerIndex = idx;
                            _activeToolIndex = 2; // switch to sticker tab
                          });
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Editing Tools Area
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tool Selection Tabs (Template, Filter, Sticker, Text)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildToolTab(0, Icons.grid_view_rounded, 'Template'),
                      _buildToolTab(1, Icons.auto_awesome_rounded, 'Filter'),
                      _buildToolTab(2, Icons.favorite_border_rounded, 'Sticker'),
                      _buildToolTab(3, Icons.text_fields_rounded, 'Text'),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Dynamic Sub-Selector based on active tab (with overflow protection)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: _activeToolIndex == 3 ? 112 : (_activeToolIndex == 2 ? 105 : 84),
                    child: _buildSubSelector(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolTab(int index, IconData icon, String label) {
    final isActive = _activeToolIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeToolIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? MemoraTheme.softPinkBg : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive ? MemoraTheme.primaryPink : MemoraTheme.textLight,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? MemoraTheme.primaryDarkPink : MemoraTheme.textMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubSelector() {
    switch (_activeToolIndex) {
      case 0:
        // Templates Frame Carousel
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: SampleData.templates.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final tpl = SampleData.templates[index];
            final isSelected = tpl.id == _selectedTemplate.id;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTemplate = tpl;
                });
              },
              child: Container(
                width: 76,
                decoration: BoxDecoration(
                  color: tpl.frameColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? MemoraTheme.primaryDarkPink : tpl.accentColor.withValues(alpha: 0.4),
                    width: isSelected ? 2.5 : 1.2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: MemoraTheme.primaryPink.withValues(alpha: 0.35),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          tpl.layout == '2x2' ? Icons.grid_view_rounded : Icons.view_agenda_rounded,
                          size: 14,
                          color: tpl.accentColor,
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: tpl.accentColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tpl.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      tpl.layout == '2x2' ? '2x2' : 'Strip',
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );

      case 1:
        // Filters Carousel
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: SampleData.filters.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final flt = SampleData.filters[index];
            final isSelected = flt.id == _selectedFilter.id;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedFilter = flt;
                });
              },
              child: Container(
                width: 68,
                decoration: BoxDecoration(
                  color: isSelected ? MemoraTheme.softPinkBg : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? MemoraTheme.primaryPink : Colors.grey.shade200,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        flt.isMonochrome ? Icons.filter_b_and_w_rounded : Icons.camera_rounded,
                        color: isSelected ? MemoraTheme.primaryPink : MemoraTheme.textMedium,
                        size: 22,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        flt.name,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: MemoraTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );

      case 2:
        // Stickers Carousel with Draggable Hints & Transform Controls
        final hasSelectedSticker = _selectedStickerIndex != null &&
            _selectedStickerIndex! < _placedStickers.length;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Controls / Hint
            Row(
              children: [
                if (hasSelectedSticker) ...[
                  Text(
                    'Ubah Ukuran (${_placedStickers[_selectedStickerIndex!].sticker.symbol}):',
                    style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: MemoraTheme.primaryDarkPink),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () {
                      setState(() {
                        final cur = _placedStickers[_selectedStickerIndex!];
                        final newSize = (cur.size - 4).clamp(16.0, 56.0);
                        _placedStickers[_selectedStickerIndex!] = cur.copyWith(size: newSize);
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: MemoraTheme.softPinkBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: MemoraTheme.borderPink),
                      ),
                      child: const Text('− Lebih Kecil', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () {
                      setState(() {
                        final cur = _placedStickers[_selectedStickerIndex!];
                        final newSize = (cur.size + 4).clamp(16.0, 56.0);
                        _placedStickers[_selectedStickerIndex!] = cur.copyWith(size: newSize);
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: MemoraTheme.softPinkBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: MemoraTheme.borderPink),
                      ),
                      child: const Text('+ Lebih Besar', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ] else ...[
                  const Icon(Icons.touch_app_rounded, size: 13, color: MemoraTheme.primaryPink),
                  const SizedBox(width: 4),
                  Text(
                    'Geser stiker di foto untuk atur posisi ♡',
                    style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: MemoraTheme.primaryDarkPink),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            // Stickers List
            Expanded(
              child: Row(
                children: [
                  if (_placedStickers.isNotEmpty) ...[
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _placedStickers.clear();
                          _selectedStickerIndex = null;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Semua stiker dihapus')),
                        );
                      },
                      child: Container(
                        width: 46,
                        height: 54,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: const Center(
                          child: Icon(Icons.delete_sweep_rounded, color: Colors.redAccent, size: 20),
                        ),
                      ),
                    ),
                  ],
                  Expanded(
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: SampleData.stickers.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final stk = SampleData.stickers[index];
                        return GestureDetector(
                          onTap: () => _addSticker(stk),
                          child: Container(
                            width: 58,
                            decoration: BoxDecoration(
                              color: Colors.pink.shade50.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: MemoraTheme.borderPink),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(stk.symbol, style: const TextStyle(fontSize: 20)),
                                  const SizedBox(height: 2),
                                  Text(
                                    stk.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(fontSize: 8.5, color: MemoraTheme.textMedium),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

      case 3:
        // Custom Text input with Quick Presets - Fixed RenderFlex Overflow
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Tulis pesan / tanggal ♡',
                      filled: true,
                      fillColor: MemoraTheme.softPinkBg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _customText = val;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.check_circle_rounded, color: MemoraTheme.primaryPink, size: 28),
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                  },
                ),
              ],
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  'sweet memories ♡',
                  'Life Four Cuts 🌸',
                  'Best Friends Forever 👯‍♀️',
                  'Happy Day ✨',
                  'Selfie Time 📸',
                  'Small moments, big memories ♡',
                  'K-Pop Love 💖',
                ].map((txt) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      label: Text(txt, style: const TextStyle(fontSize: 10)),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: MemoraTheme.borderPink),
                      onPressed: () {
                        setState(() {
                          _textController.text = txt;
                          _customText = txt;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
