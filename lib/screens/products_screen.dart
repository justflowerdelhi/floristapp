import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repositories/product_repository.dart';
import '../l10n/app_localizations.dart';
import '../providers/product_provider.dart';
import '../widgets/common_widgets.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  static const List<String> _categoryChips = [
    'all',
    'Finished Product',
    'Flower',
    'Filler',
    'Foliage',
    'Packing',
    'Accessory',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProductProvider>();
      _searchController.text = provider.query;
      provider.loadProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.products),
        actions: [
          PopupMenuButton<ProductSort>(
            icon: const Icon(Icons.sort),
            onSelected: provider.setSort,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: ProductSort.nameAsc,
                child: Text('Name A-Z'),
              ),
              PopupMenuItem(
                value: ProductSort.nameDesc,
                child: Text('Name Z-A'),
              ),
              PopupMenuItem(
                value: ProductSort.latestUpdated,
                child: Text('Recently Updated'),
              ),
              PopupMenuItem(
                value: ProductSort.priceLowToHigh,
                child: Text('Price Low to High'),
              ),
              PopupMenuItem(
                value: ProductSort.priceHighToLow,
                child: Text('Price High to Low'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: provider.refresh,
          ),
        ],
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
                        controller: _searchController,
                        onChanged: provider.setQuery,
                        decoration: InputDecoration(
                          hintText: 'Search by Product Name, SKU, or Barcode',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    provider.setQuery('');
                                  },
                                  icon: const Icon(Icons.clear_rounded),
                                )
                              : null,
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
                      label: Text(l10n.filter),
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
                    ..._categoryChips.map((category) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildCategoryChip(
                          category,
                          category == 'all' ? l10n.allProducts : category,
                          provider.category,
                        ),
                      );
                    }),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: AppChip(
                        label: provider.showDeleted
                            ? 'Show Deleted On'
                            : 'Show Deleted',
                        isSelected: provider.showDeleted,
                        onTap: () {
                          context
                              .read<ProductProvider>()
                              .setShowDeleted(!provider.showDeleted);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _buildBody(l10n, bottomInset),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateProduct,
        icon: const Icon(Icons.add),
        label: Text(l10n.addProduct),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n, double bottomInset) {
    final provider = context.watch<ProductProvider>();

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                provider.error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: provider.refresh,
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.products.isEmpty) {
      final noFilters = provider.query.trim().isEmpty &&
          provider.category == 'all' &&
          provider.trackInventory == null &&
          provider.showActive &&
          !provider.showInactive &&
          !provider.favoriteOnly &&
          !provider.showDeleted;

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(noFilters ? 'No products yet.' : l10n.noProductsFound),
              const SizedBox(height: 12),
              if (noFilters)
                FilledButton.icon(
                  onPressed: _showCreateProduct,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addProduct),
                ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 96 + bottomInset),
      children: provider.products
          .map((product) => _buildProductCard(context, product, l10n))
          .toList(),
    );
  }

  Widget _buildCategoryChip(String key, String label, String selectedCategory) {
    final isSelected = selectedCategory == key;
    return AppChip(
      label: label,
      isSelected: isSelected,
      onTap: () {
        context.read<ProductProvider>().setCategory(key);
      },
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    ProductRecord product,
    AppLocalizations l10n,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final price = '₹${(product.sellingPricePaise / 100).toStringAsFixed(0)}';
    final statusLabel = product.deletedAt != null
        ? 'Deleted'
        : (product.active ? 'Active' : 'Inactive');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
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
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${product.category} • ${product.defaultUnit} • $statusLabel',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                      if (product.sku.isNotEmpty)
                        Text(
                          'SKU: ${product.sku}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      price,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'GST ${product.gstPercent}%',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (product.deletedAt == null)
                  IconButton(
                    tooltip: product.favorite ? 'Unfavourite' : 'Favourite',
                    onPressed: () =>
                        context.read<ProductProvider>().toggleFavorite(product),
                    icon: Icon(
                      product.favorite ? Icons.star : Icons.star_border,
                      color: product.favorite ? Colors.amber : null,
                    ),
                  )
                else
                  const SizedBox(width: 48),
                const Spacer(),
                if (product.deletedAt == null)
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () => _showEditProduct(product),
                        icon: const Icon(Icons.edit),
                        label: Text(l10n.edit),
                      ),
                      const SizedBox(width: 4),
                      TextButton.icon(
                        onPressed: () => _confirmDelete(product),
                        icon: const Icon(Icons.delete_outline),
                        label: Text(l10n.delete),
                      ),
                    ],
                  )
                else
                  TextButton.icon(
                    onPressed: () => context
                        .read<ProductProvider>()
                        .restoreProduct(product.id),
                    icon: const Icon(Icons.restore),
                    label: const Text('Restore'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    final provider = context.read<ProductProvider>();
    final l10n = AppLocalizations.of(context)!;
    var localTrack = provider.trackInventory;
    var localShowActive = provider.showActive;
    var localShowInactive = provider.showInactive;
    var localFavoriteOnly = provider.favoriteOnly;
    var localShowDeleted = provider.showDeleted;

    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateModal) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.filterProducts,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: localTrack == null
                      ? 'all'
                      : (localTrack == true ? 'yes' : 'no'),
                  decoration:
                      const InputDecoration(labelText: 'Track Inventory'),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All')),
                    DropdownMenuItem(value: 'yes', child: Text('Yes')),
                    DropdownMenuItem(value: 'no', child: Text('No')),
                  ],
                  onChanged: (value) {
                    setStateModal(() {
                      if (value == 'yes') {
                        localTrack = true;
                      } else if (value == 'no') {
                        localTrack = false;
                      } else {
                        localTrack = null;
                      }
                    });
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  value: localShowActive,
                  onChanged: (value) =>
                      setStateModal(() => localShowActive = value),
                  title: const Text('Active'),
                  contentPadding: EdgeInsets.zero,
                ),
                SwitchListTile(
                  value: localShowInactive,
                  onChanged: (value) =>
                      setStateModal(() => localShowInactive = value),
                  title: const Text('Inactive'),
                  contentPadding: EdgeInsets.zero,
                ),
                SwitchListTile(
                  value: localFavoriteOnly,
                  onChanged: (value) =>
                      setStateModal(() => localFavoriteOnly = value),
                  title: const Text('Favourite Only'),
                  contentPadding: EdgeInsets.zero,
                ),
                SwitchListTile(
                  value: localShowDeleted,
                  onChanged: (value) =>
                      setStateModal(() => localShowDeleted = value),
                  title: const Text('Show Deleted'),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      await provider.setTrackInventory(localTrack);
                      await provider.setStatusFilters(
                        showActive: localShowActive,
                        showInactive: localShowInactive,
                      );
                      await provider.setFavoriteOnly(localFavoriteOnly);
                      await provider.setShowDeleted(localShowDeleted);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    },
                    child: Text(l10n.applyFilters),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showCreateProduct() async {
    final provider = context.read<ProductProvider>();
    final input = await _showProductFormDialog();
    if (input == null) return;

    try {
      await provider.createProduct(input);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product added successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_friendlyErrorMessage(e))),
      );
    }
  }

  Future<void> _showEditProduct(ProductRecord product) async {
    final provider = context.read<ProductProvider>();
    final input = await _showProductFormDialog(existing: product);
    if (input == null) return;

    try {
      await provider.updateProduct(product.id, input);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product updated successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_friendlyErrorMessage(e))),
      );
    }
  }

  Future<void> _confirmDelete(ProductRecord product) async {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<ProductProvider>();
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.delete),
        content: Text('Hide ${product.name} from product list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;
    await provider.deleteProduct(product.id);
  }

  Future<ProductUpsertInput?> _showProductFormDialog({
    ProductRecord? existing,
  }) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final sellingController = TextEditingController(
      text: existing == null
          ? ''
          : (existing.sellingPricePaise / 100).toStringAsFixed(0),
    );
    final purchaseController = TextEditingController(
      text: existing?.purchasePricePaise == null
          ? ''
          : ((existing!.purchasePricePaise!) / 100).toStringAsFixed(0),
    );
    final gstController =
        TextEditingController(text: (existing?.gstPercent ?? 12).toString());
    final skuController = TextEditingController(text: existing?.sku ?? '');
    final manufacturerBarcodeController =
        TextEditingController(text: existing?.manufacturerBarcode ?? '');
    final florapriseBarcodeController =
        TextEditingController(text: existing?.florapriseBarcode ?? '');
    final supplierController =
        TextEditingController(text: existing?.supplier ?? '');
    final notesController = TextEditingController(text: existing?.notes ?? '');
    final minStockController = TextEditingController(
      text: (existing?.minStock ?? 0).toString(),
    );

    var category = existing?.category ?? 'Other';
    var defaultUnit = existing?.defaultUnit ??
        ProductRepository.defaultUnitForCategory(category);
    var trackInventory = existing?.trackInventory ?? false;
    var minStock = int.tryParse(minStockController.text.trim()) ?? 0;
    var active = existing?.active ?? true;
    var favorite = existing?.favorite ?? false;
    var unitManuallyChanged = existing != null &&
        existing.defaultUnit !=
            ProductRepository.defaultUnitForCategory(category);

    return showDialog<ProductUpsertInput>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(existing == null ? 'Add Product' : 'Edit Product'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration:
                        const InputDecoration(labelText: 'Product Name *'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category *'),
                    items: ProductRepository.allowedCategories
                        .map(
                          (c) => DropdownMenuItem(value: c, child: Text(c)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      final previousCategory = category;
                      setStateDialog(() {
                        category = value;
                        final previousDefault =
                            ProductRepository.defaultUnitForCategory(
                          previousCategory,
                        );
                        if (!unitManuallyChanged ||
                            defaultUnit == previousDefault) {
                          defaultUnit =
                              ProductRepository.defaultUnitForCategory(value);
                          unitManuallyChanged = false;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: defaultUnit,
                    decoration:
                        const InputDecoration(labelText: 'Default Unit *'),
                    items: ProductRepository.allowedUnits
                        .map(
                          (unit) =>
                              DropdownMenuItem(value: unit, child: Text(unit)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setStateDialog(() {
                        defaultUnit = value;
                        unitManuallyChanged = value !=
                            ProductRepository.defaultUnitForCategory(category);
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: sellingController,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Selling Price *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: purchaseController,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Purchase Price'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: gstController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'GST %'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: skuController,
                    decoration: const InputDecoration(labelText: 'SKU'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: manufacturerBarcodeController,
                    decoration: const InputDecoration(
                        labelText: 'Manufacturer Barcode'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: florapriseBarcodeController,
                    decoration:
                        const InputDecoration(labelText: 'Floraprise Barcode'),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    value: trackInventory,
                    onChanged: (value) =>
                        setStateDialog(() => trackInventory = value),
                    title: const Text('Track Inventory'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (trackInventory)
                    TextField(
                      controller: minStockController,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Minimum Stock'),
                      onChanged: (value) =>
                          minStock = int.tryParse(value.trim()) ?? 0,
                    ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: supplierController,
                    decoration: const InputDecoration(labelText: 'Supplier'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    value: active,
                    onChanged: (value) => setStateDialog(() => active = value),
                    title: const Text('Active'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  SwitchListTile(
                    value: favorite,
                    onChanged: (value) =>
                        setStateDialog(() => favorite = value),
                    title: const Text('Favourite'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                final sellingRupees =
                    int.tryParse(sellingController.text.trim()) ?? -1;
                final purchaseRupees =
                    int.tryParse(purchaseController.text.trim());
                final gstPercent = int.tryParse(gstController.text.trim()) ?? 0;

                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Product Name is required.')),
                  );
                  return;
                }

                if (sellingRupees < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Selling Price cannot be negative.'),
                    ),
                  );
                  return;
                }

                if (purchaseRupees != null && purchaseRupees < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Purchase Price cannot be negative.'),
                    ),
                  );
                  return;
                }

                Navigator.pop(
                  context,
                  ProductUpsertInput(
                    name: name,
                    category: category,
                    defaultUnit: defaultUnit,
                    sellingPricePaise: sellingRupees * 100,
                    purchasePricePaise:
                        purchaseRupees == null ? null : purchaseRupees * 100,
                    gstPercent: gstPercent,
                    sku: skuController.text.trim(),
                    manufacturerBarcode:
                        manufacturerBarcodeController.text.trim(),
                    florapriseBarcode: florapriseBarcodeController.text.trim(),
                    trackInventory: trackInventory,
                    minStock: minStock,
                    supplier: supplierController.text.trim(),
                    notes: notesController.text.trim(),
                    active: active,
                    favorite: favorite,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  String _friendlyErrorMessage(Object error) {
    final text = error.toString();
    if (text.contains('UNIQUE constraint failed')) {
      return 'Barcode/SKU must be unique.';
    }
    if (text.contains('Product name is required')) {
      return 'Product Name is required.';
    }
    if (text.contains('Selling price cannot be negative')) {
      return 'Selling Price cannot be negative.';
    }
    if (text.contains('Purchase price cannot be negative')) {
      return 'Purchase Price cannot be negative.';
    }
    return 'Could not save product. Please try again.';
  }
}
