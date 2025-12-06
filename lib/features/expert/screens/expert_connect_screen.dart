import 'package:flutter/material.dart';
import 'package:final_version/core/theme/app_colors.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/shared/widgets/custom_button.dart';
import 'package:final_version/l10n/app_localizations.dart';

class ExpertConnectScreen extends StatefulWidget {
  const ExpertConnectScreen({super.key});

  @override
  State<ExpertConnectScreen> createState() => _ExpertConnectScreenState();
}

class _ExpertConnectScreenState extends State<ExpertConnectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _issueController = TextEditingController();
  String _selectedCategory = 'diseaseDiagnosis';
  bool _isSubmitting = false;

  final List<String> _categories = [
    'diseaseDiagnosis',
    'pestControl',
    'soilManagement',
    'irrigation',
    'fertilizerGuidance',
    'generalQuery',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _issueController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => _isSubmitting = false);

      showDialog(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppColors.colorPrimary,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(l10n.successTitle),
              ],
            ),
            content: Text(l10n.requestSubmitted),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: Text(l10n.ok),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        backgroundColor: AppColors.colorPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(l10n.connectWithExpert),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.support_agent,
                        size: 64,
                        color: AppColors.colorPrimary,
                      ),
                      const SizedBox(height: 16),
                      Text(l10n.getExpertAdvice, style: AppTextStyles.h2),
                      const SizedBox(height: 8),
                      Text(
                        l10n.expertIntro,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(l10n.yourDetails, style: AppTextStyles.h3),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: '${l10n.name} *',
                  hintText: l10n.nameHint,
                  prefixIcon: const Icon(Icons.person_outline),
                  filled: true,
                  fillColor: AppColors.colorCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: AppColors.colorPrimary,
                      width: 2,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.nameRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: '${l10n.phone} *',
                  hintText: l10n.phoneHint,
                  prefixIcon: const Icon(Icons.phone_outlined),
                  filled: true,
                  fillColor: AppColors.colorCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: AppColors.colorPrimary,
                      width: 2,
                    ),
                  ),
                  counterText: '',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.phoneRequired;
                  }
                  // Remove any non-digit characters
                  final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
                  if (digitsOnly.length != 10) {
                    return 'Phone number must be exactly 10 digits';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text(l10n.issueCategory, style: AppTextStyles.h3),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.colorCard,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down),
                    items: _categories.map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(_getCategoryLabel(category, l10n)),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedCategory = newValue;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(l10n.describeIssue, style: AppTextStyles.h3),
              const SizedBox(height: 16),
              TextFormField(
                controller: _issueController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: l10n.describeIssueHint,
                  filled: true,
                  fillColor: AppColors.colorCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: AppColors.colorPrimary,
                      width: 2,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.issueDescriptionRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: l10n.submitRequest,
                icon: Icons.send,
                onPressed: _submitRequest,
                isLoading: _isSubmitting,
              ),
              const SizedBox(height: 16),
              Card(
                color: AppColors.colorAccent.withValues(alpha: 0.1),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.colorPrimary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.responseTimeMessage,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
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

  String _getCategoryLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'diseaseDiagnosis':
        return l10n.categoryDiseaseDiagnosis;
      case 'pestControl':
        return l10n.categoryPestControl;
      case 'soilManagement':
        return l10n.categorySoilManagement;
      case 'irrigation':
        return l10n.categoryIrrigation;
      case 'fertilizerGuidance':
        return l10n.categoryFertilizerGuidance;
      case 'generalQuery':
        return l10n.categoryGeneralQuery;
      default:
        return key;
    }
  }
}
