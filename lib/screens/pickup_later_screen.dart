import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../managers/business_settings_manager.dart';
import '../models/payment_split.dart';
import '../models/walk_in_enums.dart';
import '../models/walk_in_line_item.dart';
import '../models/walk_in_session.dart';
import '../providers/design_provider.dart';
import '../providers/walk_in_session_provider.dart';
import '../utils/locale_formatter.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_picker_sheet.dart';
import 'my_designs_screen.dart';

class PickupLaterScreen extends StatefulWidget {
  const PickupLaterScreen({super.key});

  @override
  State<PickupLaterScreen> createState() => _PickupLaterScreenState();
}

class _PickupLaterScreenState extends State<PickupLaterScreen> {
  static const FulfilmentType _fulfilmentType = FulfilmentType.pickupLater;
  final BusinessSettingsManager _businessSettingsManager =
      BusinessSettingsManager();
  final List<_ProductItem> _products = [];
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _occasionController = TextEditingController();
  String? _selectedPayment;
  DateTime? _pickupDate;
  TimeOfDay? _pickupTime;
  _CustomerInfo? _customerInfo;
  bool _gstRegistered = true;
  String _shopName = 'My Flower Shop';
  String _businessPhone = '';
  String _businessAddress = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBusinessSettings();
      _loadDraftSession();
    });
  }

  Future<void> _loadBusinessSettings() async {
    final settings = await _businessSettingsManager.load();
    if (!mounted) return;
    setState(() {
      _gstRegistered = settings.gstRegistered;
      _shopName = settings.shopName;
      _businessPhone = settings.phone;
      _businessAddress = settings.address;
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _customerNameController.dispose();
    _occasionController.dispose();
    super.dispose();
  }

  int get _subtotalPaise {
    return _products.fold(0, (sum, product) {
      final unitPaise = _parseCurrencyToPaise(product.price);
      return sum + (unitPaise * product.quantity);
    });
  }

  int get _gstAmountPaise {
    if (!_gstRegistered) {
      return 0;
    }
    return _products.fold(0, (sum, product) {
      final unitPaise = _parseCurrencyToPaise(product.price);
      final lineSubtotal = unitPaise * product.quantity;
      final gst = (lineSubtotal * product.gstPercent) ~/ 100;
      return sum + gst;
    });
  }

  int get _totalAmountPaise {
    return _subtotalPaise + _gstAmountPaise;
  }

  Future<void> _loadDraftSession() async {
    final provider = context.read<WalkInSessionProvider>();
    await provider.initialize(_fulfilmentType);
    final session = provider.session;

    if (!mounted) return;
    setState(() {
      _products
        ..clear()
        ..addAll(
          session.lines.map(
            (line) => _ProductItem(
              productId: line.productId,
              trackInventory: line.productId != null,
              designId: line.description,
              quantity: line.quantity,
              price: _formatPaise(context, line.unitPricePaise),
              unit: 'Piece',
              discount: line.discountPaise > 0
                  ? _formatPaise(context, line.discountPaise)
                  : null,
              gstPercent: line.gstPercent,
              source: line.source,
            ),
          ),
        );

      _phoneController.text = session.customerPhone;
      _customerNameController.text = session.customerName;
      _occasionController.text = session.occasion;
      _pickupDate = session.scheduledAt;
      if (session.scheduledAt != null) {
        _pickupTime = TimeOfDay.fromDateTime(session.scheduledAt!);
      }

      if (session.payments.length == 1) {
        _selectedPayment = _paymentToLabel(session.payments.first.method);
      } else if (session.payments.length > 1) {
        _selectedPayment = 'Mixed';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pickupLater),
        actions: [
          TextButton(
            onPressed: _saveDraft,
            child: Text(l10n.saveDraft),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProductSection(colorScheme, l10n),
                  const SizedBox(height: 8),
                  _buildPickupScheduleSection(colorScheme, l10n),
                  const SizedBox(height: 8),
                  _buildCustomerSection(colorScheme, l10n),
                  const SizedBox(height: 8),
                  _buildPaymentSection(colorScheme, l10n),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          _buildBottomSummary(colorScheme, l10n),
        ],
      ),
    );
  }

  Widget _buildProductSection(ColorScheme colorScheme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.products,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ..._products.asMap().entries.map((entry) {
          final index = entry.key;
          final product = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (product.attachmentPath != null &&
                          product.attachmentPath!.isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(product.attachmentPath!),
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 52,
                                height: 52,
                                color: Colors.grey.shade200,
                                alignment: Alignment.center,
                                child: const Icon(Icons.image_not_supported),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.designId,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _quantityUnitLabel(product),
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          setState(() => _products.removeAt(index));
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuantitySelector(product, index),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        product.price,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Rate ${product.price}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(
                        'Amount ${_formatPaise(context, _parseCurrencyToPaise(product.price) * product.quantity)}',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (product.discount != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          l10n.discountLabel,
                          style: const TextStyle(fontSize: 11),
                        ),
                        Text(
                          product.discount!,
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _showAddProductOptions(context),
          icon: const Icon(Icons.add),
          label: Text(
            _products.isEmpty ? 'Add Product to cart' : l10n.addAnotherProduct,
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
          ),
        ),
      ],
    );
  }

  Widget _buildQuantitySelector(_ProductItem product, int index) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.remove),
          onPressed: product.quantity > 1
              ? () {
                  setState(() {
                    _products[index] =
                        product.copyWith(quantity: product.quantity - 1);
                  });
                }
              : null,
          style: IconButton.styleFrom(
            minimumSize: const Size(40, 40),
          ),
        ),
        Container(
          width: 48,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${product.quantity}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            setState(() {
              _products[index] =
                  product.copyWith(quantity: product.quantity + 1);
            });
          },
          style: IconButton.styleFrom(
            minimumSize: const Size(40, 40),
          ),
        ),
      ],
    );
  }

  Widget _buildPickupScheduleSection(
      ColorScheme colorScheme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.pickupSchedule,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        AppCard(
          child: Column(
            children: [
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                leading: Icon(Icons.calendar_today,
                    color: colorScheme.primary, size: 20),
                title: Text(
                  _pickupDate != null
                      ? '${_pickupDate!.day}/${_pickupDate!.month}/${_pickupDate!.year}'
                      : l10n.pickupDate,
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => _selectPickupDate(context),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                leading: Icon(Icons.access_time,
                    color: colorScheme.primary, size: 20),
                title: Text(
                  _pickupTime != null
                      ? '${_pickupTime!.hour}:${_pickupTime!.minute.toString().padLeft(2, '0')}'
                      : l10n.pickupTime,
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => _selectPickupTime(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerSection(ColorScheme colorScheme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.customer,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        AppCard(
          child: Column(
            children: [
              TextField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: l10n.phoneNumber,
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                keyboardType: TextInputType.phone,
                onChanged: (value) {
                  if (value.length == 10) {
                    _lookupCustomer(value);
                  }
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _customerNameController,
                decoration: InputDecoration(
                  labelText: l10n.customerName,
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _occasionController,
                decoration: InputDecoration(
                  labelText: l10n.occasionOptional,
                  prefixIcon: const Icon(Icons.celebration),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
              ),
              if (_customerInfo != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info,
                              color: colorScheme.primary, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            l10n.existingCustomer,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _buildCustomerInfoRow(l10n.previousOrders,
                          '${_customerInfo!.previousOrders}'),
                      _buildCustomerInfoRow(l10n.lifetimePurchase,
                          _customerInfo!.lifetimePurchase),
                      _buildCustomerInfoRow(
                          l10n.lastOrder, _customerInfo!.lastOrder),
                      _buildCustomerInfoRow(
                          l10n.favouriteDesign, _customerInfo!.favouriteDesign),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSection(ColorScheme colorScheme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.payment,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _buildPaymentChip(l10n.cash, Icons.payments, colorScheme),
            _buildPaymentChip(l10n.upi, Icons.qr_code_scanner, colorScheme),
            _buildPaymentChip(l10n.card, Icons.credit_card, colorScheme),
            _buildPaymentChip(l10n.mixed, Icons.call_split, colorScheme),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentChip(
      String label, IconData icon, ColorScheme colorScheme) {
    final isSelected = _selectedPayment == label;
    return InkWell(
      onTap: () => setState(() => _selectedPayment = label),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color:
              isSelected ? colorScheme.primaryContainer : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colorScheme.primary : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 20,
                color: isSelected ? colorScheme.primary : Colors.grey.shade700),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? colorScheme.primary : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSummary(ColorScheme colorScheme, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.subtotal,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    _formatPaise(context, _subtotalPaise),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (_gstRegistered)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.gst,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      _formatPaise(context, _gstAmountPaise),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.grandTotal,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _formatPaise(context, _totalAmountPaise),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _products.isEmpty ? null : _saveOrder,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.saveOrder,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddProductOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.addProduct,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.inventory_2_rounded, size: 32),
                  title: const Text('Products'),
                  subtitle: const Text('Select from Product catalogue'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickFromProducts(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.qr_code_scanner, size: 32),
                  title: Text(l10n.scanBarcode),
                  subtitle: Text(l10n.scanProductBarcode),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showBarcodeScanner(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt, size: 32),
                  title: Text(l10n.takePicture),
                  subtitle: Text(l10n.captureProductPhoto),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickFromCamera(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo, size: 32),
                  title: const Text('Gallery'),
                  subtitle: Text(l10n.captureProductPhoto),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickFromGallery(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library, size: 32),
                  title: Text(l10n.myDesigns),
                  subtitle: Text(l10n.selectFromDesignLibrary),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickFromMyDesigns(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.edit, size: 32),
                  title: Text(l10n.manualEntry),
                  subtitle: Text(l10n.typeProductDetails),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showManualEntry(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBarcodeScanner(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Scanner support will be available in Version 2'),
      ),
    );
  }

  Future<void> _pickFromProducts(BuildContext context) async {
    final selected = await showProductPickerSheet(context);
    if (selected == null || !mounted) return;

    await _showBillItemDialog(
      source: 'product',
      initialDescription: selected.name,
      initialAmount: (selected.sellingPricePaise / 100).toStringAsFixed(0),
      productId: selected.id,
      trackInventory: selected.trackInventory,
      gstPercentOverride: selected.gstPercent,
      amountOnly: true,
    );
    setState(() {
      _products.add(
        _ProductItem(
          productId: selected.id,
          trackInventory: selected.trackInventory,
          designId: selected.name,
          quantity: 1,
          price: _formatPaise(context, selected.sellingPricePaise),
          unit: selected.defaultUnit,
          gstPercent: _gstRegistered ? selected.gstPercent : 0,
          source: 'product',
        ),
      );
    });
  }

  Future<void> _pickFromCamera(BuildContext context) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;

    await _showBillItemDialog(
      source: 'camera',
      initialDescription: 'Camera: ${p.basename(image.path)}',
      attachmentPath: image.path,
      showPreview: true,
      showSaveAsDesign: true,
    );
  }

  Future<void> _pickFromGallery(BuildContext context) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;

    await _showBillItemDialog(
      source: 'gallery',
      initialDescription: 'Gallery: ${p.basename(image.path)}',
      attachmentPath: image.path,
      showPreview: true,
      showSaveAsDesign: true,
    );
  }

  Future<void> _pickFromMyDesigns(BuildContext context) async {
    final selected = await Navigator.push<SelectedDesign>(
      context,
      MaterialPageRoute(
        builder: (context) => const MyDesignsScreen(isSelectionMode: true),
      ),
    );
    if (selected == null || !mounted) return;

    final description = selected.description.trim().isNotEmpty
        ? selected.description.trim()
        : selected.designId.trim();

    await _showBillItemDialog(
      source: 'design',
      initialDescription: description,
      initialAmount: selected.price,
      attachmentPath: selected.imagePath,
      note: selected.description,
      showPreview: selected.imagePath != null,
    );
  }

  Future<void> _showBillItemDialog({
    required String source,
    required String initialDescription,
    String? initialAmount,
    String? attachmentPath,
    String? note,
    int? productId,
    bool trackInventory = false,
    int? gstPercentOverride,
    bool amountOnly = false,
    bool showPreview = false,
    bool showSaveAsDesign = false,
  }) async {
    final designProvider = context.read<DesignProvider>();
    final descriptionController =
        TextEditingController(text: initialDescription.trim());
    final amountController = TextEditingController(
      text: initialAmount == null
          ? ''
          : initialAmount.replaceAll('₹', '').replaceAll(',', '').trim(),
    );
    var saveAsDesign = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add to Bill'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showPreview && attachmentPath != null) ...[
                      const Text(
                        'Image Preview',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(attachmentPath),
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 140,
                              color: Colors.grey.shade200,
                              alignment: Alignment.center,
                              child: const Text('Preview not available'),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (!amountOnly) ...[
                      TextField(
                        controller: descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixText: '₹',
                      ),
                    ),
                    if (showSaveAsDesign && attachmentPath != null) ...[
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: saveAsDesign,
                        onChanged: (value) {
                          setDialogState(() => saveAsDesign = value ?? false);
                        },
                        title: const Text('Save this as a new Design'),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final description = amountOnly
                        ? initialDescription.trim()
                        : descriptionController.text.trim();
                    final amountRupees = int.tryParse(
                          amountController.text
                              .replaceAll('₹', '')
                              .replaceAll(',', '')
                              .trim(),
                        ) ??
                        0;

                    if (amountRupees <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter the selling amount.'),
                        ),
                      );
                      return;
                    }

                    if (description.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter product description.'),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      _products.add(
                        _ProductItem(
                          productId: productId,
                          trackInventory: trackInventory,
                          designId: description,
                          quantity: 1,
                          price: '₹$amountRupees',
                          gstPercent:
                              _gstRegistered ? (gstPercentOverride ?? 12) : 0,
                          source: source,
                          attachmentPath: attachmentPath,
                          note: note,
                        ),
                      );
                    });

                    Navigator.pop(dialogContext);

                    if (saveAsDesign && attachmentPath != null) {
                      await designProvider.createDesign(
                        imagePath: attachmentPath,
                        description: description,
                        sellingPricePaise: amountRupees * 100,
                      );
                    }
                  },
                  child: const Text('Add to Bill'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showManualEntry(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final descriptionController = TextEditingController();
    final priceController = TextEditingController();
    final discountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.manualEntry),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: l10n.designIdOrDescription,
                hintText: l10n.eG20RedRosesCustomArrangement,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              decoration: InputDecoration(
                labelText: l10n.sellingPrice,
                hintText: l10n.eG850,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: discountController,
              decoration: InputDecoration(
                labelText: l10n.discountOptional,
                hintText: l10n.eG50,
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final description = descriptionController.text.trim();
              final amount = int.tryParse(
                    priceController.text
                        .replaceAll('₹', '')
                        .replaceAll(',', '')
                        .trim(),
                  ) ??
                  0;

              if (description.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter product description.'),
                  ),
                );
                return;
              }

              if (amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter the selling amount.'),
                  ),
                );
                return;
              }

              setState(() {
                _products.add(_ProductItem(
                  designId: description,
                  quantity: 1,
                  price: '₹$amount',
                  discount: discountController.text.isNotEmpty
                      ? discountController.text
                      : null,
                ));
              });
              Navigator.pop(context);
            },
            child: Text(l10n.add),
          ),
        ],
      ),
    );
  }

  void _selectPickupDate(BuildContext context) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null) {
      setState(() => _pickupDate = selected);
    }
  }

  void _selectPickupTime(BuildContext context) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (selected != null) {
      setState(() => _pickupTime = selected);
    }
  }

  Future<void> _lookupCustomer(String phone) async {
    final provider = context.read<WalkInSessionProvider>();
    final customerName = await provider.lookupCustomerName(phone);
    if (!mounted) return;

    setState(() {
      if (customerName == null || customerName.isEmpty) {
        _customerInfo = null;
        return;
      }

      _customerInfo = _CustomerInfo(
        previousOrders: 0,
        lifetimePurchase: '₹0',
        lastOrder: 'N/A',
        favouriteDesign: 'N/A',
      );
      _customerNameController.text = customerName;
    });
  }

  Future<void> _saveOrder() async {
    final l10n = AppLocalizations.of(context)!;
    if (_selectedPayment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseSelectPaymentMethod)),
      );
      return;
    }

    final hasInvalidAmount =
        _products.any((item) => _parseCurrencyToPaise(item.price) <= 0);
    if (hasInvalidAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the selling amount.')),
      );
      return;
    }

    if (_pickupDate == null || _pickupTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseSelectPickupDateAndTime)),
      );
      return;
    }

    _syncProviderSession();
    final provider = context.read<WalkInSessionProvider>();
    final orderId = await provider.confirmOrder();
    if (!mounted) return;

    if (orderId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? l10n.couldNotSaveOrder)),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.orderSaved),
        content: Text(l10n.orderSavedAndAddedToScheduler),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.done),
            label: Text(l10n.done),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _printBill(context);
            },
            icon: const Icon(Icons.print),
            label: Text(l10n.printBill),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _shareWhatsApp(context, orderId);
            },
            icon: const Icon(Icons.share),
            label: Text(l10n.shareWhatsApp),
          ),
        ],
      ),
    );
  }

  Future<void> _saveDraft() async {
    final l10n = AppLocalizations.of(context)!;
    _syncProviderSession();
    final provider = context.read<WalkInSessionProvider>();
    await provider.saveDraft();

    if (!mounted) return;
    if (provider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error!)),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.draftSavedSuccessfully)),
    );
  }

  void _syncProviderSession() {
    final provider = context.read<WalkInSessionProvider>();
    final current = provider.session;
    final scheduledAt = (_pickupDate != null && _pickupTime != null)
        ? DateTime(
            _pickupDate!.year,
            _pickupDate!.month,
            _pickupDate!.day,
            _pickupTime!.hour,
            _pickupTime!.minute,
          )
        : null;

    provider.patchSession(
      WalkInSession(
        draftOrderId: current.draftOrderId,
        fulfilmentType: _fulfilmentType,
        lines: _products
            .map(
              (product) => WalkInLineItem(
                productId: product.trackInventory ? product.productId : null,
                description: product.designId,
                quantity: product.quantity,
                unitPricePaise: _parseCurrencyToPaise(product.price),
                discountPaise: _parseCurrencyToPaise(product.discount),
                gstPercent: _gstRegistered ? product.gstPercent : 0,
                source: product.source,
              ),
            )
            .toList(),
        customerPhone: _phoneController.text.trim(),
        customerName: _customerNameController.text.trim(),
        occasion: _occasionController.text.trim(),
        scheduledAt: scheduledAt,
        payments: _buildPayments(_totalAmountPaise),
      ),
    );
  }

  List<PaymentSplit> _buildPayments(int grandTotalPaise) {
    final l10n = AppLocalizations.of(context)!;
    if (_selectedPayment == null) {
      return const [];
    }

    final paymentMethod = _paymentMethodFromSelection(l10n);
    final isMixed = _selectedPayment == l10n.mixed;

    if (paymentMethod != null && !isMixed) {
      return [
        PaymentSplit(method: paymentMethod, amountPaise: grandTotalPaise)
      ];
    }

    if (isMixed) {
      final first = grandTotalPaise ~/ 2;
      return [
        PaymentSplit(method: PaymentMethod.cash, amountPaise: first),
        PaymentSplit(
          method: PaymentMethod.upi,
          amountPaise: grandTotalPaise - first,
        ),
      ];
    }

    return const [];
  }

  PaymentMethod? _paymentMethodFromSelection(AppLocalizations l10n) {
    if (_selectedPayment == l10n.cash) return PaymentMethod.cash;
    if (_selectedPayment == l10n.upi) return PaymentMethod.upi;
    if (_selectedPayment == l10n.card) return PaymentMethod.card;
    return null;
  }

  int _parseCurrencyToPaise(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 0;
    }

    final sanitized = value.replaceAll('₹', '').replaceAll(',', '').trim();
    final parsed = double.tryParse(sanitized) ?? 0;
    return (parsed * 100).round();
  }

  String _formatPaise(BuildContext context, int paise) {
    return LocaleFormatter.formatCurrency(context, paise);
  }

  String _paymentToLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.upi:
        return 'UPI';
      case PaymentMethod.card:
        return 'Card';
    }
  }

  void _printBill(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Printer support will be available in Version 2'),
      ),
    );
  }

  Future<void> _shareWhatsApp(BuildContext context, int orderId) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = _buildReceiptMessage(orderId);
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

    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Unable to open WhatsApp on this device')),
    );
  }

  String _buildReceiptMessage(int orderId) {
    final lines = <String>[
      _shopName,
      if (_businessPhone.isNotEmpty) 'Phone: $_businessPhone',
      if (_businessAddress.isNotEmpty) _businessAddress,
      'Receipt',
      'Order #$orderId',
      '',
      'Items:',
      ..._products.map(
        (item) => '- ${item.designId} x${item.quantity} (${item.price})',
      ),
      '',
      'Subtotal: ${_formatPaise(context, _subtotalPaise)}',
      if (_gstRegistered) 'GST: ${_formatPaise(context, _gstAmountPaise)}',
      'Grand Total: ${_formatPaise(context, _totalAmountPaise)}',
    ];
    return lines.join('\n');
  }

  String _quantityUnitLabel(_ProductItem product) {
    final unit = product.unit.trim().isEmpty ? 'Piece' : product.unit.trim();
    if (product.quantity == 1) {
      return '1 $unit';
    }
    return '${product.quantity} ${_pluralizeUnit(unit)}';
  }

  String _pluralizeUnit(String unit) {
    switch (unit) {
      case 'Stem':
        return 'Stems';
      case 'Bunch':
        return 'Bunches';
      case 'Piece':
        return 'Pieces';
      case 'Box':
        return 'Boxes';
      case 'Roll':
        return 'Rolls';
      case 'Pot':
        return 'Pots';
      case 'Packet':
        return 'Packets';
      case 'Kg':
        return 'Kgs';
      case 'Meter':
        return 'Meters';
      default:
        return '${unit}s';
    }
  }
}

class _ProductItem {
  final int? productId;
  final bool trackInventory;
  final String designId;
  final int quantity;
  final String price;
  final String unit;
  final String? discount;
  final int gstPercent;
  final String source;
  final String? attachmentPath;
  final String? note;

  _ProductItem({
    this.productId,
    this.trackInventory = false,
    required this.designId,
    required this.quantity,
    required this.price,
    this.discount,
    this.unit = 'Piece',
    this.gstPercent = 12,
    this.source = 'manual',
    this.attachmentPath,
    this.note,
  });

  _ProductItem copyWith({int? quantity}) {
    return _ProductItem(
      productId: productId,
      trackInventory: trackInventory,
      designId: designId,
      quantity: quantity ?? this.quantity,
      price: price,
      unit: unit,
      discount: discount,
      gstPercent: gstPercent,
      source: source,
      attachmentPath: attachmentPath,
      note: note,
    );
  }
}

class _CustomerInfo {
  final int previousOrders;
  final String lifetimePurchase;
  final String lastOrder;
  final String favouriteDesign;

  _CustomerInfo({
    required this.previousOrders,
    required this.lifetimePurchase,
    required this.lastOrder,
    required this.favouriteDesign,
  });
}
