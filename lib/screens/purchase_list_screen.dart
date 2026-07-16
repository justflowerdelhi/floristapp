import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';
import '../providers/purchase_provider.dart';
import '../data/repositories/purchase_repository.dart';
import '../widgets/common_widgets.dart';

class PurchaseListScreen extends StatefulWidget {
  const PurchaseListScreen({super.key});

  @override
  State<PurchaseListScreen> createState() => _PurchaseListScreenState();
}

class _PurchaseListScreenState extends State<PurchaseListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        context.read<PurchaseProvider>().loadItems();
      }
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.purchaseList),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareWhatsApp(context),
          ),
        ],
      ),
      body: Consumer<PurchaseProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(provider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.refresh(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          final groupedItems = provider.groupedItems;

          if (groupedItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_basket_outlined, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noItems,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.addFirstItem),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.search,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) => provider.setSearchQuery(value),
                ),
              ),
              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    FilterChip(
                      label: Text(l10n.all),
                      selected: provider.filterStatus == 'all',
                      onSelected: (_) => provider.setStatusFilter('all'),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text(l10n.pending),
                      selected: provider.filterStatus == 'pending',
                      onSelected: (_) => provider.setStatusFilter('pending'),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text(l10n.purchased),
                      selected: provider.filterStatus == 'purchased',
                      onSelected: (_) => provider.setStatusFilter('purchased'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // List
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 96 + bottomInset),
                  children: groupedItems.entries.map((entry) {
                    return _buildCategorySection(context, entry.key, entry.value);
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'autoSuggest',
            onPressed: () => _generateAutoSuggest(context),
            icon: const Icon(Icons.auto_awesome),
            label: Text(l10n.generateAutoSuggest),
            backgroundColor: Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(height: 8),
          FloatingActionButton.extended(
            heroTag: 'addItem',
            onPressed: () => _showAddItemDialog(context),
            icon: const Icon(Icons.add),
            label: Text(l10n.addItem),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(BuildContext context, String category, List items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            category,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ),
        ...items.map((item) => _buildItemCard(context, item)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildItemCard(BuildContext context, PurchaseListItem item) {
    return AppCard(
      child: Row(
        children: [
          Checkbox(
            value: item.purchased,
            onChanged: (_) => context.read<PurchaseProvider>().togglePurchased(item.id),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration: item.purchased ? TextDecoration.lineThrough : null,
                    color: item.purchased ? Colors.grey : null,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('${item.quantity} ${item.unit}'),
                    if (item.supplier != null && item.supplier!.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text('• ${item.supplier}'),
                    ],
                  ],
                ),
                if (item.remarks != null && item.remarks!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.remarks!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildPriorityBadge(item.priority),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'edit') {
                _showEditItemDialog(context, item);
              } else if (value == 'delete') {
                _showDeleteConfirmDialog(context, item);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 20),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityBadge(String priority) {
    Color color;
    switch (priority.toLowerCase()) {
      case 'high':
        color = Colors.red;
        break;
      case 'low':
        color = Colors.green;
        break;
      default:
        color = Colors.orange;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        priority,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _AddItemDialog(),
    );
  }

  void _showEditItemDialog(BuildContext context, PurchaseListItem item) {
    showDialog(
      context: context,
      builder: (context) => _EditItemDialog(item: item),
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, PurchaseListItem item) {
    final l10n = AppLocalizations.of(context)!;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteItem),
        content: Text('${l10n.deleteItem} ${item.productName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              final success = await context.read<PurchaseProvider>().deleteItem(item.id);
              if (context.mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.itemDeleted)),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.failedToDelete)),
                  );
                }
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => Consumer<PurchaseProvider>(
        builder: (context, provider, child) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.filters,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                Text(l10n.filters, style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    FilterChip(
                      label: Text(l10n.all),
                      selected: provider.filterCategory == 'all',
                      onSelected: (_) => provider.setCategoryFilter('all'),
                    ),
                    ...provider.categories.map((cat) => FilterChip(
                      label: Text(cat),
                      selected: provider.filterCategory == cat,
                      onSelected: (_) => provider.setCategoryFilter(cat),
                    )),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          provider.clearFilters();
                          Navigator.pop(context);
                        },
                        child: Text(l10n.clearFilters),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.applyFilters),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _shareWhatsApp(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<PurchaseProvider>();
    final message = provider.generateWhatsAppText('JUST FLOWERS');
    
    final waUri = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent(message)}',
    );

    if (await launchUrl(waUri, mode: LaunchMode.externalApplication)) {
      return;
    }

    final fallback = Uri.parse(
      'https://api.whatsapp.com/send?text=${Uri.encodeComponent(message)}',
    );
    if (await launchUrl(fallback, mode: LaunchMode.externalApplication)) {
      return;
    }

    if (!context.mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Unable to open WhatsApp on this device')),
    );
  }

  void _generateAutoSuggest(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.generateAutoSuggest),
        content: Text(l10n.autoSuggestDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context.read<PurchaseProvider>().generateAutoSuggestedItems();
              if (context.mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.itemAdded)),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.failedToAdd)),
                  );
                }
              }
            },
            child: Text(l10n.generate),
          ),
        ],
      ),
    );
  }
}

