import 'package:flutter/material.dart';
import '../widgets/common_widgets.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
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
                          hintText: 'Search by product, stock, category...',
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildCategoryChip('All'),
                    const SizedBox(width: 8),
                    _buildCategoryChip('Flowers'),
                    const SizedBox(width: 8),
                    _buildCategoryChip('Ready Products'),
                    const SizedBox(width: 8),
                    _buildCategoryChip('Add-ons'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 96 + bottomInset),
                children: [
                  if (selectedCategory == 'All' ||
                      selectedCategory == 'Flowers')
                    _buildProductSection(
                      context,
                      colorScheme,
                      'Flowers',
                      Icons.local_florist_rounded,
                      [
                        {
                          'name': 'Red Roses',
                          'price': '₹80/stem',
                          'stock': '50'
                        },
                        {
                          'name': 'White Roses',
                          'price': '₹90/stem',
                          'stock': '35'
                        },
                        {
                          'name': 'Pink Roses',
                          'price': '₹85/stem',
                          'stock': '40'
                        },
                        {
                          'name': 'Yellow Roses',
                          'price': '₹75/stem',
                          'stock': '25'
                        },
                        {
                          'name': 'White Lilies',
                          'price': '₹120/stem',
                          'stock': '30'
                        },
                        {
                          'name': 'Sunflowers',
                          'price': '₹60/stem',
                          'stock': '45'
                        },
                        {'name': 'Gerbera', 'price': '₹70/stem', 'stock': '55'},
                        {
                          'name': 'Carnations',
                          'price': '₹50/stem',
                          'stock': '60'
                        },
                      ],
                    ),
                  if (selectedCategory == 'All' ||
                      selectedCategory == 'Ready Products')
                    _buildProductSection(
                      context,
                      colorScheme,
                      'Ready Products',
                      Icons.inventory_2_rounded,
                      [
                        {
                          'name': 'Birthday Bouquet',
                          'price': '₹850',
                          'stock': '5'
                        },
                        {
                          'name': 'Wedding Bouquet',
                          'price': '₹2,500',
                          'stock': '3'
                        },
                        {
                          'name': 'Anniversary Special',
                          'price': '₹1,200',
                          'stock': '4'
                        },
                        {
                          'name': 'Get Well Soon',
                          'price': '₹650',
                          'stock': '6'
                        },
                        {
                          'name': 'Sympathy Wreath',
                          'price': '₹1,500',
                          'stock': '2'
                        },
                        {
                          'name': 'Valentine Special',
                          'price': '₹2,000',
                          'stock': '4'
                        },
                      ],
                    ),
                  if (selectedCategory == 'All' ||
                      selectedCategory == 'Add-ons')
                    _buildProductSection(
                      context,
                      colorScheme,
                      'Add-ons',
                      Icons.card_giftcard_rounded,
                      [
                        {'name': 'Cake (500g)', 'price': '₹450', 'stock': '10'},
                        {
                          'name': 'Chocolate Box',
                          'price': '₹250',
                          'stock': '15'
                        },
                        {
                          'name': 'Teddy Bear (Small)',
                          'price': '₹350',
                          'stock': '8'
                        },
                        {
                          'name': 'Teddy Bear (Large)',
                          'price': '₹650',
                          'stock': '5'
                        },
                        {
                          'name': 'Balloon Bunch',
                          'price': '₹150',
                          'stock': '20'
                        },
                        {
                          'name': 'Greeting Card',
                          'price': '₹50',
                          'stock': '50'
                        },
                        {
                          'name': 'Gift Wrapper',
                          'price': '₹30',
                          'stock': '100'
                        },
                        {
                          'name': 'Ribbon (per meter)',
                          'price': '₹20',
                          'stock': '50'
                        },
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
    );
  }

  Widget _buildCategoryChip(String label) {
    final isSelected = selectedCategory == label;
    return AppChip(
      label: label,
      isSelected: isSelected,
      onTap: () {
        setState(() => selectedCategory = label);
      },
    );
  }

  Widget _buildProductSection(
    BuildContext context,
    ColorScheme colorScheme,
    String title,
    IconData icon,
    List<Map<String, String>> products,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: colorScheme.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...products.asMap().entries.map((entry) {
          final index = entry.key;
          final product = entry.value;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onLongPress: () => _showProductActions(context, product),
              child: AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'P-${(index + 1).toString().padLeft(3, '0')}',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['name'] as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Stock: ${product['stock']}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          product['price'] as String,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.grey.shade500,
                          size: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
        const SizedBox(height: 24),
      ],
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
              'Filter Products',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildFilterTile('Category', 'Flowers, Ready Products, Add-ons'),
            _buildFilterTile(
                'Stock Status', 'In stock, Low stock, Out of stock'),
            _buildFilterTile('Price Range', 'Under ₹100, ₹100-₹500, ₹500+'),
            _buildFilterTile('Top Sellers', 'Most sold items'),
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

  Widget _buildFilterTile(String title, String subtitle) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {},
    );
  }

  void _showProductActions(BuildContext context, Map<String, String> product) {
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
              title: const Text('Edit Product'),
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
          ],
        ),
      ),
    );
  }
}
