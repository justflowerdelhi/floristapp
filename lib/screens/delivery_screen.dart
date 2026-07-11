import 'package:flutter/material.dart';
import '../widgets/common_widgets.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  final List<_ProductItem> _products = [];
  final TextEditingController _recipientPhoneController = TextEditingController();
  final TextEditingController _recipientNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();
  final TextEditingController _cardMessageController = TextEditingController();
  final TextEditingController _specialInstructionsController = TextEditingController();
  final TextEditingController _senderPhoneController = TextEditingController();
  final TextEditingController _senderNameController = TextEditingController();
  String? _selectedPayment;
  DateTime? _deliveryDate;
  TimeOfDay? _deliveryTime;
  _CustomerInfo? _customerInfo;

  @override
  void dispose() {
    _recipientPhoneController.dispose();
    _recipientNameController.dispose();
    _addressController.dispose();
    _pinCodeController.dispose();
    _landmarkController.dispose();
    _cardMessageController.dispose();
    _specialInstructionsController.dispose();
    _senderPhoneController.dispose();
    _senderNameController.dispose();
    super.dispose();
  }

  double get _subtotal {
    return _products.fold(0.0, (sum, product) {
      final price = double.parse(product.price.replaceAll('₹', '').replaceAll(',', ''));
      return sum + (price * product.quantity);
    });
  }

  double get _gstAmount {
    return _products.fold(0.0, (sum, product) {
      final price = double.parse(product.price.replaceAll('₹', '').replaceAll(',', ''));
      final gst = (price * product.gstPercent) / 100;
      return sum + (gst * product.quantity);
    });
  }

  double get _totalAmount {
    return _subtotal + _gstAmount;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery'),
        actions: [
          TextButton(
            onPressed: () => _saveDraft(context),
            child: const Text('Save Draft'),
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
                  _buildProductSection(colorScheme),
                  const SizedBox(height: 8),
                  _buildDeliveryInfoSection(colorScheme),
                  const SizedBox(height: 8),
                  _buildSenderSection(colorScheme),
                  const SizedBox(height: 8),
                  _buildPaymentSection(colorScheme),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          _buildBottomSummary(colorScheme),
        ],
      ),
    );
  }

  Widget _buildProductSection(ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Products',
          style: TextStyle(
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
                    children: [
                      Expanded(
                        child: Text(
                          product.designId,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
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
                  if (product.discount != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text(
                          'Discount: ',
                          style: TextStyle(fontSize: 11),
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
          label: const Text('Add Another Product'),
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
                    _products[index] = product.copyWith(quantity: product.quantity - 1);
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
              _products[index] = product.copyWith(quantity: product.quantity + 1);
            });
          },
          style: IconButton.styleFrom(
            minimumSize: const Size(40, 40),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryInfoSection(ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Delivery Information',
          style: TextStyle(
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
                  labelText: 'Recipient Name',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _recipientPhoneController,
                decoration: InputDecoration(
                  labelText: 'Recipient Phone',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Address',
                  prefixIcon: const Icon(Icons.location_on),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _pinCodeController,
                decoration: InputDecoration(
                  labelText: 'PIN Code',
                  prefixIcon: const Icon(Icons.pin_drop),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _landmarkController,
                decoration: InputDecoration(
                  labelText: 'Landmark (Optional)',
                  prefixIcon: const Icon(Icons.near_me),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                leading: Icon(Icons.calendar_today, color: colorScheme.primary, size: 20),
                title: Text(
                  _deliveryDate != null
                      ? '${_deliveryDate!.day}/${_deliveryDate!.month}/${_deliveryDate!.year}'
                      : 'Delivery Date',
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => _selectDeliveryDate(context),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                leading: Icon(Icons.access_time, color: colorScheme.primary, size: 20),
                title: Text(
                  _deliveryTime != null
                      ? '${_deliveryTime!.hour}:${_deliveryTime!.minute.toString().padLeft(2, '0')}'
                      : 'Preferred Time',
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => _selectDeliveryTime(context),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _cardMessageController,
                decoration: InputDecoration(
                  labelText: 'Card Message',
                  prefixIcon: const Icon(Icons.card_giftcard),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _specialInstructionsController,
                decoration: InputDecoration(
                  labelText: 'Special Instructions (Optional)',
                  prefixIcon: const Icon(Icons.note),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSenderSection(ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sender Information',
          style: TextStyle(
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
                  labelText: 'Sender Name',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _senderPhoneController,
                decoration: InputDecoration(
                  labelText: 'Sender Phone (Billing Customer)',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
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
                    color: colorScheme.primaryContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info, color: colorScheme.primary, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Existing Customer',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _buildCustomerInfoRow('Previous Orders', '${_customerInfo!.previousOrders}'),
                      _buildCustomerInfoRow('Lifetime Purchase', _customerInfo!.lifetimePurchase),
                      _buildCustomerInfoRow('Last Order', _customerInfo!.lastOrder),
                      _buildCustomerInfoRow('Favourite Design', _customerInfo!.favouriteDesign),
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

  Widget _buildPaymentSection(ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _buildPaymentChip('Cash', Icons.payments, colorScheme),
            _buildPaymentChip('UPI', Icons.qr_code_scanner, colorScheme),
            _buildPaymentChip('Card', Icons.credit_card, colorScheme),
            _buildPaymentChip('Split', Icons.call_split, colorScheme),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentChip(String label, IconData icon, ColorScheme colorScheme) {
    final isSelected = _selectedPayment == label;
    return InkWell(
      onTap: () => setState(() => _selectedPayment = label),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primaryContainer : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colorScheme.primary : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: isSelected ? colorScheme.primary : Colors.grey.shade700),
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

  Widget _buildBottomSummary(ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
                  const Text(
                    'Subtotal',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    '₹${_subtotal.toInt()}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'GST',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    '₹${_gstAmount.toInt()}',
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
                  const Text(
                    'Grand Total',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '₹${_totalAmount.toInt()}',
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
                  onPressed: _products.isEmpty ? null : () => _saveOrder(context),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Order',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
              'Add Product',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.qr_code_scanner, size: 32),
              title: const Text('Scan Barcode'),
              subtitle: const Text('Scan product barcode'),
              onTap: () {
                Navigator.pop(context);
                _showBarcodeScanner(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, size: 32),
              title: const Text('Take Picture'),
              subtitle: const Text('Capture product photo'),
              onTap: () {
                Navigator.pop(context);
                _showCamera(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, size: 32),
              title: const Text('My Designs'),
              subtitle: const Text('Select from design library'),
              onTap: () {
                Navigator.pop(context);
                _showDesigns(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, size: 32),
              title: const Text('Manual Entry'),
              subtitle: const Text('Type product details'),
              onTap: () {
                Navigator.pop(context);
                _showManualEntry(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showBarcodeScanner(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('QR/Barcode scanning reserved for future implementation')),
    );
  }

  void _showCamera(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Camera UI - placeholder')),
    );
  }

  void _showDesigns(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigate to My Designs - placeholder')),
    );
  }

  void _showManualEntry(BuildContext context) {
    final descriptionController = TextEditingController();
    final priceController = TextEditingController();
    final discountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manual Entry'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Design ID or Description',
                hintText: 'e.g., 20 Red Roses, Custom Arrangement',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(
                labelText: 'Selling Price',
                hintText: 'e.g., ₹850',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: discountController,
              decoration: const InputDecoration(
                labelText: 'Discount (Optional)',
                hintText: 'e.g., ₹50',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (descriptionController.text.isNotEmpty && priceController.text.isNotEmpty) {
                setState(() {
                  _products.add(_ProductItem(
                    designId: descriptionController.text,
                    quantity: 1,
                    price: priceController.text.startsWith('₹') ? priceController.text : '₹${priceController.text}',
                    discount: discountController.text.isNotEmpty ? discountController.text : null,
                  ));
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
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

  void _selectDeliveryTime(BuildContext context) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (selected != null) {
      setState(() => _deliveryTime = selected);
    }
  }

  void _lookupCustomer(String phone) {
    setState(() {
      _customerInfo = _CustomerInfo(
        previousOrders: 12,
        lifetimePurchase: '₹15,450',
        lastOrder: '2 days ago',
        favouriteDesign: 'D-1006 Rose Bouquet',
      );
      _senderNameController.text = 'Rahul Sharma';
    });
  }

  void _saveOrder(BuildContext context) {
    if (_selectedPayment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method')),
      );
      return;
    }

    if (_deliveryDate == null || _deliveryTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select delivery date and time')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Order Saved'),
        content: const Text('Order has been saved and added to Scheduler!'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.done),
            label: const Text('Done'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _printBill(context);
            },
            icon: const Icon(Icons.print),
            label: const Text('Print Bill'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _shareWhatsApp(context);
            },
            icon: const Icon(Icons.share),
            label: const Text('Share WhatsApp'),
          ),
        ],
      ),
    );
  }

  void _saveDraft(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Draft saved successfully')),
    );
  }

  void _printBill(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Printing bill...')),
    );
  }

  void _shareWhatsApp(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sharing on WhatsApp...')),
    );
  }
}

class _ProductItem {
  final String designId;
  final int quantity;
  final String price;
  final String? discount;
  final int gstPercent;

  _ProductItem({
    required this.designId,
    required this.quantity,
    required this.price,
    this.discount,
    this.gstPercent = 12,
  });

  _ProductItem copyWith({int? quantity}) {
    return _ProductItem(
      designId: designId,
      quantity: quantity ?? this.quantity,
      price: price,
      discount: discount,
      gstPercent: gstPercent,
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
