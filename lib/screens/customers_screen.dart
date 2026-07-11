import 'package:flutter/material.dart';
import '../widgets/common_widgets.dart';
import 'customer_profile_screen.dart';

class CustomersScreen extends StatelessWidget {
  const CustomersScreen({super.key});

  static const List<_CustomerItem> _customers = [
    _CustomerItem(
      name: 'Priya Sharma',
      phone: '+91 98765 43210',
      lastOrder: 'Wedding Bouquet - 2 days ago',
      birthday: '15 Aug',
      pendingPayment: '₹0',
      totalOrders: 12,
    ),
    _CustomerItem(
      name: 'Ankit Verma',
      phone: '+91 87654 32109',
      lastOrder: 'Birthday Special - Today',
      birthday: '22 Sep',
      pendingPayment: '₹850',
      totalOrders: 5,
    ),
    _CustomerItem(
      name: 'Sneha Gupta',
      phone: '+91 76543 21098',
      lastOrder: 'Sympathy Wreath - 5 days ago',
      birthday: '03 Mar',
      pendingPayment: '₹0',
      totalOrders: 8,
    ),
    _CustomerItem(
      name: 'Rahul Singh',
      phone: '+91 65432 10987',
      lastOrder: 'Anniversary Roses - 1 week ago',
      birthday: '14 Feb',
      pendingPayment: '₹1,200',
      totalOrders: 15,
    ),
    _CustomerItem(
      name: 'Pooja Mehta',
      phone: '+91 54321 09876',
      lastOrder: 'Bridal Bouquet - 3 days ago',
      birthday: '08 Dec',
      pendingPayment: '₹0',
      totalOrders: 20,
    ),
    _CustomerItem(
      name: 'Amit Kumar',
      phone: '+91 43210 98765',
      lastOrder: 'Get Well Soon - Yesterday',
      birthday: '01 Jan',
      pendingPayment: '₹650',
      totalOrders: 3,
    ),
    _CustomerItem(
      name: 'Neha Sharma',
      phone: '+91 32109 87654',
      lastOrder: 'Valentine Special - 2 weeks ago',
      birthday: '14 Feb',
      pendingPayment: '₹0',
      totalOrders: 7,
    ),
    _CustomerItem(
      name: 'Vikram Patel',
      phone: '+91 21098 76543',
      lastOrder: 'Corporate Event - 1 month ago',
      birthday: '26 Jan',
      pendingPayment: '₹5,800',
      totalOrders: 25,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 64,
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search by customer ID, name, phone...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: const Icon(Icons.mic_none_rounded),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 18),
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
                    height: 64,
                    child: FilledButton.tonalIcon(
                      onPressed: () => _showFilterSheet(context),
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
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 96 + bottomInset),
                itemCount: _customers.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final customer = _customers[index];
                  final hasPendingPayment = customer.pendingPayment != '₹0';

                  return GestureDetector(
                    onLongPress: () => _showCustomerActions(context),
                    child: AppCard(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CustomerProfileScreen(
                              name: customer.name,
                              phone: customer.phone,
                              lastOrder: customer.lastOrder,
                              birthday: customer.birthday,
                              pendingPayment: customer.pendingPayment,
                              totalOrders: customer.totalOrders,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: colorScheme.primaryContainer,
                            child: Text(
                              customer.name[0],
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        customer.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'C-${(index + 1).toString().padLeft(3, '0')}',
                                        style: TextStyle(
                                          color: colorScheme.primary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.phone,
                                      size: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        customer.phone,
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
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.cake,
                                          size: 14,
                                          color: Colors.pink,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          customer.birthday,
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (hasPendingPayment)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade100,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Pending: ${customer.pendingPayment}',
                                          style: TextStyle(
                                            color: Colors.red.shade700,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.chevron_right,
                            color: Colors.grey.shade400,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.person_add),
        label: const Text('Add Customer'),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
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
              'Filter Customers',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildFilterTile('Birthday Month', 'Jan - Dec'),
            _buildFilterTile('Pending Payment', 'Yes / No'),
            _buildFilterTile('Total Orders', '1-5, 5-10, 10+'),
            _buildFilterTile('Recent Activity', 'Today, This Week, This Month'),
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

  void _showCustomerActions(BuildContext context) {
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
              title: const Text('Edit Customer'),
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
}

class _CustomerItem {
  final String name;
  final String phone;
  final String lastOrder;
  final String birthday;
  final String pendingPayment;
  final int totalOrders;

  const _CustomerItem({
    required this.name,
    required this.phone,
    required this.lastOrder,
    required this.birthday,
    required this.pendingPayment,
    required this.totalOrders,
  });
}
