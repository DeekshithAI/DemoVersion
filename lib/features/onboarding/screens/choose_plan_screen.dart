import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:final_version/core/theme/app_colors.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/l10n/app_localizations.dart';
import 'package:final_version/shared/widgets/custom_button.dart';

class ChoosePlanScreen extends StatefulWidget {
  const ChoosePlanScreen({super.key});

  @override
  State<ChoosePlanScreen> createState() => _ChoosePlanScreenState();
}

class _ChoosePlanScreenState extends State<ChoosePlanScreen> {
  String _selectedPlan = 'basic';

  Future<void> _continueToCropSelection() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedPlan', _selectedPlan);

    if (mounted) {
      Navigator.pushNamed(context, '/crop-selection');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plans = [
      {
        'title': l10n.basicPlan,
        'price': l10n.free,
        'features': [
          l10n.monitorUpToTwoCrops,
          l10n.basicDiseaseDetection,
          l10n.weeklyReports,
          l10n.communitySupport,
        ],
        'planId': 'basic',
      },
      {
        'title': l10n.premiumPlan,
        'price': '₹399${l10n.perMonth}',
        'features': [
          l10n.monitorUpToFiveCrops,
          l10n.advancedAiDetection,
          l10n.realTimeAlerts,
          l10n.dailyReports,
          l10n.prioritySupport,
        ],
        'planId': 'premium',
        'isPremium': true,
      },
      {
        'title': l10n.expertPlan,
        'price': '₹999${l10n.perMonth}',
        'features': [
          l10n.unlimitedMonitoring,
          l10n.expertAiDetection,
          l10n.realTimeAlertsSms,
          l10n.hourlyDetailedReports,
          l10n.expertSupport247,
          l10n.weatherForecasts,
          l10n.soilAnalysis,
        ],
        'planId': 'expert',
        'isExpert': true,
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l10n.choosePlan, style: AppTextStyles.h3),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  itemCount: plans.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final plan = plans[index];
                    return _buildPlanCard(
                      title: plan['title'] as String,
                      price: plan['price'] as String,
                      features: plan['features'] as List<String>,
                      planId: plan['planId'] as String,
                      isPremium: plan['isPremium'] as bool? ?? false,
                      isExpert: plan['isExpert'] as bool? ?? false,
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: l10n.continueButton,
                onPressed: _continueToCropSelection,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String price,
    required List<String> features,
    required String planId,
    bool isPremium = false,
    bool isExpert = false,
  }) {
    final isSelected = _selectedPlan == planId;
    final l10n = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlan = planId;
        });
      },
      child: Card(
        color: AppColors.colorCard,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? AppColors.colorPrimary : Colors.transparent,
            width: 3,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(title, style: AppTextStyles.h2),
                          if (isPremium) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.colorAccent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.popular,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                          if (isExpert) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.colorPrimary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.recommended,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        price,
                        style: AppTextStyles.h3.copyWith(
                          color: AppColors.colorPrimary,
                        ),
                      ),
                    ],
                  ),
                  if (isSelected)
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: AppColors.colorPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              ...features.map(
                (feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.colorPrimary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(feature, style: AppTextStyles.bodyLarge),
                      ),
                    ],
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
