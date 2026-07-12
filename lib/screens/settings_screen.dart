import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../managers/business_settings_manager.dart';
import '../l10n/app_localizations.dart';
import '../providers/language_provider.dart';
import '../providers/voice_provider.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final BusinessSettingsManager _businessSettingsManager =
      BusinessSettingsManager();
  String _shopName = 'My Flower Shop';
  String _ownerName = '';
  String _businessPhone = '';
  String _businessAddress = '';
  bool _gstRegistered = true;
  String _gstNumber = '';
  int _defaultDeliveryChargePaise = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<LanguageProvider>().loadSavedLanguage();
        context.read<VoiceProvider>().loadVoiceSetting();
        _loadBusinessSettings();
      }
    });
  }

  Future<void> _loadBusinessSettings() async {
    final settings = await _businessSettingsManager.load();
    if (!mounted) return;
    setState(() {
      _shopName = settings.shopName;
      _ownerName = settings.ownerName;
      _businessPhone = settings.phone;
      _businessAddress = settings.address;
      _gstRegistered = settings.gstRegistered;
      _gstNumber = settings.gstNumber;
      _defaultDeliveryChargePaise = settings.defaultDeliveryChargePaise;
    });
  }

  Future<void> _editBusinessTextField({
    required String title,
    required String initialValue,
    required Future<void> Function(String value) onSave,
    TextInputType? keyboardType,
  }) async {
    final controller = TextEditingController(text: initialValue);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(labelText: title),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == null) return;
    await onSave(result);
    await _loadBusinessSettings();
  }

  Future<void> _showDeliveryChargeEditor() async {
    final controller = TextEditingController(
      text: (_defaultDeliveryChargePaise / 100).toStringAsFixed(0),
    );

    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Default Delivery Charge'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Amount',
            prefixText: '₹',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amount = int.tryParse(controller.text.trim()) ?? 0;
              if (amount < 0) {
                return;
              }
              Navigator.pop(context, amount * 100);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == null) return;

    await _businessSettingsManager.setDefaultDeliveryChargePaise(result);
    if (!mounted) return;
    setState(() => _defaultDeliveryChargePaise = result);
  }

  void _showLanguageSelector() {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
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
            _buildLanguageOption(sheetContext, 'en', '🇬🇧 English'),
            _buildLanguageOption(sheetContext, 'hi', '🇮🇳 हिन्दी'),
            _buildLanguageOption(sheetContext, 'gu', '🇮🇳 ગુજરાતી'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
    BuildContext sheetContext,
    String localeCode,
    String label,
  ) {
    final languageProvider = context.watch<LanguageProvider>();
    final isSelected =
        languageProvider.currentLocale.languageCode == localeCode;
    return ListTile(
      title: Text(label),
      trailing:
          isSelected ? const Icon(Icons.check, color: Colors.green) : null,
      onTap: () async {
        Navigator.of(sheetContext).pop();
        await context.read<LanguageProvider>().setLanguage(localeCode);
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
              l10n.appSettings,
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
                  _buildVoiceSettingTile(context, l10n),
                  const Divider(),
                  _buildDisabledSettingTile(
                    context,
                    l10n.theme,
                    'Available in Version 2',
                    Icons.brightness_6,
                  ),
                  const Divider(),
                  _buildDisabledSettingTile(
                    context,
                    l10n.notifications,
                    'Available in Version 2',
                    Icons.notifications,
                  ),
                  const Divider(),
                  _buildDisabledSettingTile(
                    context,
                    'Printer',
                    'Available in Version 2',
                    Icons.print,
                  ),
                  const Divider(),
                  _buildDisabledSettingTile(
                    context,
                    'Backup',
                    'Available in Version 2',
                    Icons.backup,
                  ),
                  const Divider(),
                  _buildDisabledSettingTile(
                    context,
                    'Barcode Scanner',
                    'Available in Version 2',
                    Icons.qr_code_scanner,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.businessSettings,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('GST Registered?'),
                    subtitle: Text(_gstRegistered ? 'Yes' : 'No'),
                    value: _gstRegistered,
                    onChanged: (value) async {
                      await _businessSettingsManager.setGstRegistered(value);
                      if (!mounted) return;
                      setState(() => _gstRegistered = value);
                    },
                    secondary: const Icon(Icons.receipt_long),
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'Default Delivery Charge',
                    '₹${(_defaultDeliveryChargePaise / 100).toStringAsFixed(0)}',
                    Icons.local_shipping,
                    _showDeliveryChargeEditor,
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    l10n.shopName,
                    _shopName,
                    Icons.store,
                    () => _editBusinessTextField(
                      title: l10n.shopName,
                      initialValue: _shopName,
                      onSave: _businessSettingsManager.setShopName,
                    ),
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'Owner Name',
                    _ownerName.isEmpty ? '-' : _ownerName,
                    Icons.person,
                    () => _editBusinessTextField(
                      title: 'Owner Name',
                      initialValue: _ownerName,
                      onSave: _businessSettingsManager.setOwnerName,
                    ),
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    l10n.shopAddress,
                    _businessAddress.isEmpty ? '-' : _businessAddress,
                    Icons.location_on,
                    () => _editBusinessTextField(
                      title: l10n.shopAddress,
                      initialValue: _businessAddress,
                      onSave: _businessSettingsManager.setAddress,
                    ),
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    l10n.phoneNumber,
                    _businessPhone.isEmpty ? '-' : _businessPhone,
                    Icons.phone,
                    () => _editBusinessTextField(
                      title: l10n.phoneNumber,
                      initialValue: _businessPhone,
                      keyboardType: TextInputType.phone,
                      onSave: _businessSettingsManager.setPhone,
                    ),
                  ),
                  const Divider(),
                  _buildSettingTile(
                    context,
                    'GST Number',
                    _gstNumber.isEmpty ? '-' : _gstNumber,
                    Icons.confirmation_number,
                    () => _editBusinessTextField(
                      title: 'GST Number',
                      initialValue: _gstNumber,
                      onSave: _businessSettingsManager.setGstNumber,
                    ),
                  ),
                  const Divider(),
                  _buildDisabledSettingTile(
                    context,
                    l10n.currency,
                    'Available in Version 2',
                    Icons.currency_rupee,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.dataStorage,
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
                    l10n.backupData,
                    'Available in Version 2',
                    Icons.backup,
                    null,
                  ),
                  const Divider(),
                  _buildDisabledSettingTile(
                    context,
                    l10n.exportData,
                    'Available in Version 2',
                    Icons.file_download,
                  ),
                  const Divider(),
                  _buildDisabledSettingTile(
                    context,
                    l10n.clearAllData,
                    'Available in Version 2',
                    Icons.delete_forever,
                    isDanger: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.helpSupport,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  _buildDisabledSettingTile(
                    context,
                    l10n.helpCenter,
                    'Available in Version 2',
                    Icons.help,
                  ),
                  const Divider(),
                  _buildDisabledSettingTile(
                    context,
                    l10n.contactSupport,
                    'Available in Version 2',
                    Icons.support_agent,
                  ),
                  const Divider(),
                  _buildDisabledSettingTile(
                    context,
                    l10n.rateApp,
                    'Available in Version 2',
                    Icons.star,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                l10n.madeWithLove,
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
    final languageProvider = context.watch<LanguageProvider>();
    final localeCode = languageProvider.currentLocale.languageCode;
    if (localeCode == 'hi') return 'हिन्दी';
    if (localeCode == 'gu') return 'ગુજરાતી';
    return 'English';
  }

  Widget _buildSettingTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback? onTap, {
    bool isDanger = false,
  }) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDanger
                  ? Colors.red
                  : (enabled ? null : Colors.grey.shade500),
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
                      color: isDanger
                          ? Colors.red
                          : (enabled ? null : Colors.grey.shade600),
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
            if (enabled)
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
              )
            else
              Icon(
                Icons.lock_outline,
                size: 18,
                color: Colors.grey.shade400,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDisabledSettingTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon, {
    bool isDanger = false,
  }) {
    return _buildSettingTile(
      context,
      title,
      subtitle,
      icon,
      null,
      isDanger: isDanger,
    );
  }

  Widget _buildVoiceSettingTile(BuildContext context, AppLocalizations l10n) {
    return _buildDisabledSettingTile(
      context,
      l10n.voiceInput,
      'Available in Version 2',
      Icons.mic,
    );
  }
}
