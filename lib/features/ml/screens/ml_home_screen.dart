import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:final_version/core/theme/app_theme.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/features/ml/services/ml2_api_service.dart';
import 'package:final_version/l10n/app_localizations.dart';
import 'package:final_version/shared/widgets/custom_button.dart';

class MlHomeScreen extends StatefulWidget {
  const MlHomeScreen({super.key});

  @override
  State<MlHomeScreen> createState() => _MlHomeScreenState();
}

class _MlHomeScreenState extends State<MlHomeScreen> {
  final _apiService = Ml2ApiService();
  final _picker = ImagePicker();
  bool _isAnalyzing = false;
  bool _isBackendHealthy = false;
  bool _isCheckingHealth = true;

  @override
  void initState() {
    super.initState();
    _checkBackendHealth();
  }

  Future<void> _checkBackendHealth() async {
    try {
      await _apiService.getHealth();
      setState(() {
        _isBackendHealthy = true;
        _isCheckingHealth = false;
      });
    } catch (e) {
      setState(() {
        _isBackendHealthy = false;
        _isCheckingHealth = false;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final imageFile = File(pickedFile.path);
        final l10n = AppLocalizations.of(context)!;

        if (!mounted) return;

        setState(() => _isAnalyzing = true);

        // show a simple modal progress
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );

        try {
          final result = await _apiService.predict(imageFile);
          if (mounted) {
            Navigator.of(context).pop(); // close progress dialog
            setState(() => _isAnalyzing = false);

            Navigator.pushNamed(
              context,
              '/ml-result',
              arguments: {'result': result, 'imageFile': imageFile},
            );
          }
        } catch (e) {
          if (mounted) {
            Navigator.of(context).pop();
            setState(() => _isAnalyzing = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${l10n.analysisFailed}: $e')),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${l10n.errorOccurred}: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        backgroundColor: AppColors.colorBg,
        elevation: 0,
        title: Text(l10n.aiPlantAnalysis, style: AppTextStyles.h3),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.colorPrimary,
                      AppColors.colorPrimaryLight,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.colorPrimary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.nature,
                      size: 80,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l10n.coconutCareTitle,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.coconutCareSubtitle,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    if (_isCheckingHealth)
                      const CircularProgressIndicator(color: Colors.white)
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isBackendHealthy
                                ? Icons.check_circle
                                : Icons.error,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isBackendHealthy
                                ? l10n.backendOnline
                                : l10n.backendOffline,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              if (_isAnalyzing) ...[
                const SizedBox(height: 8),
                Center(child: CircularProgressIndicator()),
                const SizedBox(height: 16),
              ] else ...[
                CustomButton(
                  text: l10n.takePhoto,
                  icon: Icons.camera_alt,
                  onPressed: () => _pickImage(ImageSource.camera),
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: l10n.chooseFromGallery,
                  icon: Icons.photo_library,
                  backgroundColor: AppColors.colorAccent,
                  onPressed: () => _pickImage(ImageSource.gallery),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
