import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:final_version/core/theme/app_colors.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/features/ml/services/sideview_api_service.dart';
import 'package:final_version/shared/widgets/custom_button.dart';
import 'package:final_version/features/settings/services/farmer_service.dart';

/// Sideview Video Capture Screen
///
/// Purpose: Record or upload videos for comprehensive tree health analysis
/// API: Sends to /api/drone/sideview endpoint (requires farmer_id, survey_id)
/// Flow: Record/Gallery → Video Selection → Survey ID Input → Analysis → Result Screen
///
/// Used in: Drone Survey workflow for detailed multi-tree analysis
/// Video analyzed frame-by-frame, results aggregated by tree
class SideviewVideoCaptureScreen extends StatefulWidget {
  const SideviewVideoCaptureScreen({super.key});

  @override
  State<SideviewVideoCaptureScreen> createState() =>
      _SideviewVideoCaptureScreenState();
}

class _SideviewVideoCaptureScreenState
    extends State<SideviewVideoCaptureScreen> {
  final _apiService = SideviewApiService();
  final _imagePicker = ImagePicker();
  File? _selectedVideo;
  bool _isAnalyzing = false;
  int? _surveyId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get survey_id from arguments if passed
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args['survey_id'] != null) {
      _surveyId = args['survey_id'] as int;
    }
  }

  Future<void> _recordVideo() async {
    final XFile? video = await _imagePicker.pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(seconds: 60),
    );

    if (video != null) {
      setState(() {
        _selectedVideo = File(video.path);
      });
    }
  }

  Future<void> _pickVideoFromGallery() async {
    final XFile? video = await _imagePicker.pickVideo(
      source: ImageSource.gallery,
    );

    if (video != null) {
      setState(() {
        _selectedVideo = File(video.path);
      });
    }
  }

  Future<void> _analyzeVideo() async {
    if (_selectedVideo == null) return;

    // Get farmer ID
    final farmerId = await FarmerService.getFarmerId();
    if (farmerId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please set up your Farmer ID in Settings'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
      return;
    }

    // Get survey ID (from arguments or prompt user)
    int? surveyId = _surveyId;
    if (surveyId == null) {
      surveyId = await _promptForSurveyId();
      if (surveyId == null) return;
    }

    setState(() {
      _isAnalyzing = true;
    });

    try {
      final result = await _apiService.analyzeVideo(
        videoFile: _selectedVideo!,
        farmerId: farmerId,
        surveyId: surveyId,
      );

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });

        Navigator.pushNamed(
          context,
          '/sideview-result',
          arguments: {
            'result': result,
            'surveyId': surveyId,
            'farmerId': farmerId,
          },
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Analysis failed: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Future<int?> _promptForSurveyId() async {
    final controller = TextEditingController();
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Survey ID'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Survey ID',
            hintText: 'e.g., 1',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final id = int.tryParse(controller.text);
              Navigator.pop(context, id);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        backgroundColor: AppColors.colorPrimary,
        elevation: 0,
        title: const Text(
          'Analyze Side View',
          style: TextStyle(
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
                  Text('Analyzing video...', style: AppTextStyles.h3),
                  const SizedBox(height: 12),
                  const Text(
                    'This may take a few minutes',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_selectedVideo != null) ...[
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.videocam,
                                  size: 80,
                                  color: AppColors.colorPrimary,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Video Selected',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _selectedVideo!.path.split('/').last,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        text: 'Analyze This Video',
                        onPressed: _analyzeVideo,
                        icon: Icons.analytics,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(() {
                            _selectedVideo = null;
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Choose Different Video'),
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
                              Icons.videocam,
                              size: 100,
                              color: AppColors.iconGray,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Record or Upload Video',
                              style: AppTextStyles.h2,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Record a video of the coconut tree from different angles',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      CustomButton(
                        text: 'Record Video',
                        onPressed: _recordVideo,
                        icon: Icons.videocam,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _pickVideoFromGallery,
                        icon: const Icon(Icons.video_library),
                        label: const Text('Choose from Gallery'),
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
