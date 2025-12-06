import 'package:flutter/material.dart';
import 'package:final_version/core/theme/app_colors.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/l10n/app_localizations.dart';

class CropAnalysisScreen extends StatelessWidget {
  const CropAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        backgroundColor: AppColors.colorPrimary,
        elevation: 0,
        title: Text(
          l10n.analyzeCrop,
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.selectViewType,
                style: AppTextStyles.h2,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildViewCard(
                      context: context,
                      title: l10n.topView,
                      icon: Icons.crop_square_rounded,
                      subtitle: l10n.comingSoon,
                      enabled: false,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.comingSoon),
                            backgroundColor: AppColors.colorAccent,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    _buildViewCard(
                      context: context,
                      title: l10n.sideView,
                      icon: Icons.view_sidebar_rounded,
                      subtitle: l10n.aiDiseaseDetection,
                      enabled: true,
                      onTap: () {
                        Navigator.pushNamed(context, '/ml-capture');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required String subtitle,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Card(
        color: enabled
            ? AppColors.colorCard
            : AppColors.colorCard.withValues(alpha: 0.5),
        elevation: enabled ? 8 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: enabled ? AppColors.colorPrimary : AppColors.iconGray,
            width: 2,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: enabled
                      ? AppColors.colorPrimary.withValues(alpha: 0.1)
                      : AppColors.iconGray.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 64,
                  color: enabled ? AppColors.colorPrimary : AppColors.iconGray,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: AppTextStyles.h2.copyWith(
                  color: enabled
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: enabled
                      ? AppColors.colorPrimary
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
