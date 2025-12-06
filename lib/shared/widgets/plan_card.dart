import 'package:flutter/material.dart';
import 'package:final_version/core/theme/app_theme.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/l10n/app_localizations.dart';

class PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final List<String> features;
  final bool isSelected;
  final VoidCallback onSelected;

  const PlanCard({
    super.key,
    required this.title,
    required this.price,
    required this.features,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: onSelected,
      child: Card(
        color: isSelected
            ? AppColors.colorPrimary.withValues(alpha: 0.1)
            : AppColors.colorCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: isSelected
              ? const BorderSide(color: AppColors.colorPrimary, width: 2)
              : BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.h3),
              const SizedBox(height: 8),
              Text(price, style: AppTextStyles.h2),
              const SizedBox(height: 16),
              ...features.map(
                (feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.colorPrimary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(feature, style: AppTextStyles.bodyLarge),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onSelected,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelected
                        ? AppColors.colorPrimary
                        : AppColors.colorAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                  ),
                  child: Text(
                    isSelected ? l10n.planSelected : l10n.planSelect,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
