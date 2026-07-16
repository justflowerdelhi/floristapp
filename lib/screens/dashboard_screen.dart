import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/common_widgets.dart';

const double _kSectionSpacing = 20;
const double _kCardSpacing = 12;
const double _kGridSpacing = 16;

const Color _successColor = Color(0xFF2E7D32);
const Color _infoColor = Color(0xFF1565C0);
const Color _pendingColor = Color(0xFFEF6C00);
const Color _creativeColor = Color(0xFF7B1FA2);
const Color _urgentColor = Color(0xFFC62828);

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DashboardProvider>().loadSummary();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final hour = DateTime.now().hour;
    final l10n = AppLocalizations.of(context)!;
    String greeting = l10n.goodMorning;
    if (hour >= 12 && hour < 17) greeting = l10n.goodAfternoon;
    if (hour >= 17) greeting = l10n.goodEvening;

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
                  if (value == l10n.settingsTitle) {
                    Navigator.pushNamed(context, '/settings');
                    return;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$value will be available in Version 2'),
                    ),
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
    final l10n = AppLocalizations.of(context)!;

    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        final summary = provider.summary;

        final cards = <_SummaryCardData>[
          _SummaryCardData(
            icon: Icons.payments_rounded,
            value: '₹${summary.todaySalesAmount}',
            label: l10n.todaySales,
            color: _successColor,
            onTap: () {},
          ),
          _SummaryCardData(
            icon: Icons.inventory_2_rounded,
            value: '${summary.todayOrderCount}',
            label: l10n.todayOrders,
            color: _pendingColor,
            onTap: () => Navigator.pushNamed(context, '/orders'),
          ),
          _SummaryCardData(
            icon: Icons.local_shipping_rounded,
            value: '${summary.todayDeliveryCount}',
            label: l10n.todayDeliveries,
            color: _infoColor,
            onTap: () => Navigator.pushNamed(context, '/orders'),
          ),
          _SummaryCardData(
            icon: Icons.event_note_rounded,
            value: '${summary.todayFollowUps}',
            label: l10n.todayReminders,
            color: _creativeColor,
            onTap: () => Navigator.pushNamed(context, '/reminders'),
          ),
          _SummaryCardData(
            icon: Icons.business_rounded,
            value: '${summary.activeAssociates}',
            label: 'Associates',
            color: _infoColor,
            onTap: () => Navigator.pushNamed(context, '/associates'),
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    l10n.todaySales,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/inventory'),
                    child: IconTheme(
                      data: const IconThemeData(color: _urgentColor),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.inventory_2_rounded,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${l10n.lowStockCount}: ${summary.lowStockItems} • ${l10n.outOfStock}: ${summary.outOfStockItems}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: _urgentColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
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
                separatorBuilder: (_, __) =>
                    const SizedBox(width: _kCardSpacing),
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
      },
    );
  }

  Widget _buildWorkspaces(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        final summary = provider.summary;
        final items = <_WorkspaceCardData>[
          _WorkspaceCardData(
            icon: Icons.photo_library_rounded,
            title: l10n.navMyDesigns,
            subtitle: '125 ${l10n.myDesignsTitle}',
            color: _creativeColor,
            onTap: () => Navigator.pushNamed(context, '/my-designs'),
          ),
          _WorkspaceCardData(
            icon: Icons.shopping_bag_rounded,
            title: l10n.navWalkinSales,
            subtitle: l10n.walkinSalesTitle,
            color: _pendingColor,
            onTap: () => Navigator.pushNamed(context, '/walkin-sales'),
          ),
          _WorkspaceCardData(
            icon: Icons.inventory_2_rounded,
            title: l10n.inventoryTitle,
            subtitle:
                '${l10n.lowStockCount}: ${summary.lowStockItems} • ${l10n.outOfStock}: ${summary.outOfStockItems}',
            color: _urgentColor,
            onTap: () => Navigator.pushNamed(context, '/inventory'),
          ),
          _WorkspaceCardData(
            icon: Icons.inventory_2_rounded,
            title: l10n.orders,
            subtitle: '8 ${l10n.pendingOrders}',
            color: _pendingColor,
            onTap: () => Navigator.pushNamed(context, '/orders'),
          ),
          _WorkspaceCardData(
            icon: Icons.groups_rounded,
            title: l10n.customers,
            subtitle: '482 ${l10n.customers}',
            color: _infoColor,
            onTap: () => Navigator.pushNamed(context, '/customers'),
          ),
          _WorkspaceCardData(
            icon: Icons.badge_rounded,
            title: l10n.staff,
            subtitle: '5 ${l10n.staff}',
            color: _infoColor,
            onTap: () => Navigator.pushNamed(context, '/staff'),
          ),
          _WorkspaceCardData(
            icon: Icons.notifications_rounded,
            title: l10n.reminders,
            subtitle:
                '${summary.todayFollowUps} ${l10n.todayReminders} • ${summary.todayBirthdays} Birthday • ${summary.todayFestivalCount} Festival • ${summary.todayPendingPayments} Payment',
            color: _urgentColor,
            onTap: () => Navigator.pushNamed(context, '/reminders'),
          ),
          _WorkspaceCardData(
            icon: Icons.local_florist_rounded,
            title: l10n.products,
            subtitle: '145 ${l10n.products}',
            color: _successColor,
            onTap: () => Navigator.pushNamed(context, '/products'),
          ),
          _WorkspaceCardData(
            icon: Icons.event_rounded,
            title: l10n.scheduler,
            subtitle: '3 ${l10n.scheduler}',
            color: _successColor,
            onTap: () => Navigator.pushNamed(context, '/scheduler'),
          ),
          _WorkspaceCardData(
            icon: Icons.shopping_cart_rounded,
            title: l10n.todayPurchaseList,
            subtitle: '${l10n.pending}: 0',
            color: _creativeColor,
            onTap: () => Navigator.pushNamed(context, '/purchase-list'),
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.workspaces,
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
      },
    );
  }

  Widget _buildTodaySchedule(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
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
              l10n.todaySchedule,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/scheduler'),
              child: Text(
                '${l10n.allDesigns} ->',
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
    final l10n = AppLocalizations.of(context)!;

    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        final summary = provider.summary;
        final now = DateTime.now();
        final weekdays = [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday'
        ];
        final weekday = weekdays[now.weekday - 1];
        final months = [
          'January',
          'February',
          'March',
          'April',
          'May',
          'June',
          'July',
          'August',
          'September',
          'October',
          'November',
          'December'
        ];
        final month = months[now.month - 1];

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
                          '🌸 ${l10n.appTitle}',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.everydayAppForFlorists,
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
                  itemBuilder: (context) => [
                    PopupMenuItem(
                        value: l10n.shopDetails, child: Text(l10n.shopDetails)),
                    PopupMenuItem(value: l10n.backup, child: Text(l10n.backup)),
                    PopupMenuItem(
                        value: l10n.settingsTitle,
                        child: Text(l10n.settingsTitle)),
                    PopupMenuItem(value: l10n.about, child: Text(l10n.about)),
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
              '${l10n.todayIs} $weekday, $month ${now.day}',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.youHave,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGreetingItem(
                      '• ${summary.todayDeliveryCount} ${l10n.deliveries}',
                      colorScheme),
                  _buildGreetingItem(
                      '• ${summary.todayPickupCount} ${l10n.pickups}',
                      colorScheme),
                  _buildGreetingItem(
                      '• ${summary.pendingOrders} ${l10n.ordersToPrepare}',
                      colorScheme),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.haveWonderfulDay,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGreetingItem(String text, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(
        text,
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 14,
        ),
      ),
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
