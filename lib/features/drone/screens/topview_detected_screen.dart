import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/drone_survey_provider.dart';
import '../widgets/drone_button.dart';

class TopviewDetectedScreen extends StatelessWidget {
  const TopviewDetectedScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final result =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final totalTrees = result?['total_trees'] ?? 0;
    final provider = context.read<DroneSurveyProvider>();
    final imageUrl = provider.getAnnotatedImageUrl();
    final localRef = provider.localSurveyRef;
    final surveyId = provider.currentSurvey?.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trees Detected'),
        backgroundColor: const Color(0xFF2E7D32),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 64,
                    color: Color(0xFF2E7D32),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Detected $totalTrees Trees',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your farm has been successfully analyzed',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (imageUrl != null) ...[
              if (localRef != null) ...[
                Text(
                  'Survey: $localRef ${surveyId != null ? '(#$surveyId)' : ''}',
                ),
                const SizedBox(height: 8),
              ],
              const Text(
                'Annotated Image:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Colors.red,
                            ),
                            SizedBox(height: 8),
                            Text('Failed to load image'),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
            DroneButton(
              text: 'Continue to Side-view Upload',
              onPressed: () {
                Navigator.pushReplacementNamed(
                  context,
                  '/drone-upload-sideview',
                );
              },
              icon: Icons.arrow_forward,
            ),
            const SizedBox(height: 12),
            DroneButton(
              text: 'Re-upload Image',
              onPressed: () {
                Navigator.pop(context);
              },
              isPrimary: false,
            ),
          ],
        ),
      ),
    );
  }
}
