import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common_widgets.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _selectedCategory = 'Flowers';
  final TextEditingController _searchController = TextEditingController();

  final List<_Product> _products = [
    _Product(
      id: '1',
      name: 'Red Roses',
      barcode: '8901234567890',
      purchasePrice: 15.0,
      sellingPrice: 25.0,
      gstPercent: 12,
      currentStock: 50,
      minimumStock: 20,
      supplier: 'Flower Mart',
      category: 'Flowers',
    ),
    _Product(
      id: '2',
      name: 'White Lilies',
      barcode: '8901234567891',
      purchasePrice: 18.0,
      sellingPrice: 30.0,
      gstPercent: 12,
      currentStock: 35,
      minimumStock: 15,
      supplier: 'Flower Mart',
      category: 'Flowers',
    ),
    _Product(
      id: '3',
      name: 'Vase - Glass',
      barcode: '8901234567892',
      purchasePrice: 100.0,
      sellingPrice: 150.0,
      gstPercent: 18,
      currentStock: 25,
      minimumStock: 10,
      supplier: 'Craft Supplies',
      category: 'Hard Goods',
    ),
    _Product(
      id: '4',
      name: 'Ribbon - Red',
      barcode: '8901234567893',
      purchasePrice: 20.0,
      sellingPrice: 35.0,
      gstPercent: 18,
      currentStock: 100,
      minimumStock: 30,
      supplier: 'Craft Supplies',
      category: 'Add-ons',
    ),
    _Product(
      id: '5',
      name: 'Pink Carnations',
      barcode: '8901234567894',
      purchasePrice: 12.0,
      sellingPrice: 20.0,
      gstPercent: 12,
      currentStock: 8,
      minimumStock: 20,
      supplier: 'Flower Mart',
      category: 'Flowers',
    ),
    _Product(
      id: '6',
      name: 'Wrapping Paper',
      barcode: '8901234567895',
      purchasePrice: 25.0,
      sellingPrice: 40.0,
      gstPercent: 18,
      currentStock: 60,
      minimumStock: 25,
      supplier: 'Craft Supplies',
      category: 'Hard Goods',
    ),
  ];

  List<_Product> get _filteredProducts {
    return _products
        .where((p) => p.category == _selectedCategory)
        .where((p) =>
            p.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
            p.barcode.contains(_searchController.text))
        .toList();
  }

  int get _lowStockCount {
    return _products.where((p) => p.currentStock <= p.minimumStock).length;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.inventoryTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Barcode scanner coming soon')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Low Stock Summary
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: colorScheme.errorContainer,
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: colorScheme.error,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.lowStock,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.error,
                          ),
                        ),
                        Text(
                          '$_lowStockCount ${l10n.lowStockItems}',
                          style: TextStyle(
                            color: colorScheme.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: colorScheme.error,
                  ),
                ],
              ),
            ),
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.searchProduct,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) => setState(() {}),
              ),
            ),
            // Category Tabs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildCategoryTab(l10n.categoryFlowers, 'Flowers'),
                  const SizedBox(width: 8),
                  _buildCategoryTab(l10n.categoryHardGoods, 'Hard Goods'),
                  const SizedBox(width: 8),
                  _buildCategoryTab(l10n.categoryAddons, 'Add-ons'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Product List
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + bottomInset),
                itemCount: _filteredProducts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final product = _filteredProducts[index];
                  return _buildProductCard(product, colorScheme, l10n);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTab(String label, String category) {
    final isSelected = _selectedCategory == category;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedCategory = category),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(_Product product, ColorScheme colorScheme, AppLocalizations l10n) {
    final isLowStock = product.currentStock <= product.minimumStock;
    return AppCard(
      onTap: () => _showProductDetail(product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.barcode,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLowStock)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Low Stock',
                    style: TextStyle(
                      color: colorScheme.error,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStockInfo('Stock', '${product.currentStock}', colorScheme),
              const SizedBox(width: 16),
              _buildStockInfo('Min', '${product.minimumStock}', colorScheme),
              const SizedBox(width: 16),
              _buildStockInfo('GST', '${product.gstPercent}%', colorScheme),
              const Spacer(),
              Text(
                '₹${product.sellingPrice.toInt()}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStockInfo(String label, String value, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 11,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  void _showProductDetail(_Product product) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: ListView(
            controller: scrollController,
            children: [
              Text(
                l10n.productDetail,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(l10n.productName, product.name),
                    const Divider(),
                    _buildDetailRow(l10n.barcode, product.barcode),
                    const Divider(),
                    _buildDetailRow(l10n.purchasePrice, '₹${product.purchasePrice.toInt()}'),
                    const Divider(),
                    _buildDetailRow(l10n.sellingPrice, '₹${product.sellingPrice.toInt()}'),
                    const Divider(),
                    _buildDetailRow(l10n.gstPercent, '${product.gstPercent}%'),
                    const Divider(),
                    _buildDetailRow(l10n.currentStock, '${product.currentStock}'),
                    const Divider(),
                    _buildDetailRow(l10n.minimumStock, '${product.minimumStock}'),
                    const Divider(),
                    _buildDetailRow(l10n.supplier, product.supplier),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Stock added')),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addStock),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Stock removed')),
                        );
                      },
                      icon: const Icon(Icons.remove),
                      label: Text(l10n.removeStock),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Adjust stock')),
                    );
                  },
                  icon: const Icon(Icons.tune),
                  label: Text(l10n.adjustStock),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Stock history')),
                    );
                  },
                  icon: const Icon(Icons.history),
                  label: Text(l10n.stockHistory),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Generate barcode')),
                    );
                  },
                  icon: const Icon(Icons.qr_code),
                  label: Text(l10n.generateBarcode),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Print barcode')),
                    );
                  },
                  icon: const Icon(Icons.print),
                  label: Text(l10n.printBarcode),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Product {
  final String id;
  final String name;
  final String barcode;
  final double purchasePrice;
  final double sellingPrice;
  final int gstPercent;
  final int currentStock;
  final int minimumStock;
  final String supplier;
  final String category;

  _Product({
    required this.id,
    required this.name,
    required this.barcode,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.gstPercent,
    required this.currentStock,
    required this.minimumStock,
    required this.supplier,
    required this.category,
  });
}
