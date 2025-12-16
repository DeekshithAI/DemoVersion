import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:final_version/core/theme/app_colors.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/features/ml/services/topview_api_service.dart';
import 'package:final_version/shared/widgets/custom_button.dart';

class TopviewResultScreen extends StatefulWidget {
  const TopviewResultScreen({super.key});

  @override
  State<TopviewResultScreen> createState() => _TopviewResultScreenState();
}

class _TopviewResultScreenState extends State<TopviewResultScreen> {
  final _apiService = TopviewApiService();
  bool _isLoadingAnnotated = false;
  Uint8List? _annotatedImageBytes;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_annotatedImageBytes == null &&
        !_isLoadingAnnotated &&
        _error == null) {
      _loadAnnotatedImage();
    }
  }

  Future<void> _loadAnnotatedImage() async {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final imageFile = args?['imageFile'] as File?;

    if (imageFile == null) return;

    setState(() {
      _isLoadingAnnotated = true;
      _error = null;
    });

    try {
      final bytes = await _apiService.getAnnotatedImage(imageFile);
      setState(() {
        _annotatedImageBytes = Uint8List.fromList(bytes);
        _isLoadingAnnotated = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load annotated image: $e';
        _isLoadingAnnotated = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final result = args?['result'] as Map<String, dynamic>?;

    final treeCount = result?['count'] as int? ?? 0;
    final centroids = result?['centroids'] as List<dynamic>? ?? [];

    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        backgroundColor: AppColors.colorPrimary,
        elevation: 0,
        title: Text(
          'Trees Detected',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tree count card
              Card(
                color: AppColors.colorCard,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: AppColors.colorPrimary, width: 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(Icons.park, size: 64, color: AppColors.colorPrimary),
                      const SizedBox(height: 16),
                      Text(
                        'Detected $treeCount Trees',
                        style: AppTextStyles.h1.copyWith(
                          color: AppColors.colorPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your farm has been successfully analyzed',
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

              // Annotated Image Section
              Text('Annotated Image:', style: AppTextStyles.h3),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.colorPrimary, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: _isLoadingAnnotated
                      ? Container(
                          height: 300,
                          color: AppColors.colorCard,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(
                                  color: AppColors.colorPrimary,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Loading annotated image...',
                                  style: AppTextStyles.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        )
                      : _error != null
                      ? Container(
                          height: 300,
                          color: AppColors.colorCard,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 48,
                                  color: AppColors.danger,
                                ),
                                const SizedBox(height: 16),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                  child: Text(
                                    _error!,
                                    style: AppTextStyles.bodySmall,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextButton(
                                  onPressed: _loadAnnotatedImage,
                                  child: Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _annotatedImageBytes != null
                      ? Image.memory(_annotatedImageBytes!, fit: BoxFit.contain)
                      : Container(
                          height: 300,
                          color: AppColors.colorCard,
                          child: Center(
                            child: Text(
                              'No annotated image available',
                              style: AppTextStyles.bodySmall,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),

              // Detection details
              if (centroids.isNotEmpty) ...[
                Text('Detection Details:', style: AppTextStyles.h3),
                const SizedBox(height: 12),
                Card(
                  color: AppColors.colorCard,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildInfoRow('Total Trees', treeCount.toString()),
                        const Divider(),
                        _buildInfoRow('Confidence Level', 'High'),
                        const Divider(),
                        _buildInfoRow('Analysis Type', 'Top-View Detection'),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),

              // Action buttons
              CustomButton(
                text: 'Analyze Another Image',
                onPressed: () {
                  Navigator.pop(context);
                },
                backgroundColor: AppColors.colorPrimary,
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Back to Home',
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                backgroundColor: AppColors.colorAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
