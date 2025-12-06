import 'package:flutter/material.dart';
import 'package:final_version/core/theme/app_theme.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/shared/widgets/custom_button.dart';
import 'package:final_version/features/ml/services/ml2_api_service.dart';
import 'package:final_version/l10n/app_localizations.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _ml2Service = Ml2ApiService();
  bool _backendHealthy = false;
  bool _checkingHealth = true;

  @override
  void initState() {
    super.initState();
    _checkBackendHealth();
  }

  Future<void> _checkBackendHealth() async {
    setState(() => _checkingHealth = true);

    try {
      await _ml2Service.getHealth();
      setState(() {
        _backendHealthy = true;
        _checkingHealth = false;
      });
    } catch (e) {
      setState(() {
        _backendHealthy = false;
        _checkingHealth = false;
      });
    }
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.colorCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.colorBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.colorPrimary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.caption),
                const SizedBox(height: 4),
                Text(value, style: AppTextStyles.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkCard(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.colorCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.colorPrimary, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.h3.copyWith(fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.iconGray),
          ],
        ),
      ),
    );
  }

  Widget _buildBackendStatus(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.colorCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.cloud_outlined,
                color: AppColors.colorPrimary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.backendStatus,
                    style: AppTextStyles.h3.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _checkingHealth
                        ? l10n.checkingStatus
                        : _backendHealthy
                        ? l10n.connected
                        : l10n.disconnected,
                    style: AppTextStyles.caption.copyWith(
                      color: _checkingHealth
                          ? AppColors.iconGray
                          : _backendHealthy
                          ? AppColors.colorPrimary
                          : AppColors.danger,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (_checkingHealth)
            const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.colorPrimary,
              ),
            )
          else
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _backendHealthy
                    ? AppColors.colorPrimary
                    : AppColors.danger,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        title: Text(l10n.about),
        backgroundColor: AppColors.colorPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.colorPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.agriculture,
                    size: 64,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(l10n.appName, style: AppTextStyles.h1),
                const SizedBox(height: 8),
                Text(l10n.appTagline, style: AppTextStyles.bodyLarge),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildInfoCard(l10n.version, '1.0.0', Icons.info_outline),
          const SizedBox(height: 12),
          _buildBackendStatus(context),
          const SizedBox(height: 24),
          Text(l10n.aboutApp, style: AppTextStyles.h3),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.colorCard,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              l10n.aboutDescription,
              style: AppTextStyles.bodyLarge,
              textAlign: TextAlign.justify,
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.contactSupport, style: AppTextStyles.h3),
          const SizedBox(height: 12),
          _buildLinkCard(l10n.website, l10n.visitWebsite, Icons.language, () {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.openingWebsite)));
          }),
          const SizedBox(height: 12),
          _buildLinkCard(
            l10n.supportEmail,
            l10n.supportEmailAddress,
            Icons.email_outlined,
            () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.openingEmail)));
            },
          ),
          const SizedBox(height: 12),
          _buildLinkCard(
            l10n.privacyPolicy,
            l10n.readPrivacyPolicy,
            Icons.privacy_tip_outlined,
            () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.privacyComingSoon)));
            },
          ),
          const SizedBox(height: 12),
          _buildLinkCard(
            l10n.termsService,
            l10n.readTerms,
            Icons.description_outlined,
            () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.termsComingSoon)));
            },
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: l10n.thankYou,
            onPressed: () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.thankYouSupport)));
            },
            icon: Icons.star,
          ),
        ],
      ),
    );
  }
}
