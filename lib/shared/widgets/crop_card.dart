import 'package:flutter/material.dart';
import 'package:final_version/core/theme/app_theme.dart';
import 'package:final_version/core/theme/app_text_styles.dart';

class CropCard extends StatelessWidget {
  final String name;
  final String emoji;
  final bool isSelected;
  final VoidCallback onSelected;

  const CropCard({
    super.key,
    required this.name,
    required this.emoji,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelected,
      child: Card(
        color: isSelected
            ? AppColors.colorPrimary.withValues(alpha: 0.1)
            : AppColors.colorCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
          side: isSelected
              ? const BorderSide(color: AppColors.colorPrimary, width: 2)
              : BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 48)),
              const SizedBox(height: 8),
              Text(name, style: AppTextStyles.h3),
            ],
          ),
        ),
      ),
    );
  }
}
