import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:final_version/core/theme/app_colors.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/features/ml/services/sideview_api_service.dart';
import 'package:final_version/l10n/app_localizations.dart';
import 'package:final_version/shared/widgets/custom_button.dart';

/// Sideview Image Capture Screen
///
/// Purpose: Capture single images of tree parts (stem, bud, leaves) for disease analysis
/// API: Sends to /sideview/analyze endpoint
/// Flow: Camera/Gallery → Image Selection → Analysis → Result Screen
///
/// Used in: Analyze Crop feature for quick single-image diagnosis
class SideviewImageCaptureScreen extends StatefulWidget {
  const SideviewImageCaptureScreen({super.key});

  @override
  State<SideviewImageCaptureScreen> createState() =>
      _SideviewImageCaptureScreenState();
}

class _SideviewImageCaptureScreenState
    extends State<SideviewImageCaptureScreen> {
  final _apiService = SideviewApiService();
  final _imagePicker = ImagePicker();
  File? _selectedImage;
  bool _isAnalyzing = false;
  bool _initializedFromArgs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromArgs) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null) {
        if (args is File) {
          _selectedImage = args;
          // Start analysis after the current frame so UI is ready
          WidgetsBinding.instance.addPostFrameCallback((_) => _analyzeImage());
        } else if (args is Map && args['imageFile'] is File) {
          _selectedImage = args['imageFile'] as File;
          WidgetsBinding.instance.addPostFrameCallback((_) => _analyzeImage());
        }
      }
      _initializedFromArgs = true;
    }
  }

  Future<void> _pickImageFromCamera() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
      _analyzeImage();
    }
  }

  Future<void> _pickImageFromGallery() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
      _analyzeImage();
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      final result = await _apiService.analyzeImage(_selectedImage!);

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });

        Navigator.pushNamed(
          context,
          '/ml-result',
          arguments: {'result': result, 'imageFile': _selectedImage},
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });

        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.analysisFailed}: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        backgroundColor: AppColors.colorPrimary,
        elevation: 0,
        title: Text(
          l10n.captureCropImage,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: _isAnalyzing
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.colorPrimary),
                  const SizedBox(height: 24),
                  Text(l10n.analyzingCropImage, style: AppTextStyles.h3),
                ],
              ),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_selectedImage != null) ...[
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(
                            _selectedImage!,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        text: l10n.analyzeThisImage,
                        onPressed: _analyzeImage,
                        icon: Icons.analytics,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _selectedImage = null;
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.chooseDifferentImage),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          side: BorderSide(
                            color: AppColors.colorPrimary,
                            width: 2,
                          ),
                          foregroundColor: AppColors.colorPrimary,
                        ),
                      ),
                    ] else ...[
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo,
                              size: 100,
                              color: AppColors.iconGray,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              l10n.captureOrUpload,
                              style: AppTextStyles.h2,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.captureInstructions,
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      CustomButton(
                        text: l10n.takePhoto,
                        onPressed: _pickImageFromCamera,
                        icon: Icons.camera_alt,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _pickImageFromGallery,
                        icon: const Icon(Icons.photo_library),
                        label: Text(l10n.chooseFromGallery),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          side: BorderSide(
                            color: AppColors.colorPrimary,
                            width: 2,
                          ),
                          foregroundColor: AppColors.colorPrimary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}
