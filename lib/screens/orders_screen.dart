import 'package:flutter/material.dart';
import '../widgets/common_widgets.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Orders'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'In Progress'),
              Tab(text: 'Ready'),
              Tab(text: 'Completed'),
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
                          decoration: InputDecoration(
                            hintText: 'Search by order ID, customer...',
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
                        label: const Text('Filter'),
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
                child: TabBarView(
                  children: [
                    _buildOrdersList(
                        context, colorScheme, 'pending', bottomInset),
                    _buildOrdersList(
                        context, colorScheme, 'in_progress', bottomInset),
                    _buildOrdersList(
                        context, colorScheme, 'ready', bottomInset),
                    _buildOrdersList(
                        context, colorScheme, 'completed', bottomInset),
                  ],
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(context, '/walkin-sales'),
          icon: const Icon(Icons.add),
          label: const Text('New Order'),
        ),
      ),
    );
  }

  Widget _buildOrdersList(
    BuildContext context,
    ColorScheme colorScheme,
    String status,
    double bottomInset,
  ) {
    final orders = {
      'pending': [
        {
          'id': '#ORD-001',
          'recipient': 'Priya Sharma',
          'occasion': 'Wedding',
          'delivery': 'Today, 3:00 PM',
          'amount': '₹2,500',
          'address': 'Sector 15, Noida',
          'phone': '+91 98765 43210',
        },
        {
          'id': '#ORD-002',
          'recipient': 'Ankit Verma',
          'occasion': 'Birthday',
          'delivery': 'Today, 5:00 PM',
          'amount': '₹850',
          'address': 'Indirapuram, Ghaziabad',
          'phone': '+91 87654 32109',
        },
        {
          'id': '#ORD-003',
          'recipient': 'Sneha Gupta',
          'occasion': 'Sympathy',
          'delivery': 'Tomorrow, 10:00 AM',
          'amount': '₹1,200',
          'address': 'Vaishali, Delhi',
          'phone': '+91 76543 21098',
        },
      ],
      'in_progress': [
        {
          'id': '#ORD-004',
          'recipient': 'Rahul Singh',
          'occasion': 'Anniversary',
          'delivery': 'Today, 2:00 PM',
          'amount': '₹1,800',
          'address': 'Sector 62, Noida',
          'phone': '+91 65432 10987',
        },
        {
          'id': '#ORD-005',
          'recipient': 'Pooja Mehta',
          'occasion': 'Wedding',
          'delivery': 'Tomorrow, 9:00 AM',
          'amount': '₹3,500',
          'address': 'Greater Noida',
          'phone': '+91 54321 09876',
        },
      ],
      'ready': [
        {
          'id': '#ORD-006',
          'recipient': 'Amit Kumar',
          'occasion': 'Get Well',
          'delivery': 'Today, 1:00 PM',
          'amount': '₹650',
          'address': 'Sector 18, Noida',
          'phone': '+91 43210 98765',
        },
        {
          'id': '#ORD-007',
          'recipient': 'Neha Sharma',
          'occasion': 'Valentine',
          'delivery': 'Today, 4:00 PM',
          'amount': '₹2,000',
          'address': 'Sector 37, Noida',
          'phone': '+91 32109 87654',
        },
      ],
      'completed': [
        {
          'id': '#ORD-008',
          'recipient': 'Vikram Patel',
          'occasion': 'Corporate',
          'delivery': 'Yesterday',
          'amount': '₹5,800',
          'address': 'Connaught Place, Delhi',
          'phone': '+91 21098 76543',
        },
        {
          'id': '#ORD-009',
          'recipient': 'Kavita Roy',
          'occasion': 'Mother\'s Day',
          'delivery': 'Yesterday',
          'amount': '₹950',
          'address': 'Dwarka, Delhi',
          'phone': '+91 10987 65432',
        },
        {
          'id': '#ORD-010',
          'recipient': 'Deepak Joshi',
          'occasion': 'Graduation',
          'delivery': '2 days ago',
          'amount': '₹1,100',
          'address': 'Rohini, Delhi',
          'phone': '+91 09876 54321',
        },
      ],
    };

    final orderList = orders[status] ?? [];

    if (orderList.isEmpty) {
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
              'No ${status.replaceAll('_', ' ')} orders',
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
      itemCount: orderList.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = orderList[index];

        return GestureDetector(
          onLongPress: () => _showOrderActions(context, order),
          child: AppCard(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderDetailScreen(
                    id: order['id'] as String,
                    recipient: order['recipient'] as String,
                    occasion: order['occasion'] as String,
                    delivery: order['delivery'] as String,
                    amount: order['amount'] as String,
                    address: order['address'] as String,
                    phone: order['phone'] as String,
                    status: status,
                  ),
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
                      order['id'] as String,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                        fontSize: 14,
                      ),
                    ),
                    StatusChip(
                      label: status.replaceAll('_', ' ').toUpperCase(),
                      color: _getStatusColor(status),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.person,
                        color: colorScheme.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order['recipient'] as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order['occasion'] as String,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              order['delivery'] as String,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      order['amount'] as String,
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
          ),
        );
      },
    );
  }

  void _showOrderFilters(BuildContext context) {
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
              'Filter Orders',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildFilterTile(
                'Status', 'Pending, In Progress, Ready, Completed'),
            _buildFilterTile('Occasion', 'Wedding, Birthday, Anniversary'),
            _buildFilterTile('Delivery Date', 'Today, Tomorrow, This Week'),
            _buildFilterTile(
                'Amount Range', 'Under ₹1000, ₹1000-₹3000, ₹3000+'),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTile(String title, String subtitle) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {},
    );
  }

  void _showOrderActions(BuildContext context, Map<String, String> order) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: const Text('Edit Order'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.content_copy_rounded),
              title: const Text('Duplicate'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: const Text('Share'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.delete_rounded),
              title: const Text('Delete'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'ready':
        return Colors.green;
      case 'completed':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}
