import '../data/repositories/job_repository.dart';
import '../data/repositories/order_repository.dart';
import '../models/order_workspace_models.dart';
import '../models/walk_in_enums.dart';
import '../models/walk_in_session.dart';

class OrderManager {
  OrderManager(this._orderRepository, this._jobRepository);

  final OrderRepository _orderRepository;
  final JobRepository _jobRepository;

  static const Map<String, List<String>> _allowedTransitions = {
    'draft': ['confirmed', 'cancelled'],
    'confirmed': ['preparing', 'cancelled'],
    'preparing': ['ready', 'cancelled'],
    'ready': ['out_for_delivery', 'cancelled'],
    'out_for_delivery': ['delivered', 'cancelled'],
  };

  Future<WalkInSession?> loadLatestDraftForType(FulfilmentType type) {
    return _orderRepository.getLatestDraft(type);
  }

  Future<int> saveDraft({
    required WalkInSession session,
    required OrderTotals totals,
    required int? customerId,
  }) {
    return _orderRepository.upsertDraft(
      session: session,
      totals: totals,
      customerId: customerId,
    );
  }

  Future<ConfirmedOrder> confirmOrderDraft({required int orderId}) {
    return _orderRepository.confirmDraft(orderId: orderId);
  }

  Future<void> enqueueReceiptAndWhatsappJobs(int orderId) async {
    final summary = await _orderRepository.getOrderSummary(orderId);
    final payload = {
      'orderId': orderId,
      'orderNo': summary['order_no'],
      'grandTotalPaise': summary['grand_total_paise'],
      'customerName': summary['customer_name'],
      'customerPhone': summary['customer_phone'],
      'fulfilmentType': summary['fulfilment_type'],
    };

    await _jobRepository.enqueueReceiptJob(orderId, payload);
    await _jobRepository.enqueueWhatsappJob(orderId, payload);
  }

  Future<List<OrderListItem>> getOrdersForWorkspace({
    required String tab,
    required String searchQuery,
    required OrderWorkspaceFilters filters,
  }) {
    return _orderRepository.getOrdersForWorkspace(
      tab: tab,
      searchQuery: searchQuery,
      filters: filters,
    );
  }

  Future<List<OrderListItem>> getHistory({
    int limit = 100,
    int offset = 0,
  }) {
    return _orderRepository.getOrdersForWorkspace(
      tab: 'all',
      searchQuery: '',
      filters: OrderWorkspaceFilters.empty,
      limit: limit,
      offset: offset,
    );
  }

  Future<OrderDetailHeader?> getOrderDetailHeader(int orderId) {
    return _orderRepository.getOrderDetailHeader(orderId);
  }

  Future<OrderDetailBundle?> getOrderDetailBundle(int orderId) async {
    final header = await _orderRepository.getOrderDetailHeader(orderId);
    if (header == null) {
      return null;
    }

    final lines = await _orderRepository.getOrderLines(orderId);
    final payments = await _orderRepository.getOrderPayments(orderId);
    final timeline = await _orderRepository.getOrderTimeline(orderId);
    final schedulerTasks =
        await _orderRepository.getSchedulerTasksForOrder(orderId);
    final inventoryTransactions =
        await _orderRepository.getInventoryImpactForOrder(orderId);
    final receiptStatus = await _orderRepository.getReceiptStatus(orderId);
    final whatsappStatus = await _orderRepository.getWhatsappStatus(orderId);
    final metadata = await _orderRepository.getSourceMetadata(orderId);

    return OrderDetailBundle(
      header: header,
      lines: lines,
      payments: payments,
      timeline: timeline,
      schedulerTasks: schedulerTasks,
      inventoryTransactions: inventoryTransactions,
      receiptStatus: receiptStatus,
      whatsappStatus: whatsappStatus,
      relayInfo: {
        'relay_partner_name': metadata['relay_partner_name'],
        'relay_partner_phone': metadata['relay_partner_phone'],
        'relay_partner_email': metadata['relay_partner_email'],
        'relay_partner_order_number': metadata['relay_partner_order_number'],
        'relay_token': metadata['relay_token'],
        'relay_status': metadata['relay_status'],
        'settlement_status': metadata['settlement_status'],
      },
      corporateInfo: {
        'corporate_account': metadata['corporate_account'],
        'corporate_department': metadata['corporate_department'],
        'corporate_employee_name': metadata['corporate_employee_name'],
        'corporate_occasion': metadata['corporate_occasion'],
      },
      marketplaceInfo: {
        'marketplace_name': metadata['marketplace_name'],
        'marketplace_order_id': metadata['marketplace_order_id'],
        'marketplace_status': metadata['marketplace_status'],
      },
    );
  }

  Future<void> updateOrderStatus({
    required int orderId,
    required String currentStatus,
    required String newStatus,
    String? notes,
  }) async {
    final allowed = _allowedTransitions[currentStatus] ?? const <String>[];
    if (!allowed.contains(newStatus)) {
      throw StateError(
          'Invalid status transition: $currentStatus -> $newStatus');
    }

    await _orderRepository.updateOrderStatus(
      orderId: orderId,
      newStatus: newStatus,
      notes: notes,
      createdBy: 'orderManager',
    );
  }

  Future<void> prepareRelayActionLinkTemplates({
    required int orderId,
    required String relayToken,
  }) {
    return _orderRepository.prepareRelayActionLinks(
      orderId: orderId,
      relayToken: relayToken,
    );
  }

  Future<Map<String, int>> getTodaySummary() {
    return _orderRepository.getTodaySummary();
  }
}
