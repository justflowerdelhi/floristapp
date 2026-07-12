import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common_widgets.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reminders),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 96 + bottomInset),
          children: [
            _buildReminderSection(
              context,
              colorScheme,
              l10n.todaysBirthdays,
              [
                {
                  'name': 'Priya Sharma',
                  'phone': '+91 98765 43210',
                  'note': 'Regular customer - send birthday offer',
                },
                {
                  'name': 'Rahul Singh',
                  'phone': '+91 87654 32109',
                  'note': 'VIP customer - call personally',
                },
              ],
              Colors.pink,
            ),
            const SizedBox(height: 24),
            _buildReminderSection(
              context,
              colorScheme,
              l10n.todaysAnniversaries,
              [
                {
                  'name': 'Ankit & Sneha Verma',
                  'phone': '+91 76543 21098',
                  'note': 'Wedding anniversary - suggest bouquet',
                },
              ],
              Colors.red,
            ),
            const SizedBox(height: 24),
            _buildReminderSection(
              context,
              colorScheme,
              l10n.paymentFollowup,
              [
                {
                  'name': 'Vikram Patel',
                  'phone': '+91 65432 10987',
                  'note': 'Pending: ₹5,800 - Corporate event',
                },
                {
                  'name': 'Amit Kumar',
                  'phone': '+91 54321 09876',
                  'note': 'Pending: ₹650 - Get Well order',
                },
              ],
              Colors.orange,
            ),
            const SizedBox(height: 24),
            _buildReminderSection(
              context,
              colorScheme,
              l10n.festivalReminders,
              [
                {
                  'name': 'Diwali',
                  'phone': '',
                  'note': 'Stock up on marigolds and roses - 5 days',
                },
                {
                  'name': 'Valentine\'s Day',
                  'phone': '',
                  'note': 'Prepare rose arrangements - 2 weeks',
                },
              ],
              Colors.purple,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: Text(l10n.addReminder),
      ),
    );
  }

  Widget _buildReminderSection(
    BuildContext context,
    ColorScheme colorScheme,
    String title,
    List<Map<String, String>> items,
    Color sectionColor,
  ) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: sectionColor,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item['name'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if ((item['phone'] as String).isNotEmpty) ...[
                        const SizedBox(width: 8),
                        if (textScale <= 1.15)
                          WhatsAppButton(
                            onTap: () {},
                          ),
                      ],
                    ],
                  ),
                  if ((item['phone'] as String).isNotEmpty &&
                      textScale > 1.15) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: WhatsAppButton(
                        onTap: () {},
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    item['note'] as String,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                  if ((item['phone'] as String).isNotEmpty) ...[
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isCompact =
                            constraints.maxWidth < 340 || textScale > 1.15;

                        if (isCompact) {
                          return Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(Icons.phone, size: 18),
                                  label: Text(l10n.call),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(48),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () {},
                                  icon:
                                      const Icon(Icons.shopping_cart, size: 18),
                                  label: Text(l10n.newOrder),
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(48),
                                    backgroundColor: sectionColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {},
                                icon: const Icon(Icons.phone, size: 18),
                                label: Text(l10n.call),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {},
                                icon: const Icon(Icons.shopping_cart, size: 18),
                                label: Text(l10n.newOrder),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                  backgroundColor: sectionColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}
