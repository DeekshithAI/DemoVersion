
import 'package:flutter/material.dart';
import 'package:final_version/core/theme/app_theme.dart';

class FormCard extends StatelessWidget {
  final String label;
  final Widget child;
  final IconData? icon;

  const FormCard({super.key, required this.label, required this.child, this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.colorCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.colorPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (icon != null)
                  Icon(
                    icon,
                    color: AppColors.iconGray,
                  ),
                if (icon != null) const SizedBox(width: 12),
                Expanded(child: child),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
