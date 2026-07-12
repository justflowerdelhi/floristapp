import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/order_workspace_models.dart';
import '../providers/order_provider.dart';
import '../widgets/common_widgets.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  static const _tabKeys = ['pending', 'in_progress', 'ready', 'completed'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        return;
      }
      context
          .read<OrderProvider>()
          .loadOrdersForTab(_tabKeys[_tabController.index]);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<OrderProvider>();
      provider.loadTodayOrders();
      provider.loadOrdersForTab(_tabKeys[_tabController.index]);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.orders),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.pendingOrders),
            Tab(text: l10n.inProgress),
            Tab(text: l10n.readyOrders),
            Tab(text: l10n.deliveredOrders),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          context.read<OrderProvider>().setSearchQuery(value);
                        },
                        decoration: InputDecoration(
                          hintText: l10n.searchByOrderIdCustomer,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: const Icon(Icons.mic_none_rounded),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 16),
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
                    height: 56,
                    child: FilledButton.tonalIcon(
                      onPressed: () => _showOrderFilters(context),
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
            Expanded(
              child: Consumer<OrderProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading && provider.orders.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.orders.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.noOrdersFound,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 96 + bottomInset),
                    itemCount: provider.orders.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = provider.orders[index];
                      return AppCard(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  OrderDetailScreen(orderId: order.id),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  order.orderNo,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                    fontSize: 14,
                                  ),
                                ),
                                StatusChip(
                                  label: _pretty(order.status),
                                  color: _getStatusColor(order.status),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              order.customerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${l10n.recipient}: ${order.recipientName}',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _metaChip('${l10n.source}: ${_pretty(order.source)}'),
                                _metaChip(
                                    '${l10n.fulfilment}: ${_pretty(order.fulfilmentType)}'),
                                _metaChip(
                                    order.isPaid == 1 ? l10n.paid : l10n.unpaid),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    _formatOrderTime(order),
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Text(
                                  _formatPaise(order.grandTotalPaise),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/walkin-sales'),
        icon: const Icon(Icons.add),
        label: Text(l10n.newOrder),
      ),
    );
  }

  String _formatOrderTime(OrderListItem order) {
    final value = order.scheduledAt ?? order.createdAt;
    final hour =
        value.hour == 0 ? 12 : (value.hour > 12 ? value.hour - 12 : value.hour);
    final minute = value.minute.toString().padLeft(2, '0');
    final meridiem = value.hour >= 12 ? 'PM' : 'AM';
    return '${value.day}/${value.month}/${value.year} $hour:$minute $meridiem';
  }

  String _pretty(String value) {
    return value.replaceAll('_', ' ').replaceAllMapped(
          RegExp(r'(^|\s)([a-z])'),
          (m) => '${m.group(1)}${m.group(2)!.toUpperCase()}',
        );
  }

  String _formatPaise(int paise) {
    return '₹${(paise / 100).toStringAsFixed(0)}';
  }

  Widget _metaChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.grey.shade700,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Future<void> _showOrderFilters(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<OrderProvider>();
    var draft = provider.filters;

    await showModalBottomSheet(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.filterOrders,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _filterSwitch(
                      l10n.today,
                      draft.today,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: v,
                            pending: draft.pending,
                            completed: draft.completed,
                            cancelled: draft.cancelled,
                            delivery: draft.delivery,
                            pickup: draft.pickup,
                            takeAway: draft.takeAway,
                            relay: draft.relay,
                            corporate: draft.corporate,
                            marketplace: draft.marketplace,
                            paid: draft.paid,
                            unpaid: draft.unpaid,
                          ))),
                  _filterSwitch(
                      l10n.pending,
                      draft.pending,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: draft.today,
                            pending: v,
                            completed: draft.completed,
                            cancelled: draft.cancelled,
                            delivery: draft.delivery,
                            pickup: draft.pickup,
                            takeAway: draft.takeAway,
                            relay: draft.relay,
                            corporate: draft.corporate,
                            marketplace: draft.marketplace,
                            paid: draft.paid,
                            unpaid: draft.unpaid,
                          ))),
                  _filterSwitch(
                      l10n.completed,
                      draft.completed,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: draft.today,
                            pending: draft.pending,
                            completed: v,
                            cancelled: draft.cancelled,
                            delivery: draft.delivery,
                            pickup: draft.pickup,
                            takeAway: draft.takeAway,
                            relay: draft.relay,
                            corporate: draft.corporate,
                            marketplace: draft.marketplace,
                            paid: draft.paid,
                            unpaid: draft.unpaid,
                          ))),
                  _filterSwitch(
                      l10n.cancelled,
                      draft.cancelled,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: draft.today,
                            pending: draft.pending,
                            completed: draft.completed,
                            cancelled: v,
                            delivery: draft.delivery,
                            pickup: draft.pickup,
                            takeAway: draft.takeAway,
                            relay: draft.relay,
                            corporate: draft.corporate,
                            marketplace: draft.marketplace,
                            paid: draft.paid,
                            unpaid: draft.unpaid,
                          ))),
                  _filterSwitch(
                      l10n.delivery,
                      draft.delivery,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: draft.today,
                            pending: draft.pending,
                            completed: draft.completed,
                            cancelled: draft.cancelled,
                            delivery: v,
                            pickup: draft.pickup,
                            takeAway: draft.takeAway,
                            relay: draft.relay,
                            corporate: draft.corporate,
                            marketplace: draft.marketplace,
                            paid: draft.paid,
                            unpaid: draft.unpaid,
                          ))),
                  _filterSwitch(
                      l10n.pickup,
                      draft.pickup,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: draft.today,
                            pending: draft.pending,
                            completed: draft.completed,
                            cancelled: draft.cancelled,
                            delivery: draft.delivery,
                            pickup: v,
                            takeAway: draft.takeAway,
                            relay: draft.relay,
                            corporate: draft.corporate,
                            marketplace: draft.marketplace,
                            paid: draft.paid,
                            unpaid: draft.unpaid,
                          ))),
                  _filterSwitch(
                      l10n.takeAway,
                      draft.takeAway,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: draft.today,
                            pending: draft.pending,
                            completed: draft.completed,
                            cancelled: draft.cancelled,
                            delivery: draft.delivery,
                            pickup: draft.pickup,
                            takeAway: v,
                            relay: draft.relay,
                            corporate: draft.corporate,
                            marketplace: draft.marketplace,
                            paid: draft.paid,
                            unpaid: draft.unpaid,
                          ))),
                  _filterSwitch(
                      l10n.relay,
                      draft.relay,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: draft.today,
                            pending: draft.pending,
                            completed: draft.completed,
                            cancelled: draft.cancelled,
                            delivery: draft.delivery,
                            pickup: draft.pickup,
                            takeAway: draft.takeAway,
                            relay: v,
                            corporate: draft.corporate,
                            marketplace: draft.marketplace,
                            paid: draft.paid,
                            unpaid: draft.unpaid,
                          ))),
                  _filterSwitch(
                      l10n.corporate,
                      draft.corporate,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: draft.today,
                            pending: draft.pending,
                            completed: draft.completed,
                            cancelled: draft.cancelled,
                            delivery: draft.delivery,
                            pickup: draft.pickup,
                            takeAway: draft.takeAway,
                            relay: draft.relay,
                            corporate: v,
                            marketplace: draft.marketplace,
                            paid: draft.paid,
                            unpaid: draft.unpaid,
                          ))),
                  _filterSwitch(
                      l10n.marketplace,
                      draft.marketplace,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: draft.today,
                            pending: draft.pending,
                            completed: draft.completed,
                            cancelled: draft.cancelled,
                            delivery: draft.delivery,
                            pickup: draft.pickup,
                            takeAway: draft.takeAway,
                            relay: draft.relay,
                            corporate: draft.corporate,
                            marketplace: v,
                            paid: draft.paid,
                            unpaid: draft.unpaid,
                          ))),
                  _filterSwitch(
                      l10n.paid,
                      draft.paid,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: draft.today,
                            pending: draft.pending,
                            completed: draft.completed,
                            cancelled: draft.cancelled,
                            delivery: draft.delivery,
                            pickup: draft.pickup,
                            takeAway: draft.takeAway,
                            relay: draft.relay,
                            corporate: draft.corporate,
                            marketplace: draft.marketplace,
                            paid: v,
                            unpaid: draft.unpaid,
                          ))),
                  _filterSwitch(
                      l10n.unpaid,
                      draft.unpaid,
                      (v) => setState(() => draft = OrderWorkspaceFilters(
                            today: draft.today,
                            pending: draft.pending,
                            completed: draft.completed,
                            cancelled: draft.cancelled,
                            delivery: draft.delivery,
                            pickup: draft.pickup,
                            takeAway: draft.takeAway,
                            relay: draft.relay,
                            corporate: draft.corporate,
                            marketplace: draft.marketplace,
                            paid: draft.paid,
                            unpaid: v,
                          ))),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await provider.applyFilters(draft);
                      },
                      child: Text(l10n.applyFilters),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _filterSwitch(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile.adaptive(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: value,
      onChanged: onChanged,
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
