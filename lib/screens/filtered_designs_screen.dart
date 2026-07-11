import 'package:flutter/material.dart';
import '../widgets/common_widgets.dart';
import 'design_detail_screen.dart';

class FilteredDesignsScreen extends StatefulWidget {
  final String filterType;
  final String filterValue;
  final String title;

  const FilteredDesignsScreen({
    super.key,
    required this.filterType,
    required this.filterValue,
    required this.title,
  });

  @override
  State<FilteredDesignsScreen> createState() => _FilteredDesignsScreenState();
}

class _FilteredDesignsScreenState extends State<FilteredDesignsScreen> {
  String? _selectedOccasion;
  String? _selectedColor;
  String? _selectedPriceRange;
  bool? _selectedFavorite;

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

  List<_DesignItem> get _filteredDesigns {
    return _designs.where((design) {
      bool matches = true;

      // Apply initial filter
      if (widget.filterType == 'flower') {
        matches = matches && design.flower == widget.filterValue;
      } else if (widget.filterType == 'color') {
        matches = matches && design.color == widget.filterValue;
      } else if (widget.filterType == 'occasion') {
        matches = matches && design.occasion == widget.filterValue;
      }

      // Apply additional filters
      if (_selectedOccasion != null) {
        matches = matches && design.occasion == _selectedOccasion;
      }
      if (_selectedColor != null) {
        matches = matches && design.color == _selectedColor;
      }
      if (_selectedPriceRange != null) {
        final price = int.parse(design.price.replaceAll('₹', '').replaceAll(',', ''));
        if (_selectedPriceRange == 'Under ₹500') {
          matches = matches && price < 500;
        } else if (_selectedPriceRange == '₹500-₹1000') {
          matches = matches && price >= 500 && price <= 1000;
        } else if (_selectedPriceRange == '₹1000-₹1500') {
          matches = matches && price >= 1000 && price <= 1500;
        } else if (_selectedPriceRange == '₹1500+') {
          matches = matches && price > 1500;
        }
      }
      if (_selectedFavorite != null) {
        matches = matches && design.isFavorite == _selectedFavorite;
      }

      return matches;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 64,
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search by ID...',
                              prefixIcon: const Icon(Icons.search_rounded),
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
                  const SizedBox(height: 12),
                  Text(
                    'Showing ${_filteredDesigns.length} Designs',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_selectedOccasion != null ||
                      _selectedColor != null ||
                      _selectedPriceRange != null ||
                      _selectedFavorite != null)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (_selectedOccasion != null)
                          _buildFilterChip(
                            _selectedOccasion!,
                            () => setState(() => _selectedOccasion = null),
                          ),
                        if (_selectedColor != null)
                          _buildFilterChip(
                            _selectedColor!,
                            () => setState(() => _selectedColor = null),
                          ),
                        if (_selectedPriceRange != null)
                          _buildFilterChip(
                            _selectedPriceRange!,
                            () => setState(() => _selectedPriceRange = null),
                          ),
                        if (_selectedFavorite != null)
                          _buildFilterChip(
                            _selectedFavorite! ? 'Favourite' : 'Not Favourite',
                            () => setState(() => _selectedFavorite = null),
                          ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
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
                    itemCount: _filteredDesigns.length,
                    itemBuilder: (context, index) {
                      final design = _filteredDesigns[index];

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

  Widget _buildFilterChip(String label, VoidCallback onRemove) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(
              Icons.close,
              size: 16,
              color: colorScheme.primary,
            ),
          ),
        ],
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
            _buildFilterOptionRow(
              'Occasion',
              'Wedding, Birthday, Anniversary',
              _selectedOccasion,
              (value) => setState(() => _selectedOccasion = value),
            ),
            _buildFilterOptionRow(
              'Color',
              'Red, Pink, White, Yellow',
              _selectedColor,
              (value) => setState(() => _selectedColor = value),
            ),
            _buildFilterOptionRow(
              'Price Range',
              'Under ₹500 to ₹1500+',
              _selectedPriceRange,
              (value) => setState(() => _selectedPriceRange = value),
            ),
            _buildFilterOptionRow(
              'Favourite',
              'Yes / No',
              _selectedFavorite == true ? 'Yes' : _selectedFavorite == false ? 'No' : null,
              (value) => setState(() => _selectedFavorite = value == 'Yes'),
            ),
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

  Widget _buildFilterOptionRow(
    String title,
    String subtitle,
    dynamic selectedValue,
    Function(String) onSelected,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(title),
        subtitle: Text(selectedValue != null ? selectedValue.toString() : subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => _showFilterOptions(context, title, onSelected),
      ),
    );
  }

  void _showFilterOptions(
    BuildContext context,
    String title,
    Function(String) onSelected,
  ) {
    List<String> options = [];
    switch (title) {
      case 'Occasion':
        options = ['Wedding', 'Birthday', 'Anniversary', 'Sympathy', 'Seasonal'];
        break;
      case 'Color':
        options = ['Red', 'Pink', 'White', 'Yellow', 'Orange'];
        break;
      case 'Price Range':
        options = ['Under ₹500', '₹500-₹1000', '₹1000-₹1500', '₹1500+'];
        break;
      case 'Favourite':
        options = ['Yes', 'No'];
        break;
    }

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
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...options.map((option) {
              return ListTile(
                title: Text(option),
                onTap: () {
                  onSelected(option);
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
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
