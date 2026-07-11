import 'package:flutter/material.dart';
import '../widgets/common_widgets.dart';
import 'design_detail_screen.dart';
import 'filtered_designs_screen.dart';

class MyDesignsScreen extends StatefulWidget {
  const MyDesignsScreen({super.key});

  @override
  State<MyDesignsScreen> createState() => _MyDesignsScreenState();
}

class _MyDesignsScreenState extends State<MyDesignsScreen> {
  final List<_DesignItem> _designs = const [
    _DesignItem(
      id: 'D-1001',
      occasion: 'Wedding',
      price: '₹1,200',
      image: '🌹',
      flower: 'Rose',
      color: 'Red',
      isFavorite: true,
      photoCount: 3,
    ),
    _DesignItem(
      id: 'D-1002',
      occasion: 'Birthday',
      price: '₹850',
      image: '🌸',
      flower: 'Mixed',
      color: 'Pink',
      isFavorite: false,
      photoCount: 1,
    ),
    _DesignItem(
      id: 'D-1003',
      occasion: 'Sympathy',
      price: '₹950',
      image: '🌷',
      flower: 'Lily',
      color: 'White',
      isFavorite: true,
      photoCount: 2,
    ),
    _DesignItem(
      id: 'D-1004',
      occasion: 'Anniversary',
      price: '₹1,100',
      image: '🌺',
      flower: 'Orchid',
      color: 'Pink',
      isFavorite: false,
      photoCount: 4,
    ),
    _DesignItem(
      id: 'D-1005',
      occasion: 'Birthday',
      price: '₹650',
      image: '🌻',
      flower: 'Sunflower',
      color: 'Yellow',
      isFavorite: true,
      photoCount: 1,
    ),
    _DesignItem(
      id: 'D-1006',
      occasion: 'Anniversary',
      price: '₹1,500',
      image: '🌹',
      flower: 'Rose',
      color: 'Red',
      isFavorite: true,
      photoCount: 5,
    ),
    _DesignItem(
      id: 'D-1007',
      occasion: 'Wedding',
      price: '₹1,350',
      image: '💐',
      flower: 'Mixed',
      color: 'Pink',
      isFavorite: false,
      photoCount: 3,
    ),
    _DesignItem(
      id: 'D-1008',
      occasion: 'Seasonal',
      price: '₹750',
      image: '🍂',
      flower: 'Mixed',
      color: 'Orange',
      isFavorite: false,
      photoCount: 2,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Designs'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 64,
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search by ID, flower, color, occasion...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: const Icon(Icons.mic_none_rounded),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 18),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 64,
                    child: FilledButton.tonalIcon(
                      onPressed: () => _showFilterSheet(context),
                      icon: const Icon(Icons.tune_rounded),
                      label: const Text('Filter'),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('Rose', 'flower'),
                    _buildFilterChip('Lily', 'flower'),
                    _buildFilterChip('Orchid', 'flower'),
                    _buildFilterChip('Sunflower', 'flower'),
                    _buildFilterChip('Wedding', 'occasion'),
                    _buildFilterChip('Birthday', 'occasion'),
                    _buildFilterChip('Anniversary', 'occasion'),
                    _buildFilterChip('Red', 'color'),
                    _buildFilterChip('Pink', 'color'),
                    _buildFilterChip('White', 'color'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final textScale = MediaQuery.textScalerOf(context).scale(1);
                  final maxExtent = textScale > 1.2 ? 220.0 : 190.0;

                  return GridView.builder(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 96 + bottomInset),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: maxExtent,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: constraints.maxWidth < 360 ? 0.8 : 0.84,
                    ),
                    itemCount: _designs.length,
                    itemBuilder: (context, index) {
                      final design = _designs[index];

                      return GestureDetector(
                        onLongPress: () => _showDesignActions(context, design),
                        child: AppCard(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DesignDetailScreen(
                                  designId: design.id,
                                  occasion: design.occasion,
                                  price: design.price,
                                  image: design.image,
                                  flower: design.flower,
                                  color: design.color,
                                  isFavorite: design.isFavorite,
                                  photoCount: design.photoCount,
                                ),
                              ),
                            );
                          },
                          padding: EdgeInsets.zero,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 8,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: colorScheme.primaryContainer,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(16),
                                      topRight: Radius.circular(16),
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      Center(
                                        child: Text(
                                          design.image,
                                          style: const TextStyle(fontSize: 72),
                                        ),
                                      ),
                                      Positioned(
                                        top: 8,
                                        left: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black
                                                .withValues(alpha: 0.55),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            '📷 ${design.photoCount}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Icon(
                                          design.isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: design.isFavorite
                                              ? Colors.red
                                              : Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    design.id,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddOptions(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Design'),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filters',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildFilterOptionRow('Occasion', 'Wedding, Birthday, Anniversary'),
            _buildFilterOptionRow('Flower', 'Rose, Lily, Orchid, Mixed'),
            _buildFilterOptionRow('Color', 'Red, Pink, White, Yellow'),
            _buildFilterOptionRow('Price Range', 'Under ₹500 to ₹2000+'),
            _buildFilterOptionRow('Favourite', 'Yes / No'),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterOptionRow(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () {},
      ),
    );
  }

  void _showDesignActions(BuildContext context, _DesignItem design) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: const Text('Edit'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.content_copy_rounded),
              title: const Text('Duplicate'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: const Text('Share'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.delete_rounded),
              title: const Text('Delete'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: Icon(
                design.isFavorite ? Icons.favorite : Icons.favorite_border,
              ),
              title: const Text('Favourite'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, size: 32),
              title: const Text(
                'Take Photo',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.photo_library, size: 32),
              title: const Text(
                'Choose from Gallery',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String filterType) {
    return AppChip(
      label: label,
      isSelected: false,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FilteredDesignsScreen(
              filterType: filterType,
              filterValue: label,
              title: '$label Designs',
            ),
          ),
        );
      },
    );
  }
}

class _DesignItem {
  final String id;
  final String occasion;
  final String price;
  final String image;
  final String flower;
  final String color;
  final bool isFavorite;
  final int photoCount;

  const _DesignItem({
    required this.id,
    required this.occasion,
    required this.price,
    required this.image,
    required this.flower,
    required this.color,
    required this.isFavorite,
    required this.photoCount,
  });
}
