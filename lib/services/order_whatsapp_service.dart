import 'package:url_launcher/url_launcher.dart';

import '../data/repositories/job_repository.dart';
import '../managers/order_manager.dart';
import '../models/order_status.dart';

/// WhatsApp service for the Order Workflow module.
///
/// Supports two modes:
/// 1. Immediate share via `url_launcher` when the phone number is available.
/// 2. Background job enqueue when the share should be handled later.
class OrderWhatsappService {
  OrderWhatsappService({
    required OrderManager orderManager,
    JobRepository? jobRepository,
  })  : _orderManager = orderManager,
        _jobRepository = jobRepository;

  final OrderManager _orderManager;
  final JobRepository? _jobRepository;

  static const String orderStatusTemplate =
      'Hi {{name}},\n\nYour order #{{orderId}} is currently *{{status}}*.\n\nItems:\n{{items}}\n\nTotal: ₹{{total}}\n\nThank you,\nFloraprise';

  static const String deliveryTemplate =
      'Hi {{name}},\n\nYour order #{{orderId}} is *out for delivery*.\n\nAddress: {{address}}\n\nTotal: ₹{{total}}\n\nThank you,\nFloraprise';

  static const String readyTemplate =
      'Hi {{name}},\n\nYour order #{{orderId}} is *ready* for pickup/delivery.\n\nTotal: ₹{{total}}\n\nThank you,\nFloraprise';

  static const String deliveredTemplate =
      'Hi {{name}},\n\nYour order #{{orderId}} has been *delivered*.\n\nTotal: ₹{{total}}\n\nThank you for choosing Floraprise';

  /// Builds the message from a template and order data.
  static String buildMessage(
    String template,
    int orderId,
    String customerName,
    String status,
    double total,
    String itemsText,
    String address,
  ) {
    return template
        .replaceAll('{{name}}', customerName.isEmpty ? 'Customer' : customerName)
        .replaceAll('{{orderId}}', orderId.toString())
        .replaceAll('{{status}}', status)
        .replaceAll('{{total}}', total.toStringAsFixed(2))
        .replaceAll('{{items}}', itemsText)
        .replaceAll('{{address}}', address.isEmpty ? 'Not provided' : address);
  }

  /// Opens WhatsApp with the given message if a phone number is available.
  Future<void> shareByPhone({
    required int orderId,
    required String phone,
    required String message,
  }) async {
    if (phone.isEmpty) {
      throw ArgumentError('Phone number is required to share via WhatsApp');
    }

    final cleaned = phone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse('https://wa.me/$cleaned?text=${Uri.encodeComponent(message)}');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw StateError('Could not open WhatsApp');
    }
  }

  /// Enqueues a WhatsApp share job for the background queue.
  Future<void> enqueueShare({
    required int orderId,
    required String phone,
    required String message,
  }) async {
    final repo = _jobRepository;
    if (repo == null) {
      throw StateError('JobRepository not provided for WhatsApp enqueue');
    }

    await repo.enqueueWhatsappJob(orderId, {
      'phone': phone,
      'message': message,
      'shared_at': DateTime.now().toIso8601String(),
    });
  }

  /// Convenience method that loads the order, builds the message from a
  /// template and attempts to share.
  Future<void> sendOrderUpdate({
    required int orderId,
    required String template,
    required String phone,
    String? fallbackMessage,
  }) async {
    final header = await _orderManager.getOrderDetailHeader(orderId);
    final bundle = await _orderManager.getOrderDetailBundle(orderId);

    if (header == null) {
      throw StateError('Order $orderId not found');
    }

    final name = bundle?.header.customerName ?? 'Customer';
    final status = OrderStatus.label(header.status);
    final total = header.grandTotalPaise / 100.0;
    final itemsText = bundle?.lines
            .map((l) => '- ${l['product_name'] ?? 'Item'} x${l['quantity'] ?? 1}')
            .join('\n') ??
        '';
    final address = header.address;

    final message = fallbackMessage ??
        buildMessage(
          template,
          orderId,
          name,
          status,
          total,
          itemsText,
          address,
        );

    await shareByPhone(orderId: orderId, phone: phone, message: message);
  }
}
