import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:final_version/core/theme/app_colors.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/l10n/app_localizations.dart';
import 'package:final_version/shared/widgets/custom_button.dart';

class CropSelectionScreen extends StatefulWidget {
  const CropSelectionScreen({super.key});

  @override
  State<CropSelectionScreen> createState() => _CropSelectionScreenState();
}

class _CropSelectionScreenState extends State<CropSelectionScreen> {
  final Set<String> _selectedCrops = {};

  final List<Map<String, String>> _crops = [
    {'key': 'coconut', 'emoji': '🥥'},
    {'key': 'palm', 'emoji': '🌴'},
    {'key': 'banana', 'emoji': '🍌'},
  ];


  Future<void> _continueToDashboard() async {
    if (_selectedCrops.isEmpty) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.selectAtLeastOneCrop)));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('selectedCrops', _selectedCrops.toList());

    if (mounted) {
      Navigator.pushNamed(context, '/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l10n.selectYourCrops, style: AppTextStyles.h3),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.cropsQuestion, style: AppTextStyles.h2),
              const SizedBox(height: 8),
              Text(l10n.selectAllThatApply, style: AppTextStyles.bodyLarge),
              const SizedBox(height: 24),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: _crops.length,
                  itemBuilder: (context, index) {
                    final crop = _crops[index];
                    final cropKey = crop['key']!;
                    final isSelected = _selectedCrops.contains(cropKey);

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedCrops.remove(cropKey);
                          } else {
                            _selectedCrops.add(cropKey);
                          }
                        });
                      },
                      child: Card(
                        color: AppColors.colorCard,
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.colorPrimary
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    crop['emoji']!,
                                    style: const TextStyle(fontSize: 64),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _getCropLabel(cropKey, l10n),
                                    style: AppTextStyles.h3,
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Container(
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
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: l10n.continueButton,
                onPressed: _continueToDashboard,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getCropLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'coconut':
        return l10n.cropCoconut;
      case 'palm':
        return l10n.cropPalm;
      case 'banana':
        return l10n.cropBanana;
      case 'rice':
        return l10n.cropRice;
      case 'wheat':
        return l10n.cropWheat;
      case 'corn':
        return l10n.cropCorn;
      default:
        return key;
    }
  }
}
