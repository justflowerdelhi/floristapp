import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../managers/business_settings_manager.dart';
import '../data/repositories/product_repository.dart';
import '../models/payment_split.dart';
import '../models/walk_in_enums.dart';
import '../models/walk_in_line_item.dart';
import '../models/walk_in_session.dart';
import '../providers/design_provider.dart';
import '../providers/walk_in_session_provider.dart';
import '../services/discount_service.dart';
import '../utils/locale_formatter.dart';
import '../widgets/bill_discount_dialog.dart';
import '../widgets/camera_barcode_scanner_page.dart';
import '../widgets/common_widgets.dart';
import '../widgets/line_item_discount_dialog.dart';
import '../widgets/product_picker_sheet.dart';
import 'my_designs_screen.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({
    super.key,
    this.prefillCustomerId,
    this.prefillCustomerName,
    this.prefillCustomerPhone,
    this.prefillRecipientName,
    this.prefillOccasion,
  });

  final int? prefillCustomerId;
  final String? prefillCustomerName;
  final String? prefillCustomerPhone;
  final String? prefillRecipientName;
  final String? prefillOccasion;

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  static const FulfilmentType _fulfilmentType = FulfilmentType.delivery;
  static const String _deliveryChargeSource = 'delivery_charge';

  final BusinessSettingsManager _businessSettingsManager =
      BusinessSettingsManager();
  final ProductRepository _productRepository = ProductRepository();
  final List<_ProductItem> _products = [];
  final TextEditingController _recipientPhoneController =
      TextEditingController();
  final TextEditingController _recipientNameController =
      TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();
  final TextEditingController _cardMessageController = TextEditingController();
  final TextEditingController _specialInstructionsController =
      TextEditingController();
  final TextEditingController _deliveryChargeController =
      TextEditingController();
  final TextEditingController _senderPhoneController = TextEditingController();
  final TextEditingController _senderNameController = TextEditingController();
  final TextEditingController _amountReceivedController =
      TextEditingController();
  String _paymentStatus = 'Paid';
  String? _selectedPayment;
  DateTime? _deliveryDate;
  String? _selectedDeliverySlot;
  TimeOfDay? _customDeliveryTime;
  _CustomerInfo? _customerInfo;
  bool _gstRegistered = true;
  int _defaultDeliveryChargePaise = 0;
  String _shopName = 'My Flower Shop';
  String _businessPhone = '';
  String _businessAddress = '';
  String? _billDiscountType;
  int? _billDiscountValue;

  @override
  void initState() {
    super.initState();

    // Prefill data if provided
    if (widget.prefillCustomerPhone != null) {
      _senderPhoneController.text = widget.prefillCustomerPhone!;
    }
    if (widget.prefillCustomerName != null) {
      _senderNameController.text = widget.prefillCustomerName!;
    }
    if (widget.prefillOccasion != null) {
      // Delivery screen may not have an occasion field, but we can store it
      // For now, we'll skip this as delivery screen structure is different
    }
    if (widget.prefillRecipientName != null) {
      _recipientNameController.text = widget.prefillRecipientName!;
    }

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
      _defaultDeliveryChargePaise = settings.defaultDeliveryChargePaise;
      _shopName = settings.shopName;
      _businessPhone = settings.phone;
      _businessAddress = settings.address;
      if (_deliveryChargeController.text.trim().isEmpty) {
        _deliveryChargeController.text =
            (_defaultDeliveryChargePaise / 100).toStringAsFixed(0);
      }
      _upsertDeliveryChargeLine();
    });
  }

  @override
  void dispose() {
    _recipientPhoneController.dispose();
    _recipientNameController.dispose();
    _addressController.dispose();
    _pinCodeController.dispose();
    _landmarkController.dispose();
    _cardMessageController.dispose();
    _specialInstructionsController.dispose();
    _deliveryChargeController.dispose();
    _senderPhoneController.dispose();
    _senderNameController.dispose();
    _amountReceivedController.dispose();
    super.dispose();
  }

  int get _subtotalPaise {
    var subtotal = 0;
    for (final product in _products) {
      final unitPaise = _parseCurrencyToPaise(product.price);
      final lineSubtotal = unitPaise * product.quantity;
      var lineTotal = lineSubtotal;
      if (product.discountType != null && product.discountValue != null) {
        final lineDiscount = DiscountService.calculateLineDiscount(
          lineSubtotalPaise: lineSubtotal,
          discountType: product.discountType!,
          discountValue: product.discountValue!,
        );
        lineTotal -= lineDiscount;
      }
      subtotal += lineTotal;
    }
    return subtotal;
  }

  int get _gstAmountPaise {
    if (!_gstRegistered) {
      return 0;
    }

    var gstTotal = 0;
    for (final product in _products) {
      final unitPaise = _parseCurrencyToPaise(product.price);
      final lineSubtotal = unitPaise * product.quantity;
      var lineTotal = lineSubtotal;
      if (product.discountType != null && product.discountValue != null) {
        final lineDiscount = DiscountService.calculateLineDiscount(
          lineSubtotalPaise: lineSubtotal,
          discountType: product.discountType!,
          discountValue: product.discountValue!,
        );
        lineTotal -= lineDiscount;
      }

      final lineGst = (lineTotal * product.gstPercent / 100).round();
      gstTotal += lineGst;
    }

    return gstTotal;
  }

  int get _totalAmountPaise {
    var subtotal = _subtotalPaise;

    var gstTotal = 0;
    for (final product in _products) {
      final unitPaise = _parseCurrencyToPaise(product.price);
      final lineSubtotal = unitPaise * product.quantity;
      var lineTotal = lineSubtotal;
      if (product.discountType != null && product.discountValue != null) {
        final lineDiscount = DiscountService.calculateLineDiscount(
          lineSubtotalPaise: lineSubtotal,
          discountType: product.discountType!,
          discountValue: product.discountValue!,
        );
        lineTotal -= lineDiscount;
      }

      final lineGst = (lineTotal * product.gstPercent / 100).round();
      gstTotal += lineGst;
    }

    final billDiscount = _billDiscountType != null && _billDiscountValue != null
        ? DiscountService.calculateBillDiscount(
            subtotalPaise: subtotal,
            discountType: _billDiscountType!,
            discountValue: _billDiscountValue!,
          )
        : 0;

    final afterBillDiscount = subtotal - billDiscount;
    final unrounded = afterBillDiscount + gstTotal;
    final paise = unrounded % 100;
    final roundOff = paise >= 50 ? (100 - paise) : -paise;
    final grandTotal = unrounded + roundOff;

    return grandTotal;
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
              discount: line.discountType != null && line.discountValue != null
                  ? DiscountService.getDiscountDisplayText(
                      discountType: line.discountType!,
                      discountValue: line.discountValue!,
                    )
                  : null,
              discountType: line.discountType,
              discountValue: line.discountValue,
              gstPercent: line.gstPercent,
              source: line.source,
            ),
          ),
        );

      _senderPhoneController.text = session.customerPhone;
      _senderNameController.text = session.customerName;
      _recipientNameController.text = session.recipientName;
      _recipientPhoneController.text = session.recipientPhone;
      _addressController.text = session.deliveryAddress;
      _pinCodeController.text = session.deliveryPincode;
      _landmarkController.text = session.deliveryLandmark;
      _cardMessageController.text = session.cardMessage;
      _specialInstructionsController.text = session.specialInstructions;
      _deliveryDate = session.scheduledAt;
      _billDiscountType = session.billDiscountType;
      _billDiscountValue = session.billDiscountValue;
      if (session.deliverySlot.startsWith('custom_')) {
        _selectedDeliverySlot = 'custom';
        final raw = session.deliverySlot.replaceFirst('custom_', '');
        final parts = raw.split(':');
        if (parts.length == 2) {
          final hour = int.tryParse(parts[0]);
          final minute = int.tryParse(parts[1]);
          if (hour != null && minute != null) {
            _customDeliveryTime = TimeOfDay(hour: hour, minute: minute);
          }
        }
      } else {
        _selectedDeliverySlot = session.deliverySlot.trim().isEmpty
            ? _inferSlotFromDateTime(session.scheduledAt)
            : session.deliverySlot;
      }
      if (_selectedDeliverySlot == 'custom' && session.scheduledAt != null) {
        _customDeliveryTime = TimeOfDay.fromDateTime(session.scheduledAt!);
      }

      final chargeLine =
          _products.where((item) => item.source == _deliveryChargeSource);
      if (chargeLine.isNotEmpty) {
        _deliveryChargeController.text = chargeLine.first.price
            .replaceAll('₹', '')
            .replaceAll(',', '')
            .trim();
      } else if (_deliveryChargeController.text.trim().isEmpty) {
        _deliveryChargeController.text =
            (_defaultDeliveryChargePaise / 100).toStringAsFixed(0);
        _upsertDeliveryChargeLine();
      }

      final receivedPaise = session.payments.fold<int>(
        0,
        (sum, payment) => sum + payment.amountPaise,
      );
      if (receivedPaise <= 0) {
        _paymentStatus = 'Pending';
        _selectedPayment = null;
        _amountReceivedController.text = '0';
      } else if (receivedPaise < _totalAmountPaise) {
        _paymentStatus = 'Partial';
        _selectedPayment = _paymentToLabel(session.payments.first);
        _amountReceivedController.text =
            (receivedPaise / 100).toStringAsFixed(2);
      } else {
        _paymentStatus = 'Paid';
        _selectedPayment = _paymentToLabel(session.payments.first);
        _amountReceivedController.text =
            (_totalAmountPaise / 100).toStringAsFixed(2);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.delivery),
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
                  _buildDeliveryInfoSection(colorScheme, l10n),
                  const SizedBox(height: 8),
                  _buildSenderSection(colorScheme, l10n),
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
                            if (product.discount != null &&
                                product.discount!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Discount: ${product.discount}',
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, size: 18),
                        onSelected: (value) async {
                          if (value == 'discount') {
                            await _showLineItemDiscountDialog(index);
                          } else if (value == 'remove') {
                            setState(() {
                              final removed = _products.removeAt(index);
                              if (removed.source == _deliveryChargeSource) {
                                _deliveryChargeController.text = '0';
                              }
                            });
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'discount',
                            child: Row(
                              children: [
                                Icon(Icons.discount, size: 18),
                                SizedBox(width: 8),
                                Text('Discount'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'remove',
                            child: Row(
                              children: [
                                Icon(Icons.delete, size: 18, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Remove',
                                    style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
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

  Widget _buildDeliveryInfoSection(
      ColorScheme colorScheme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.deliveryInfo,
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
                controller: _recipientNameController,
                decoration: InputDecoration(
                  labelText: l10n.recipientName,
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
                controller: _recipientPhoneController,
                decoration: InputDecoration(
                  labelText: l10n.recipientPhone,
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: l10n.address,
                  prefixIcon: const Icon(Icons.location_on),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _pinCodeController,
                decoration: InputDecoration(
                  labelText: l10n.pinCode,
                  prefixIcon: const Icon(Icons.pin_drop),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _landmarkController,
                decoration: InputDecoration(
                  labelText: '${l10n.landmark} (${l10n.optional})',
                  prefixIcon: const Icon(Icons.near_me),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                leading: Icon(Icons.calendar_today,
                    color: colorScheme.primary, size: 20),
                title: Text(
                  _deliveryDate != null
                      ? '${_deliveryDate!.day}/${_deliveryDate!.month}/${_deliveryDate!.year}'
                      : l10n.deliveryDate,
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => _selectDeliveryDate(context),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                leading: Icon(Icons.access_time,
                    color: colorScheme.primary, size: 20),
                title: Text(
                  _selectedDeliverySlot == null
                      ? l10n.deliveryTime
                      : _deliverySlotDisplay(_selectedDeliverySlot!),
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => _selectDeliverySlot(context),
              ),
              if (_selectedDeliverySlot == 'custom')
                Column(
                  children: [
                    const Divider(height: 1),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      leading: Icon(Icons.schedule,
                          color: colorScheme.primary, size: 20),
                      title: Text(
                        _customDeliveryTime == null
                            ? 'Select Custom Time'
                            : '${_customDeliveryTime!.hour}:${_customDeliveryTime!.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      trailing: const Icon(Icons.chevron_right, size: 20),
                      onTap: () => _selectCustomDeliveryTime(context),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              TextField(
                controller: _deliveryChargeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Delivery Charge',
                  prefixIcon: const Icon(Icons.local_shipping),
                  prefixText: '₹',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                onChanged: (_) {
                  setState(_upsertDeliveryChargeLine);
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _cardMessageController,
                decoration: InputDecoration(
                  labelText: l10n.cardMessage,
                  prefixIcon: const Icon(Icons.card_giftcard),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _specialInstructionsController,
                decoration: InputDecoration(
                  labelText: '${l10n.specialInstructions} (${l10n.optional})',
                  prefixIcon: const Icon(Icons.note),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSenderSection(ColorScheme colorScheme, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.senderInfo,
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
                controller: _senderNameController,
                decoration: InputDecoration(
                  labelText: l10n.senderName,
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
                controller: _senderPhoneController,
                decoration: InputDecoration(
                  labelText: '${l10n.senderPhone} (${l10n.billingCustomer})',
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
    final receivedPaise = _paymentStatus == 'Paid'
        ? _totalAmountPaise
        : _paymentStatus == 'Pending'
            ? 0
            : _parseCurrencyToPaise(_amountReceivedController.text);
    final balancePaise = (_totalAmountPaise - receivedPaise).clamp(
      0,
      _totalAmountPaise,
    );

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
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _paymentStatus,
                decoration: const InputDecoration(labelText: 'Payment Status'),
                items: const [
                  DropdownMenuItem(value: 'Paid', child: Text('Paid')),
                  DropdownMenuItem(value: 'Partial', child: Text('Partial')),
                  DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _paymentStatus = value;
                    if (value == 'Paid') {
                      _amountReceivedController.text =
                          (_totalAmountPaise / 100).toStringAsFixed(2);
                    } else if (value == 'Pending') {
                      _amountReceivedController.text = '0';
                    }
                  });
                },
              ),
              if (_paymentStatus != 'Pending') ...[
                const SizedBox(height: 12),
                const Text(
                  'Payment Mode',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildPaymentChip('Cash', Icons.payments, colorScheme),
                    _buildPaymentChip(
                        'UPI', Icons.qr_code_scanner, colorScheme),
                    _buildPaymentChip('Card', Icons.credit_card, colorScheme),
                    _buildPaymentChip(
                        'Bank', Icons.account_balance, colorScheme),
                    _buildPaymentChip('Other', Icons.more_horiz, colorScheme),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _amountReceivedController,
                readOnly: _paymentStatus != 'Partial',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount Received',
                  prefixText: '₹ ',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Balance'),
                  Text(
                    _formatPaise(context, balancePaise),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: balancePaise > 0
                          ? colorScheme.error
                          : colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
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
              const SizedBox(height: 4),
              InkWell(
                onTap: _showBillDiscountDialog,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Bill Discount',
                      style: TextStyle(
                        fontSize: 14,
                        color: _billDiscountType != null
                            ? Colors.green
                            : Colors.grey,
                        fontWeight:
                            _billDiscountType != null ? FontWeight.w600 : null,
                      ),
                    ),
                    Text(
                      _billDiscountType != null && _billDiscountValue != null
                          ? DiscountService.getDiscountDisplayText(
                              discountType: _billDiscountType!,
                              discountValue: _billDiscountValue!,
                            )
                          : 'Add',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: _billDiscountType != null
                            ? Colors.green
                            : Colors.grey,
                      ),
                    ),
                  ],
                ),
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

  Future<void> _showBarcodeScanner(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final input = await showCameraBarcodeScanner(
      context,
      title: l10n.scanBarcode,
    );

    if (input == null || input.trim().isEmpty) {
      return;
    }

    await _lookupByBarcodeAndAdd(input.trim());
  }

  Future<void> _pickFromProducts(BuildContext context) async {
    final selected = await showProductPickerSheet(context);
    if (selected == null || !mounted) return;

    setState(() {
      _addOrIncrementCatalogProduct(
        productId: selected.id,
        trackInventory: selected.trackInventory,
        name: selected.name,
        pricePaise: selected.sellingPricePaise,
        unit: selected.defaultUnit,
        gstPercent: _gstRegistered ? selected.gstPercent : 0,
      );
    });
  }

  Future<void> _lookupByBarcodeAndAdd(String query) async {
    try {
      final matched =
          await _productRepository.lookupProductBySearchPriority(query);
      if (!mounted) return;

      if (matched == null) {
        _showProductNotFoundDialog();
        return;
      }

      setState(() {
        _addOrIncrementCatalogProduct(
          productId: matched.id,
          trackInventory: matched.trackInventory,
          name: matched.name,
          pricePaise: matched.sellingPricePaise,
          unit: matched.defaultUnit,
          gstPercent: _gstRegistered ? matched.gstPercent : 0,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to cart.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please try again.')),
      );
    }
  }

  void _addOrIncrementCatalogProduct({
    required int productId,
    required bool trackInventory,
    required String name,
    required int pricePaise,
    required String unit,
    required int gstPercent,
  }) {
    final existingIndex = _products.indexWhere(
      (item) => item.productId == productId && item.source == 'product',
    );

    if (existingIndex >= 0) {
      final existing = _products[existingIndex];
      _products[existingIndex] =
          existing.copyWith(quantity: existing.quantity + 1);
      return;
    }

    _products.add(
      _ProductItem(
        productId: productId,
        trackInventory: trackInventory,
        designId: name,
        quantity: 1,
        price: _formatPaise(context, pricePaise),
        unit: unit,
        gstPercent: gstPercent,
        source: 'product',
      ),
    );
  }

  void _showProductNotFoundDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No product found.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/products');
            },
            child: const Text('Create Product'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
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

  void _selectDeliveryDate(BuildContext context) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null) {
      setState(() => _deliveryDate = selected);
    }
  }

  void _selectDeliverySlot(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        final slots = [
          'morning',
          'late_morning',
          'afternoon',
          'evening',
          'night',
          'midnight',
          'custom',
        ];

        return ListView(
          shrinkWrap: true,
          children: slots
              .map(
                (slot) => ListTile(
                  title: Text(_deliverySlotDisplay(slot)),
                  onTap: () => Navigator.pop(context, slot),
                ),
              )
              .toList(),
        );
      },
    );

    if (selected == null) return;
    setState(() {
      _selectedDeliverySlot = selected;
      if (selected != 'custom') {
        _customDeliveryTime = null;
      }
    });
  }

  void _selectCustomDeliveryTime(BuildContext context) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (selected != null) {
      setState(() => _customDeliveryTime = selected);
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
      _senderNameController.text = customerName;
    });
  }

  Future<void> _showLineItemDiscountDialog(int index) async {
    final product = _products[index];
    final lineSubtotal =
        _parseCurrencyToPaise(product.price) * product.quantity;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => LineItemDiscountDialog(
        item: WalkInLineItem(
          description: product.designId,
          quantity: product.quantity,
          unitPricePaise: _parseCurrencyToPaise(product.price),
          gstPercent: product.gstPercent,
          discountPaise: product.discountValue ?? 0,
          discountType: product.discountType,
          discountValue: product.discountValue,
          source: product.source,
        ),
        lineSubtotalPaise: lineSubtotal,
      ),
    );

    if (result != null && mounted) {
      final discountType = result['discountType'] as String?;
      final discountValue = result['discountValue'] as int?;

      setState(() {
        _products[index] = product.copyWith(
          discountType: discountType,
          discountValue: discountValue,
          discount: discountType != null && discountValue != null
              ? DiscountService.getDiscountDisplayText(
                  discountType: discountType,
                  discountValue: discountValue,
                )
              : null,
        );
      });
    }
  }

  Future<void> _showBillDiscountDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => BillDiscountDialog(
        subtotalPaise: _subtotalPaise,
        currentDiscountType: _billDiscountType,
        currentDiscountValue: _billDiscountValue,
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _billDiscountType = result['discountType'] as String?;
        _billDiscountValue = result['discountValue'] as int?;
      });
    }
  }

  Future<void> _saveOrder() async {
    final l10n = AppLocalizations.of(context)!;
    final billProducts = _products
        .where((item) => item.source != _deliveryChargeSource)
        .toList();
    if (billProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one product.')),
      );
      return;
    }

    if (_paymentStatus != 'Pending' && _selectedPayment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseSelectPaymentMethod)),
      );
      return;
    }

    final amountReceivedPaise =
        _parseCurrencyToPaise(_amountReceivedController.text);
    if (_paymentStatus == 'Partial' &&
        (amountReceivedPaise <= 0 ||
            amountReceivedPaise >= _totalAmountPaise)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Partial amount must be greater than zero and less than the total.'),
        ),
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

    if (_deliveryDate == null || _selectedDeliverySlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseSelectDeliveryDateAndTime)),
      );
      return;
    }

    if (_selectedDeliverySlot == 'custom' && _customDeliveryTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select custom delivery time.')),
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
    final scheduledAt = _resolveScheduledAt();

    _upsertDeliveryChargeLine();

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
                discountPaise: product.discountValue ?? 0,
                discountType: product.discountType,
                discountValue: product.discountValue,
                gstPercent: _gstRegistered ? product.gstPercent : 0,
                source: product.source,
              ),
            )
            .toList(),
        customerPhone: _senderPhoneController.text.trim(),
        customerName: _senderNameController.text.trim(),
        recipientName: _recipientNameController.text.trim(),
        recipientPhone: _recipientPhoneController.text.trim(),
        deliveryAddress: _addressController.text.trim(),
        deliveryPincode: _pinCodeController.text.trim(),
        deliveryLandmark: _landmarkController.text.trim(),
        cardMessage: _cardMessageController.text.trim(),
        specialInstructions: _specialInstructionsController.text.trim(),
        scheduledAt: scheduledAt,
        deliverySlot: _deliverySlotValueForPersistence(),
        payments: _buildPayments(_totalAmountPaise),
        billDiscountType: _billDiscountType,
        billDiscountValue: _billDiscountValue,
      ),
    );
  }

  List<PaymentSplit> _buildPayments(int grandTotalPaise) {
    if (_paymentStatus == 'Pending' || _selectedPayment == null) {
      return const [];
    }

    final amountPaise = _paymentStatus == 'Paid'
        ? grandTotalPaise
        : _parseCurrencyToPaise(_amountReceivedController.text)
            .clamp(0, grandTotalPaise);
    final methodCode = _selectedPayment!.toLowerCase();
    final method = switch (methodCode) {
      'upi' => PaymentMethod.upi,
      'card' => PaymentMethod.card,
      _ => PaymentMethod.cash,
    };

    return [
      PaymentSplit(
        method: method,
        methodCode: methodCode,
        amountPaise: amountPaise,
      ),
    ];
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

  String _paymentToLabel(PaymentSplit payment) {
    return switch (payment.persistenceMethod) {
      'upi' => 'UPI',
      'card' => 'Card',
      'bank' => 'Bank',
      'other' => 'Other',
      _ => 'Cash',
    };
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
        (item) {
          final itemLine =
              '- ${item.designId} x${item.quantity} (${item.price})';
          if (item.discount != null && item.discount!.isNotEmpty) {
            return '$itemLine (Discount: ${item.discount})';
          }
          return itemLine;
        },
      ),
      '',
      'Subtotal: ${_formatPaise(context, _subtotalPaise)}',
      if (_billDiscountType != null && _billDiscountValue != null)
        'Bill Discount: ${DiscountService.getDiscountDisplayText(discountType: _billDiscountType!, discountValue: _billDiscountValue!)}',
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

  void _upsertDeliveryChargeLine() {
    final amountRupees =
        int.tryParse(_deliveryChargeController.text.trim()) ?? 0;
    _products.removeWhere((item) => item.source == _deliveryChargeSource);
    if (amountRupees <= 0) {
      return;
    }

    _products.add(
      _ProductItem(
        designId: 'Delivery Charge',
        quantity: 1,
        price: '₹$amountRupees',
        gstPercent: _gstRegistered ? 12 : 0,
        source: _deliveryChargeSource,
      ),
    );
  }

  DateTime? _resolveScheduledAt() {
    if (_deliveryDate == null || _selectedDeliverySlot == null) {
      return null;
    }

    final time = _selectedDeliverySlot == 'custom'
        ? _customDeliveryTime
        : _defaultTimeForSlot(_selectedDeliverySlot!);
    if (time == null) {
      return null;
    }

    return DateTime(
      _deliveryDate!.year,
      _deliveryDate!.month,
      _deliveryDate!.day,
      time.hour,
      time.minute,
    );
  }

  TimeOfDay? _defaultTimeForSlot(String slot) {
    switch (slot) {
      case 'morning':
        return const TimeOfDay(hour: 9, minute: 0);
      case 'late_morning':
        return const TimeOfDay(hour: 11, minute: 30);
      case 'afternoon':
        return const TimeOfDay(hour: 14, minute: 30);
      case 'evening':
        return const TimeOfDay(hour: 17, minute: 30);
      case 'night':
        return const TimeOfDay(hour: 20, minute: 30);
      case 'midnight':
        return const TimeOfDay(hour: 23, minute: 45);
      default:
        return null;
    }
  }

  String _inferSlotFromDateTime(DateTime? value) {
    if (value == null) return '';
    final minutes = value.hour * 60 + value.minute;
    if (minutes >= 8 * 60 && minutes < 10 * 60) return 'morning';
    if (minutes >= 10 * 60 && minutes < 13 * 60) return 'late_morning';
    if (minutes >= 13 * 60 && minutes < 16 * 60) return 'afternoon';
    if (minutes >= 16 * 60 && minutes < 19 * 60) return 'evening';
    if (minutes >= 19 * 60 && minutes < 22 * 60) return 'night';
    if (minutes >= 23 * 60 || minutes <= 30) return 'midnight';
    return 'custom';
  }

  String _deliverySlotDisplay(String slot) {
    switch (slot) {
      case 'morning':
        return 'Morning (8-10)';
      case 'late_morning':
        return 'Late Morning (10-1)';
      case 'afternoon':
        return 'Afternoon (1-4)';
      case 'evening':
        return 'Evening (4-7)';
      case 'night':
        return 'Night (7-10)';
      case 'midnight':
        return 'Midnight (11-12:30)';
      case 'custom':
        return 'Custom Time';
      default:
        return 'Custom Time';
    }
  }

  String _deliverySlotValueForPersistence() {
    if (_selectedDeliverySlot == null) {
      return '';
    }
    if (_selectedDeliverySlot != 'custom') {
      return _selectedDeliverySlot!;
    }
    if (_customDeliveryTime == null) {
      return 'custom';
    }
    final minute = _customDeliveryTime!.minute.toString().padLeft(2, '0');
    return 'custom_${_customDeliveryTime!.hour}:$minute';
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
  final String? discountType;
  final int? discountValue;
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
    this.unit = 'Piece',
    this.discount,
    this.discountType,
    this.discountValue,
    this.gstPercent = 12,
    this.source = 'manual',
    this.attachmentPath,
    this.note,
  });

  _ProductItem copyWith({
    int? quantity,
    String? discount,
    String? discountType,
    int? discountValue,
  }) {
    return _ProductItem(
      productId: productId,
      trackInventory: trackInventory,
      designId: designId,
      quantity: quantity ?? this.quantity,
      price: price,
      unit: unit,
      discount: discount ?? this.discount,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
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
