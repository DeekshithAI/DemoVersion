import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:final_version/core/theme/app_theme.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/core/providers/language_provider.dart';
import 'package:final_version/shared/widgets/custom_button.dart';
import 'package:final_version/l10n/app_localizations.dart';
import 'package:final_version/features/settings/services/farmer_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _name = '';
  String _email = '';
  String _phone = '';
  int? _farmerId;
  bool _notificationsEnabled = true;
  bool _hasLoadedSettings = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasLoadedSettings) {
      _hasLoadedSettings = true;
      _loadSettings();
    }
  }

  Future<void> _loadSettings() async {
    final l10n = AppLocalizations.of(context)!;
    final prefs = await SharedPreferences.getInstance();

    // Load Farmer ID
    final farmerId = await FarmerService.getFarmerId();

    if (!mounted) return;
    setState(() {
      _farmerId = farmerId;
      _name = prefs.getString('userName') ?? l10n.defaultUserName;
      _email = prefs.getString('email') ?? l10n.defaultEmail;
      _phone = prefs.getString('phone') ?? l10n.notSet;
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
    });
  }

  Future<void> _toggleNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', value);
    setState(() => _notificationsEnabled = value);
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(l10n.logout),
          content: Text(l10n.logoutConfirmation),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                l10n.logout,
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    }
  }

  Future<void> _editFarmerId() async {
    final controller = TextEditingController(text: _farmerId?.toString() ?? '');

    final newId = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Farmer ID'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Farmer ID',
              hintText: 'Enter your Farmer ID',
              border: OutlineInputBorder(),
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final id = int.tryParse(controller.text);
                if (id != null && id > 0) {
                  Navigator.pop(context, id);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a valid Farmer ID'),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (newId != null) {
      await FarmerService.setFarmerId(newId);
      setState(() {
        _farmerId = newId;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Farmer ID updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.colorCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.h3),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.bodyLarge),
        ],
      ),
    );
  }

  Widget _buildEditableField(
    String label,
    String value,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.caption),
                  const SizedBox(height: 4),
                  Text(value, style: AppTextStyles.bodyLarge),
                ],
              ),
            ),
            Icon(icon, color: AppColors.colorPrimary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return Consumer<LanguageProvider>(
      builder: (context, langProvider, child) {
        final l10n = AppLocalizations.of(context)!;
        final currentLang = langProvider.locale.languageCode;

        final languages = [
          {'code': 'en', 'name': l10n.english},
          {'code': 'kn', 'name': l10n.kannada},
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.language, style: AppTextStyles.caption),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: languages.map((lang) {
                final isSelected = currentLang == lang['code'];
                return ChoiceChip(
                  label: Text(lang['name']!),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      langProvider.setLocale(Locale(lang['code']!));
                    }
                  },
                  selectedColor: AppColors.colorPrimary,
                  backgroundColor: AppColors.colorBg,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNotificationToggle() {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(l10n.notifications, style: AppTextStyles.bodyLarge),
        Switch(
          value: _notificationsEnabled,
          onChanged: _toggleNotifications,
          activeThumbColor: AppColors.colorPrimary,
        ),
      ],
    );
  }

  Widget _buildLinkItem(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: AppColors.iconGray, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: AppTextStyles.bodyLarge)),
            const Icon(Icons.chevron_right, color: AppColors.iconGray),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        title: Text(l10n.settings),
        backgroundColor: AppColors.colorPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSection(l10n.profile, [
            _buildEditableField(
              'Farmer ID',
              _farmerId?.toString() ?? 'Not Set',
              Icons.edit,
              _editFarmerId,
            ),
            const Divider(height: 24),
            _buildReadOnlyField(l10n.name, _name),
            _buildReadOnlyField(l10n.email, _email),
            _buildReadOnlyField(l10n.phone, _phone),
          ]),
          _buildSection(l10n.generalSettings, [
            _buildLanguageSelector(),
            const SizedBox(height: 16),
            _buildNotificationToggle(),
          ]),
          _buildSection(l10n.about, [
            _buildReadOnlyField(l10n.version, '1.0.0'),
            const Divider(),
            _buildLinkItem(
              l10n.about,
              Icons.info_outline,
              () => Navigator.pushNamed(context, '/about'),
            ),
            _buildLinkItem(l10n.termsService, Icons.privacy_tip_outlined, () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.termsComingSoon)));
            }),
          ]),
          CustomButton(
            text: l10n.logout,
            onPressed: _logout,
            backgroundColor: AppColors.danger,
          ),
        ],
      ),
    );
  }
}