class _AddItemDialog extends StatefulWidget {
  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedProductId;
  int _quantity = 1;
  String _unit = 'Piece';
  String _supplier = '';
  String _priority = 'Normal';
  String _remarks = '';
  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;
  late TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(text: _quantity.toString());
    _loadProducts();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    final provider = context.read<PurchaseProvider>();
    final products = await provider.getInventoryTrackedProducts();
    setState(() {
      _products = products;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    if (_isLoading) {
      return const AlertDialog(
        content: Center(child: CircularProgressIndicator()),
      );
    }

    return AlertDialog(
      title: Text(l10n.addItem),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Select Product'),
                initialValue: _selectedProductId,
                items: _products.map((product) {
                  return DropdownMenuItem<int>(
                    value: product['id'] as int,
                    child: Text('${product['name']} (${product['category']})'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedProductId = value;
                    if (value != null) {
                      final product = _products.firstWhere((p) => p['id'] == value);
                      _unit = product['default_unit'] as String;
                    }
                  });
                },
                validator: (value) => value == null ? l10n.selectProduct : null,
              ),
              const SizedBox(height: 16),
              _buildQuantityStepper(l10n),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Enter Supplier (Optional)'),
                onChanged: (value) => _supplier = value,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Priority'),
                initialValue: _priority,
                items: const [
                  DropdownMenuItem(value: 'High', child: Text('High')),
                  DropdownMenuItem(value: 'Normal', child: Text('Normal')),
                  DropdownMenuItem(value: 'Low', child: Text('Low')),
                ],
                onChanged: (value) => _priority = value!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Enter Remarks (Optional)'),
                onChanged: (value) => _remarks = value,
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
          onPressed: () async {
            if (_formKey.currentState!.validate()) {
              final success = await context.read<PurchaseProvider>().addItem(
                productId: _selectedProductId!,
                quantity: _quantity,
                unit: _unit,
                supplier: _supplier.isEmpty ? null : _supplier,
                priority: _priority,
                remarks: _remarks.isEmpty ? null : _remarks,
              );
              if (context.mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.itemAdded)),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.failedToAdd)),
                  );
                }
              }
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }

  Widget _buildQuantityStepper(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.quantity),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: _quantity > 1
                  ? () {
                      setState(() {
                        _quantity--;
                        _quantityController.text = _quantity.toString();
                      });
                    }
                  : null,
            ),
            SizedBox(
              width: 80,
              child: TextFormField(
                controller: _quantityController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final qty = int.tryParse(value);
                  if (qty != null && qty > 0) {
                    setState(() => _quantity = qty);
                  }
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                setState(() {
                  _quantity++;
                  _quantityController.text = _quantity.toString();
                });
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _EditItemDialog extends StatefulWidget {
  final PurchaseListItem item;
  
  const _EditItemDialog({required this.item});

  @override
  State<_EditItemDialog> createState() => _EditItemDialogState();
}

class _EditItemDialogState extends State<_EditItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late int _quantity;
  late String _unit;
  late String _supplier;
  late String _priority;
  late String _remarks;
  late TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();
    _quantity = widget.item.quantity;
    _unit = widget.item.unit;
    _supplier = widget.item.supplier ?? '';
    _priority = widget.item.priority;
    _remarks = widget.item.remarks ?? '';
    _quantityController = TextEditingController(text: _quantity.toString());
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return AlertDialog(
      title: Text(l10n.editItem),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.item.productName, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildQuantityStepper(l10n),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _supplier,
                decoration: const InputDecoration(labelText: 'Enter Supplier (Optional)'),
                onChanged: (value) => _supplier = value,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Priority'),
                initialValue: _priority,
                items: const [
                  DropdownMenuItem(value: 'High', child: Text('High')),
                  DropdownMenuItem(value: 'Normal', child: Text('Normal')),
                  DropdownMenuItem(value: 'Low', child: Text('Low')),
                ],
                onChanged: (value) => _priority = value!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _remarks,
                decoration: const InputDecoration(labelText: 'Enter Remarks (Optional)'),
                onChanged: (value) => _remarks = value,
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
          onPressed: () async {
            final success = await context.read<PurchaseProvider>().updateItem(
              id: widget.item.id,
              quantity: _quantity,
              unit: _unit,
              supplier: _supplier.isEmpty ? null : _supplier,
              priority: _priority,
              remarks: _remarks.isEmpty ? null : _remarks,
            );
            if (context.mounted) {
              Navigator.pop(context);
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.itemUpdated)),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.failedToUpdate)),
                );
              }
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }

  Widget _buildQuantityStepper(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.quantity),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: _quantity > 1
                  ? () {
                      setState(() {
                        _quantity--;
                        _quantityController.text = _quantity.toString();
                      });
                    }
                  : null,
            ),
            SizedBox(
              width: 80,
              child: TextFormField(
                controller: _quantityController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final qty = int.tryParse(value);
                  if (qty != null && qty > 0) {
                    setState(() => _quantity = qty);
                  }
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                setState(() {
                  _quantity++;
                  _quantityController.text = _quantity.toString();
                });
              },
            ),
          ],
        ),
      ],
    );
  }
}
