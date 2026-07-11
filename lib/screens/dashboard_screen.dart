import 'package:flutter/material.dart';
import '../widgets/common_widgets.dart';

const double _kSectionSpacing = 20;
const double _kCardSpacing = 12;
const double _kGridSpacing = 16;

const Color _successColor = Color(0xFF2E7D32);
const Color _infoColor = Color(0xFF1565C0);
const Color _pendingColor = Color(0xFFEF6C00);
const Color _creativeColor = Color(0xFF7B1FA2);
const Color _urgentColor = Color(0xFFC62828);

class DashboardScreen extends StatelessWidget {
  final Function(Locale)? setLocale;
  const DashboardScreen({super.key, this.setLocale});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final hour = DateTime.now().hour;
    String greeting = 'Good Morning';
    if (hour >= 12 && hour < 17) greeting = 'Good Afternoon';
    if (hour >= 17) greeting = 'Good Evening';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DashboardHeader(
                greeting: greeting,
                onProfileSelected: (value) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$value coming soon')),
                  );
                },
              ),
              const SizedBox(height: 10),
              const _FlowerOfTheDayCard(),
              const SizedBox(height: _kSectionSpacing),
              _buildTodaySummary(context),
              const SizedBox(height: _kSectionSpacing),
              _buildWorkspaces(context),
              const SizedBox(height: _kSectionSpacing),
              _buildTodaySchedule(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodaySummary(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final stripHeight = textScale > 1.25 ? 152.0 : 132.0;

    final cards = <_SummaryCardData>[
      _SummaryCardData(
        icon: Icons.payments_rounded,
        value: '₹4,850',
        label: "Today's Sales",
        color: _successColor,
        onTap: () {},
      ),
      _SummaryCardData(
        icon: Icons.inventory_2_rounded,
        value: '8',
        label: "Today's Orders",
        color: _pendingColor,
        onTap: () => Navigator.pushNamed(context, '/orders'),
      ),
      _SummaryCardData(
        icon: Icons.local_shipping_rounded,
        value: '5',
        label: 'Pending Deliveries',
        color: _infoColor,
        onTap: () => Navigator.pushNamed(context, '/orders'),
      ),
      _SummaryCardData(
        icon: Icons.event_note_rounded,
        value: '3',
        label: "Today's Tasks",
        color: _creativeColor,
        onTap: () => Navigator.pushNamed(context, '/scheduler'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today's Summary",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/inventory'),
              child: Row(
                children: [
                  Icon(
                    Icons.inventory_2_rounded,
                    color: _urgentColor,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Low Stock: 8',
                    style: TextStyle(
                      color: _urgentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right,
                    color: _urgentColor,
                    size: 18,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: stripHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cards.length,
            separatorBuilder: (_, __) => const SizedBox(width: _kCardSpacing),
            itemBuilder: (context, index) {
              final card = cards[index];
              return SizedBox(
                width: 132,
                child: _SummaryCard(
                  icon: card.icon,
                  value: card.value,
                  label: card.label,
                  color: card.color,
                  onTap: card.onTap,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWorkspaces(BuildContext context) {
    final items = <_WorkspaceCardData>[
      _WorkspaceCardData(
        icon: Icons.photo_library_rounded,
        title: 'My Designs',
        subtitle: '125 Saved Designs',
        color: _creativeColor,
        onTap: () => Navigator.pushNamed(context, '/my-designs'),
      ),
      _WorkspaceCardData(
        icon: Icons.shopping_bag_rounded,
        title: 'Walk-in Sales',
        subtitle: 'Create New Sale',
        color: _pendingColor,
        onTap: () => Navigator.pushNamed(context, '/walkin-sales'),
      ),
      _WorkspaceCardData(
        icon: Icons.inventory_2_rounded,
        title: 'Orders',
        subtitle: '8 Pending',
        color: _pendingColor,
        onTap: () => Navigator.pushNamed(context, '/orders'),
      ),
      _WorkspaceCardData(
        icon: Icons.groups_rounded,
        title: 'Customers',
        subtitle: '482 Customers',
        color: _infoColor,
        onTap: () => Navigator.pushNamed(context, '/customers'),
      ),
      _WorkspaceCardData(
        icon: Icons.badge_rounded,
        title: 'Staff',
        subtitle: '5 Members',
        color: _infoColor,
        onTap: () => Navigator.pushNamed(context, '/staff'),
      ),
      _WorkspaceCardData(
        icon: Icons.notifications_rounded,
        title: 'Reminders',
        subtitle: '4 Today',
        color: _urgentColor,
        onTap: () => Navigator.pushNamed(context, '/reminders'),
      ),
      _WorkspaceCardData(
        icon: Icons.local_florist_rounded,
        title: 'Products',
        subtitle: '145 Products',
        color: _successColor,
        onTap: () => Navigator.pushNamed(context, '/products'),
      ),
      _WorkspaceCardData(
        icon: Icons.event_rounded,
        title: 'Scheduler',
        subtitle: '3 Events',
        color: _successColor,
        onTap: () => Navigator.pushNamed(context, '/scheduler'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Workspaces',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: _kGridSpacing),
        LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final maxWidth = constraints.maxWidth;

            int columns = 2;
            if (maxWidth >= 720) {
              columns = 4;
            } else if (maxWidth >= 520) {
              columns = 3;
            } else if (maxWidth < 300 || textScale > 1.35) {
              columns = 1;
            }

            final tileWidth =
                (maxWidth - ((columns - 1) * _kGridSpacing)) / columns;

            return Wrap(
              spacing: _kGridSpacing,
              runSpacing: _kGridSpacing,
              children: items
                  .map(
                    (item) => SizedBox(
                      width: tileWidth,
                      child: _WorkspaceCard(
                        icon: item.icon,
                        title: item.title,
                        subtitle: item.subtitle,
                        color: item.color,
                        onTap: item.onTap,
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTodaySchedule(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const items = <_ScheduleData>[
      _ScheduleData(
        icon: Icons.local_shipping_rounded,
        taskType: 'Delivery',
        time: '10:00 AM',
        customer: 'Priya Sharma',
        description: 'Wedding Bouquet',
        priorityColor: _successColor,
      ),
      _ScheduleData(
        icon: Icons.groups_rounded,
        taskType: 'Customer Meeting',
        time: '12:30 PM',
        customer: 'Ankit Verma',
        description: 'Birthday Order Discussion',
        priorityColor: _infoColor,
      ),
      _ScheduleData(
        icon: Icons.local_shipping_rounded,
        taskType: 'Delivery',
        time: '03:00 PM',
        customer: 'Rahul Singh',
        description: 'Anniversary Roses',
        priorityColor: _pendingColor,
      ),
      _ScheduleData(
        icon: Icons.warning_amber_rounded,
        taskType: 'Urgent Follow-up',
        time: '05:30 PM',
        customer: 'Vikram Patel',
        description: 'Confirm Corporate Payment',
        priorityColor: _urgentColor,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today's Schedule",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/scheduler'),
              child: Text(
                'View All →',
                style: TextStyle(color: colorScheme.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: _kGridSpacing),
        ...items.asMap().entries.map(
          (entry) {
            final index = entry.key;
            final item = entry.value;
            return Padding(
              padding: EdgeInsets.only(
                  bottom: index == items.length - 1 ? 0 : _kCardSpacing),
              child: _ScheduleCard(item: item),
            );
          },
        ),
      ],
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final String greeting;
  final ValueChanged<String> onProfileSelected;

  const _DashboardHeader({
    required this.greeting,
    required this.onProfileSelected,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🌸 Floraprise Go',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Everyday App for Florists',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            PopupMenuButton<String>(
              onSelected: onProfileSelected,
              itemBuilder: (context) => const [
                PopupMenuItem(
                    value: 'Shop Details', child: Text('Shop Details')),
                PopupMenuItem(value: 'Backup', child: Text('Backup')),
                PopupMenuItem(value: 'Settings', child: Text('Settings')),
                PopupMenuItem(value: 'About', child: Text('About')),
              ],
              child: CircleAvatar(
                radius: 22,
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(
                  Icons.person_rounded,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '$greeting, Anand!',
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Just Flowers',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'West Patel Nagar',
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Friday, 11 July',
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SummaryCardData {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SummaryCardData({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 92),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkspaceCardData {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _WorkspaceCardData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}

class _WorkspaceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _WorkspaceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 124),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 27),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleData {
  final IconData icon;
  final String taskType;
  final String time;
  final String customer;
  final String description;
  final Color priorityColor;

  const _ScheduleData({
    required this.icon,
    required this.taskType,
    required this.time,
    required this.customer,
    required this.description,
    required this.priorityColor,
  });
}

class _ScheduleCard extends StatelessWidget {
  final _ScheduleData item;

  const _ScheduleCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final compact = textScale > 1.15;

    return AppCard(
      onTap: () {},
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: compact ? 96 : 82,
            decoration: BoxDecoration(
              color: item.priorityColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: item.priorityColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: item.priorityColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.taskType,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.time,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.customer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _successColor,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  maxLines: compact ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowerOfTheDayCard extends StatelessWidget {
  const _FlowerOfTheDayCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _successColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.local_florist_rounded,
              color: _successColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Flower of the Day',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Red Roses',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
