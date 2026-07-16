import '../data/repositories/scheduler_repository.dart';
import '../managers/associate_manager.dart';
import '../managers/customer_manager.dart';
import '../managers/inventory_manager.dart';
import '../managers/occasion_manager.dart';
import '../managers/order_manager.dart';
import '../models/dashboard_summary.dart';

class DashboardManager {
  DashboardManager(
    this._orderManager,
    this._inventoryManager,
    this._customerManager,
    this._schedulerRepository,
    this._occasionManager,
    this._associateManager,
  );

  final OrderManager _orderManager;
  final InventoryManager _inventoryManager;
  final CustomerManager _customerManager;
  final SchedulerRepository _schedulerRepository;
  final OccasionManager _occasionManager;
  final AssociateManager _associateManager;

  Future<DashboardSummary> getTodaySummary() async {
    final orderSummary = await _orderManager.getTodaySummary();
    final lowStockCount = await _inventoryManager.getLowStockCount();
    final outOfStockCount = await _inventoryManager.getOutOfStockCount();
    final lowStockItems = await _inventoryManager.getLowStockItems(limit: 5);
    final todayBirthdays = await _customerManager.getTodayBirthdayCount();
    final todayTaskSummary = await _schedulerRepository.getTodaySummary();
    final occasionSummary =
      await _occasionManager.dashboardSummary(DateTime.now());
    final activeAssociates = await _associateManager.getActiveAssociateCount();

    final lowStockList =
        lowStockItems.map((item) => LowStockItem.fromMap(item)).toList();

    return DashboardSummary(
      todaySalesAmount: orderSummary['todaySalesAmount'] ?? 0,
      todayOrderCount: orderSummary['todayOrderCount'] ?? 0,
      pendingOrders: orderSummary['pendingOrders'] ?? 0,
      preparingOrders: orderSummary['preparingOrders'] ?? 0,
      readyOrders: orderSummary['readyOrders'] ?? 0,
      outForDeliveryOrders: orderSummary['outForDeliveryOrders'] ?? 0,
      todayDeliveryCount: orderSummary['todayDeliveryCount'] ?? 0,
      todayPickupCount: orderSummary['todayPickupCount'] ?? 0,
      todayTaskCount: todayTaskSummary.pending,
      lowStockItems: lowStockCount,
      outOfStockItems: outOfStockCount,
      todayBirthdays: occasionSummary.birthdayCount > 0
          ? occasionSummary.birthdayCount
          : todayBirthdays,
      todayFollowUps: occasionSummary.todayFollowUps,
      todayFestivalCount: occasionSummary.festivalCount,
      todayPendingPayments: occasionSummary.pendingPayments,
      todayPurchaseListCount: 0,
      activeAssociates: activeAssociates,
      lowStockList: lowStockList,
    );
  }
}
