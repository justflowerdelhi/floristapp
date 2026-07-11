import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  final Function(Locale)? setLocale;
  const SettingsScreen({super.key, this.setLocale});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Locale? _selectedLocale;

  @override
  void initState() {
    super.initState();
    _selectedLocale = Localizations.localeOf(context);
  }

  void _showLanguageSelector() {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.selectLanguage,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildLanguageOption('en', '🇬🇧 English'),
            _buildLanguageOption('hi', '🇮🇳 हिन्दी'),
            _buildLanguageOption('gu', '🇮🇳 ગુજરાતી'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String localeCode, String label) {
    final isSelected = _selectedLocale?.languageCode == localeCode;
    return ListTile(
      title: Text(label),
      trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
      onTap: () {
        setState(() {
          _selectedLocale = Locale(localeCode);
        });
        Navigator.pop(context);
        if (widget.setLocale != null) {
          widget.setLocale!(Locale(localeCode));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + bottomInset),
          children: [
            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: colorScheme.primaryContainer,
                        child: Icon(
                          Icons.store,
                          color: colorScheme.primary,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.appTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Version 1.0.0',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'App Settings',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  _buildSettingTile(
                    context,
                    l10n.language,
                    _getLanguageLabel(),
                    Icons.language,
                    _showLanguageSelector,
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'Theme',
                    'Light',
                    Icons.brightness_6,
                    () {},
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'Notifications',
                    'On',
                    Icons.notifications,
                    () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Business Settings',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  _buildSettingTile(
                    context,
                    'Shop Name',
                    'My Flower Shop',
                    Icons.store,
                    () {},
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'Shop Address',
                    'Sector 15, Noida',
                    Icons.location_on,
                    () {},
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'Phone Number',
                    '+91 98765 43210',
                    Icons.phone,
                    () {},
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'Currency',
                    '₹ (INR)',
                    Icons.currency_rupee,
                    () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Data & Storage',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  _buildSettingTile(
                    context,
                    'Backup Data',
                    'Last backup: Today',
                    Icons.backup,
                    () {},
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'Export Data',
                    'Export to CSV',
                    Icons.file_download,
                    () {},
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'Clear All Data',
                    'Delete all app data',
                    Icons.delete_forever,
                    () {},
                    isDanger: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Help & Support',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  _buildSettingTile(
                    context,
                    'Help Center',
                    'FAQs and guides',
                    Icons.help,
                    () {},
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'Contact Support',
                    'Get help from our team',
                    Icons.support_agent,
                    () {},
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'Rate App',
                    'Share your feedback',
                    Icons.star,
                    () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'Made with ❤️ for Indian Florists',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _getLanguageLabel() {
    if (_selectedLocale?.languageCode == 'hi') return 'हिन्दी';
    if (_selectedLocale?.languageCode == 'gu') return 'ગુજરાતી';
    return 'English';
  }

  Widget _buildSettingTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap, {
    bool isDanger = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDanger ? Colors.red : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: isDanger ? Colors.red : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}
