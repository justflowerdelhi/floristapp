import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repositories/associate_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/order_status.dart';
import '../models/order_workspace_models.dart';
import '../providers/order_provider.dart';
import '../providers/order_workflow_provider.dart';
import '../widgets/common_widgets.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadOrderDetailProgressive(widget.orderId);
      final workflowProvider = context.read<OrderWorkflowProvider>();
      workflowProvider.loadWorkflow(widget.orderId);
      workflowProvider.loadAssignableAssociates();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.orderDetails),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Consumer<OrderProvider>(
          builder: (context, provider, _) {
            final header = provider.detailHeader;
            final detail = provider.detailBundle;

            if (provider.isDetailLoading && header == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (header == null) {
              return Center(child: Text(l10n.orderNotFound));
            }

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrderHeader(header, colorScheme),
                  const SizedBox(height: 12),
                  _buildWorkflowQuickActions(header, detail, textScale),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Timeline',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...(detail?.timeline ?? const <OrderTimelineItem>[])
                            .map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 16,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${_pretty(item.status)} • ${_formatDateTime(item.createdAt)}',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Order Items',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...(detail?.lines ?? const <Map<String, Object?>>[])
                            .map(
                          (line) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildOrderItem(
                              (line['description'] as String?) ?? '-',
                              _formatPaise(
                                  (line['line_total_paise'] as int?) ?? 0),
                              (line['qty'] as int?) ?? 0,
                            ),
                          ),
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _formatPaise(header.grandTotalPaise),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Linkages',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildLinkageRow(
                          'Scheduler Tasks',
                          '${detail?.schedulerTasks.length ?? 0}',
                        ),
                        _buildLinkageRow(
                          'Inventory Impact Rows',
                          '${detail?.inventoryTransactions.length ?? 0}',
                        ),
                        _buildLinkageRow(
                          'Receipt Status',
                          (detail?.receiptStatus ?? 'pending').toString(),
                        ),
                        _buildLinkageRow(
                          'WhatsApp Status',
                          (detail?.whatsappStatus ?? 'pending').toString(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (detail != null) ...[
                    _buildInfoCard('Relay Information', detail.relayInfo),
                    const SizedBox(height: 16),
                    _buildInfoCard(
                        'Corporate Information', detail.corporateInfo),
                    const SizedBox(height: 16),
                    _buildInfoCard(
                        'Marketplace Information', detail.marketplaceInfo),
                    const SizedBox(height: 16),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOrderHeader(
    OrderDetailHeader header,
    ColorScheme colorScheme,
  ) {
    final outstanding = header.outstandingAmountPaise;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  header.orderNo,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              StatusChip(
                label: _pretty(header.status),
                color: _getStatusColor(header.status),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _headerValue('Customer', header.customerName),
              _headerValue('Recipient', header.recipientName),
              _headerValue('Occasion', header.occasion),
              _headerValue('Order Source', _pretty(header.source)),
              _headerValue('Delivery Date', _formatDate(header.scheduledAt)),
              _headerValue('Delivery Slot', _pretty(header.deliverySlot)),
              _headerValue('Payment Status', header.paymentStatus),
              _headerValue('Order Status', _pretty(header.status)),
              _headerValue('Amount', _formatPaise(header.grandTotalPaise)),
              if (outstanding > 0)
                _headerValue('Outstanding', _formatPaise(outstanding),
                    isAlert: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerValue(String label, String value, {bool isAlert = false}) {
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
          ),
          Text(
            value.trim().isEmpty ? '-' : value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isAlert ? Colors.red.shade700 : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkflowQuickActions(
    OrderDetailHeader header,
    OrderDetailBundle? detail,
    double textScale,
  ) {
    final workflowProvider = context.watch<OrderWorkflowProvider>();
    final disabled = workflowProvider.isLoading;
    final actions = [
      _OrderQuickAction(
        'Assign Designer',
        Icons.design_services,
        disabled ? null : () => _assignDesigner(header, detail),
      ),
      _OrderQuickAction(
        'Assign Delivery',
        Icons.delivery_dining,
        disabled ? null : () => _assignDelivery(header, detail),
      ),
      _OrderQuickAction(
        'Forward Associate',
        Icons.forward_to_inbox,
        disabled ? null : () => _forwardAssociate(header, detail),
      ),
      _OrderQuickAction(
        'Print Message Card',
        Icons.card_giftcard,
        disabled ? null : () => workflowProvider.printMessageCard(header.id),
      ),
      _OrderQuickAction(
        'Print Delivery Slip',
        Icons.local_shipping,
        disabled ? null : () => workflowProvider.printDeliverySlip(header.id),
      ),
      _OrderQuickAction(
        'Update Status',
        Icons.sync_alt,
        disabled ? null : () => _showStatusPicker(header),
      ),
      _OrderQuickAction(
        'View Bill',
        Icons.receipt_long,
        () => _showBill(header, detail),
      ),
      _OrderQuickAction(
        'Edit Order',
        Icons.edit,
        () => _showEditOrderMessage(),
      ),
      _OrderQuickAction(
        'Delete Order',
        Icons.delete_outline,
        disabled ? null : () => _confirmDeleteOrder(header),
        destructive: true,
      ),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: actions.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: textScale > 1.15 ? 0.95 : 1.15,
            ),
            itemBuilder: (context, index) {
              final action = actions[index];
              final color = action.destructive
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.primary;
              return InkWell(
                onTap: action.onTap,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: color.withValues(alpha: 0.25)),
                    borderRadius: BorderRadius.circular(12),
                    color: color.withValues(alpha: 0.06),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(action.icon, color: color, size: 22),
                      const SizedBox(height: 5),
                      Text(
                        action.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (workflowProvider.error != null) ...[
            const SizedBox(height: 8),
            Text(
              workflowProvider.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }

  Future<AssociateRecord?> _selectAssociate(String title) async {
    final provider = context.read<OrderWorkflowProvider>();
    return showDialog<AssociateRecord>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: provider.associates.isEmpty
              ? const Text(
                  'No active associates available. Add one in Associates.')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: provider.associates.length,
                  itemBuilder: (context, index) {
                    final associate = provider.associates[index];
                    return ListTile(
                      title: Text(associate.businessName),
                      subtitle: Text(associate.typesDisplay),
                      onTap: () => Navigator.pop(dialogContext, associate),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _assignDesigner(
    OrderDetailHeader header,
    OrderDetailBundle? detail,
  ) async {
    final associate = await _selectAssociate('Select Designer');
    if (associate == null || !mounted) return;
    final provider = context.read<OrderWorkflowProvider>();
    await provider.sendToDesigner(
      orderId: header.id,
      designerId: associate.id,
      notes: 'Assigned to ${associate.businessName}',
    );
    if (!mounted) return;
    await provider.shareWhatsApp(
      orderId: header.id,
      template: '',
      phone: associate.whatsapp?.trim().isNotEmpty == true
          ? associate.whatsapp!
          : associate.phone,
      fallbackMessage: _designerChecklist(header, detail),
    );
  }

  Future<void> _assignDelivery(
    OrderDetailHeader header,
    OrderDetailBundle? detail,
  ) async {
    final associate = await _selectAssociate('Select Delivery Person');
    if (associate == null || !mounted) return;
    final provider = context.read<OrderWorkflowProvider>();
    await provider.assignDeliveryPartner(
      orderId: header.id,
      deliveryPartnerId: associate.id,
      notes: 'Assigned to ${associate.businessName}',
    );
    if (!mounted) return;
    await provider.shareWhatsApp(
      orderId: header.id,
      template: '',
      phone: associate.whatsapp?.trim().isNotEmpty == true
          ? associate.whatsapp!
          : associate.phone,
      fallbackMessage: _deliveryChecklist(header, detail),
    );
  }

  Future<void> _forwardAssociate(
    OrderDetailHeader header,
    OrderDetailBundle? detail,
  ) async {
    final associate = await _selectAssociate('Select Associate');
    if (associate == null || !mounted) return;
    final referenceController = TextEditingController();
    final amountController = TextEditingController();
    final values = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Forward to ${associate.businessName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: referenceController,
              decoration: const InputDecoration(labelText: 'Reference Number'),
            ),
            TextField(
              controller: amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Fulfillment Amount',
                prefixText: '₹ ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, [
              referenceController.text.trim(),
              amountController.text.trim(),
            ]),
            child: const Text('Forward'),
          ),
        ],
      ),
    );
    referenceController.dispose();
    amountController.dispose();
    if (values == null || !mounted) return;
    final provider = context.read<OrderWorkflowProvider>();
    final note = 'Reference: ${values[0]} • Fulfillment: ₹${values[1]}';
    await provider.assignRelayPartner(
      orderId: header.id,
      relayPartnerId: associate.id,
      notes: note,
    );
    if (!mounted) return;
    await provider.shareWhatsApp(
      orderId: header.id,
      template: '',
      phone: associate.whatsapp?.trim().isNotEmpty == true
          ? associate.whatsapp!
          : associate.phone,
      fallbackMessage: '${_designerChecklist(header, detail)}\n\n$note',
    );
  }

  Future<void> _showStatusPicker(OrderDetailHeader header) async {
    const statuses = [
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
      OrderStatus.cancelled,
    ];
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Update Status')),
            ...statuses.map(
              (status) => ListTile(
                leading: Icon(Icons.circle, color: OrderStatus.color(status)),
                title: Text(OrderStatus.label(status)),
                enabled: OrderStatus.canTransition(header.status, status),
                onTap: OrderStatus.canTransition(header.status, status)
                    ? () => Navigator.pop(sheetContext, status)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    await context.read<OrderProvider>().updateOrderStatus(
          orderId: header.id,
          currentStatus: header.status,
          newStatus: selected,
        );
    if (!mounted) return;
    await context.read<OrderWorkflowProvider>().loadWorkflow(header.id);
  }

  Future<void> _showBill(
    OrderDetailHeader header,
    OrderDetailBundle? detail,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Bill ${header.orderNo}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...?detail?.lines.map(
                (line) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text((line['description'] as String?) ?? 'Item'),
                  subtitle: Text('Qty ${(line['qty'] as int?) ?? 1}'),
                  trailing: Text(
                    _formatPaise((line['line_total_paise'] as int?) ?? 0),
                  ),
                ),
              ),
              const Divider(),
              _billRow('Total', _formatPaise(header.grandTotalPaise)),
              _billRow('Received', _formatPaise(header.paidAmountPaise)),
              _billRow('Balance', _formatPaise(header.outstandingAmountPaise)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              context.read<OrderWorkflowProvider>().printReceipt(header.id);
              Navigator.pop(dialogContext);
            },
            icon: const Icon(Icons.print),
            label: const Text('Print Bill'),
          ),
        ],
      ),
    );
  }

  Widget _billRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value)],
      ),
    );
  }

  void _showEditOrderMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Confirmed order fields are read-only.')),
    );
  }

  Future<void> _confirmDeleteOrder(OrderDetailHeader header) async {
    if (!OrderStatus.canCancel(header.status)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Order'),
        content: const Text(
          'The order will be cancelled and retained for audit history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep Order'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await context.read<OrderWorkflowProvider>().cancelOrder(
          orderId: header.id,
          currentStatus: header.status,
          reason: 'Cancelled from Order Details',
        );
    if (!mounted) return;
    await context.read<OrderProvider>().loadOrderDetailProgressive(header.id);
  }

  String _designerChecklist(
    OrderDetailHeader header,
    OrderDetailBundle? detail,
  ) {
    return [
      'DESIGNER CHECKLIST',
      'Order No: ${header.orderNo}',
      'Customer: ${header.customerName}',
      'Recipient: ${header.recipientName}',
      'Products:',
      _productChecklist(detail),
      'Card Message: ${header.cardMessage.isEmpty ? 'None' : header.cardMessage}',
      'Delivery Time: ${_formatDateTime(header.scheduledAt)}',
    ].join('\n');
  }

  String _deliveryChecklist(
    OrderDetailHeader header,
    OrderDetailBundle? detail,
  ) {
    final mapsLink =
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(header.address)}';
    return [
      'DELIVERY CHECKLIST',
      'Order No: ${header.orderNo}',
      'Customer: ${header.customerName}',
      'Recipient: ${header.recipientName}',
      'Phone: ${header.recipientPhone}',
      'Address: ${header.address}',
      'Google Maps: $mapsLink',
      'Delivery Slot: ${header.deliverySlot}',
      'Products:',
      _productChecklist(detail),
      'Message Card Included: ${header.cardMessage.isEmpty ? 'No' : 'Yes'}',
    ].join('\n');
  }

  String _productChecklist(OrderDetailBundle? detail) {
    final lines = detail?.lines ?? const <Map<String, Object?>>[];
    if (lines.isEmpty) return '- No products';
    return lines
        .map(
          (line) =>
              '- ${(line['description'] as String?) ?? 'Item'} x${(line['qty'] as int?) ?? 1}',
        )
        .join('\n');
  }

  String _formatDate(DateTime? value) {
    if (value == null) return '-';
    return '${value.day}/${value.month}/${value.year}';
  }

  Widget _buildInfoCard(String title, Map<String, Object?> data) {
    final l10n = AppLocalizations.of(context)!;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (data.isEmpty)
            Text(l10n.noData)
          else
            ...data.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        _pretty(entry.key),
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: Text((entry.value ?? '-').toString()),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLinkageRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade700),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime? value) {
    if (value == null) {
      return '-';
    }
    final hour =
        value.hour == 0 ? 12 : (value.hour > 12 ? value.hour - 12 : value.hour);
    final minute = value.minute.toString().padLeft(2, '0');
    final meridiem = value.hour >= 12 ? 'PM' : 'AM';
    return '${value.day}/${value.month}/${value.year} $hour:$minute $meridiem';
  }

  String _formatPaise(int paise) {
    return '₹${(paise / 100).toStringAsFixed(0)}';
  }

  String _pretty(String value) {
    return value.replaceAll('_', ' ').replaceAllMapped(
          RegExp(r'(^|\s)([a-z])'),
          (m) => '${m.group(1)}${m.group(2)!.toUpperCase()}',
        );
  }

  Widget _buildOrderItem(String name, String price, int quantity) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            name,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        Text(
          'x$quantity',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(width: 16),
        Text(
          price,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'draft':
      case 'confirmed':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'ready':
        return Colors.green;
      case 'out_for_delivery':
        return Colors.purple;
      case 'delivered':
        return Colors.teal;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}

class _OrderQuickAction {
  const _OrderQuickAction(
    this.label,
    this.icon,
    this.onTap, {
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool destructive;
}
