import '../data/repositories/job_repository.dart';
import '../managers/order_manager.dart';
import '../models/order_status.dart';

/// Service for printing order receipts and work sheets from the
/// Order Workflow module.
///
/// It reuses the existing background job queue by enqueueing a
/// `receipt_jobs` row, and also builds a printable plain text summary
/// that can be previewed or shared.
class OrderPrintService {
  OrderPrintService({
    required OrderManager orderManager,
    JobRepository? jobRepository,
  })  : _orderManager = orderManager,
        _jobRepository = jobRepository;

  final OrderManager _orderManager;
  final JobRepository? _jobRepository;

  /// Enqueues a receipt print job for the background queue.
  Future<void> printReceipt(int orderId) async {
    final repo = _jobRepository;
    if (repo == null) {
      throw StateError('JobRepository not provided for print job');
    }

    final header = await _orderManager.getOrderDetailHeader(orderId);
    if (header == null) {
      throw StateError('Order $orderId not found');
    }

    await repo.enqueueReceiptJob(orderId, {
      'order_id': orderId,
      'order_no': header.orderNo,
      'printed_at': DateTime.now().toIso8601String(),
      'type': 'receipt',
    });
  }

  /// Enqueues a kitchen/preparation work sheet print job.
  Future<void> printWorksheet(int orderId) async {
    final repo = _jobRepository;
    if (repo == null) {
      throw StateError('JobRepository not provided for print job');
    }

    final header = await _orderManager.getOrderDetailHeader(orderId);
    final bundle = await _orderManager.getOrderDetailBundle(orderId);
    if (header == null) {
      throw StateError('Order $orderId not found');
    }

    await repo.enqueueReceiptJob(orderId, {
      'order_id': orderId,
      'order_no': header.orderNo,
      'printed_at': DateTime.now().toIso8601String(),
      'type': 'worksheet',
      'items': bundle?.lines ?? [],
    });
  }

  Future<void> printMessageCard(int orderId) async {
    final repo = _jobRepository;
    if (repo == null) {
      throw StateError('JobRepository not provided for print job');
    }

    final header = await _orderManager.getOrderDetailHeader(orderId);
    if (header == null) {
      throw StateError('Order $orderId not found');
    }

    await repo.enqueueReceiptJob(orderId, {
      'order_id': orderId,
      'order_no': header.orderNo,
      'printed_at': DateTime.now().toIso8601String(),
      'type': 'message_card',
      'recipient': header.recipientName,
      'message': header.cardMessage,
    });
  }

  /// Builds a plain text receipt summary for preview or sharing.
  Future<String> buildReceiptText(int orderId) async {
    final header = await _orderManager.getOrderDetailHeader(orderId);
    final bundle = await _orderManager.getOrderDetailBundle(orderId);

    if (header == null) {
      throw StateError('Order $orderId not found');
    }

    final buffer = StringBuffer();
    buffer.writeln('FLORAPRISE');
    buffer.writeln('Order: ${header.orderNo}');
    buffer.writeln('Status: ${OrderStatus.label(header.status)}');
    buffer.writeln('Customer: ${header.customerName}');
    buffer.writeln('Phone: ${header.customerPhone}');
    buffer.writeln('Recipient: ${header.recipientName}');
    buffer.writeln('Address: ${header.address}');
    buffer.writeln('');
    buffer.writeln('--- Items ---');
    for (final line in bundle?.lines ?? []) {
      final name = line['product_name'] ?? 'Item';
      final qty = line['quantity'] ?? 1;
      final price = line['unit_price_paise'] ?? 0;
      final lineTotal = (qty as int) * (price as int) / 100.0;
      buffer.writeln('$name x$qty - ₹${lineTotal.toStringAsFixed(2)}');
    }
    buffer.writeln('');
    buffer.writeln(
        'Total: ₹${(header.grandTotalPaise / 100.0).toStringAsFixed(2)}');
    return buffer.toString();
  }

  /// Builds a printable delivery slip/delivery boy handout.
  Future<String> buildDeliverySlip(int orderId) async {
    final header = await _orderManager.getOrderDetailHeader(orderId);
    final bundle = await _orderManager.getOrderDetailBundle(orderId);

    if (header == null) {
      throw StateError('Order $orderId not found');
    }

    final buffer = StringBuffer();
    buffer.writeln('DELIVERY SLIP');
    buffer.writeln('Order: ${header.orderNo}');
    buffer.writeln('Customer: ${header.customerName}');
    buffer.writeln('Phone: ${header.customerPhone}');
    buffer.writeln('Recipient: ${header.recipientName}');
    buffer.writeln('Address: ${header.address}');
    buffer.writeln('');
    buffer.writeln('--- Items ---');
    for (final line in bundle?.lines ?? []) {
      final name = line['product_name'] ?? 'Item';
      final qty = line['quantity'] ?? 1;
      buffer.writeln('$name x$qty');
    }
    buffer.writeln('');
    buffer.writeln(
        'Total: ₹${(header.grandTotalPaise / 100.0).toStringAsFixed(2)}');
    return buffer.toString();
  }
}
