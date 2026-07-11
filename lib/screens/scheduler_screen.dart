import 'package:flutter/material.dart';
import '../widgets/common_widgets.dart';

class SchedulerScreen extends StatelessWidget {
  const SchedulerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scheduler'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildDateHeader(context, colorScheme),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 96 + bottomInset),
                children: [
                  TimelineCard(
                    time: '09:00 AM',
                    title: 'Wedding Bouquet Delivery',
                    subtitle: 'Priya Sharma - Sector 15, Noida',
                    icon: Icons.delivery_dining,
                    color: Colors.purple,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  TimelineCard(
                    time: '10:30 AM',
                    title: 'Customer Appointment',
                    subtitle: 'Ankit Verma - Birthday consultation',
                    icon: Icons.person,
                    color: Colors.blue,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  TimelineCard(
                    time: '12:00 PM',
                    title: 'Flower Purchase',
                    subtitle: 'Wholesale Market - 100 Roses, 50 Lilies',
                    icon: Icons.shopping_cart,
                    color: Colors.green,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  TimelineCard(
                    time: '02:30 PM',
                    title: 'Delivery - Anniversary Order',
                    subtitle: 'Rahul Singh - Indirapuram',
                    icon: Icons.delivery_dining,
                    color: Colors.orange,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  TimelineCard(
                    time: '04:00 PM',
                    title: 'Staff Meeting',
                    subtitle: 'Weekly team sync - All staff',
                    icon: Icons.groups,
                    color: Colors.teal,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  TimelineCard(
                    time: '05:30 PM',
                    title: 'Evening Delivery',
                    subtitle: 'Neha Sharma - Sector 37',
                    icon: Icons.delivery_dining,
                    color: Colors.pink,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  TimelineCard(
                    time: '07:00 PM',
                    title: 'Store Closing',
                    subtitle: 'Daily cleanup and cash count',
                    icon: Icons.store,
                    color: Colors.grey,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Add Event'),
      ),
    );
  }

  Widget _buildDateHeader(BuildContext context, ColorScheme colorScheme) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {},
              ),
              Expanded(
                child: Text(
                  'July 10, 2026',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: textScale > 1.1 ? 4 : 8,
            runSpacing: 8,
            children: [
              _buildDayChip('Mon', '8', false),
              _buildDayChip('Tue', '9', false),
              _buildDayChip('Wed', '10', true),
              _buildDayChip('Thu', '11', false),
              _buildDayChip('Fri', '12', false),
              _buildDayChip('Sat', '13', false),
              _buildDayChip('Sun', '14', false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayChip(String day, String date, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            day,
            style: TextStyle(
              fontSize: 11,
              color: isSelected ? Colors.grey.shade700 : Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.black : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
