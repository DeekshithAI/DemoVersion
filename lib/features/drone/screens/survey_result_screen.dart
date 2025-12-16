import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/drone_survey_provider.dart';
import '../widgets/tree_card.dart';
import '../widgets/drone_button.dart';

class SurveyResultScreen extends StatelessWidget {
  const SurveyResultScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey Results'),
        backgroundColor: const Color(0xFF2E7D32),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<DroneSurveyProvider>(
        builder: (context, provider, _) {
          final trees = provider.currentTrees;
          final imageUrl = provider.getAnnotatedImageUrl();

          if (trees.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.warning_amber, size: 64, color: Colors.orange),
                  SizedBox(height: 16),
                  Text('No tree data available'),
                ],
              ),
            );
          }

          return Column(
            children: [
              if (imageUrl != null)
                Container(
                  height: 250,
                  width: double.infinity,
                  color: Colors.grey[200],
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.broken_image,
                          size: 64,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
                ),
              Container(
                padding: const EdgeInsets.all(16),
                color: const Color(0xFF2E7D32).withOpacity(0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat('Total Trees', '${trees.length}', Icons.eco),
                    _buildStat(
                      'Healthy',
                      '${trees.where((t) => t.isHealthy).length}',
                      Icons.check_circle,
                      color: Colors.green,
                    ),
                    _buildStat(
                      'Critical',
                      '${trees.where((t) => t.isCritical).length}',
                      Icons.warning,
                      color: Colors.red,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: trees.length,
                  itemBuilder: (context, index) {
                    return TreeCard(tree: trees[index]);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: DroneButton(
                  text: 'View Summary',
                  onPressed: () {
                    Navigator.pushNamed(context, '/drone-summary');
                  },
                  icon: Icons.summarize,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon, {Color? color}) {
    return Column(
      children: [
        Icon(icon, size: 32, color: color ?? const Color(0xFF2E7D32)),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}
