import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/drone_survey_provider.dart';
import '../widgets/drone_button.dart';

class SurveySummaryScreen extends StatelessWidget {
  const SurveySummaryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey Summary'),
        backgroundColor: const Color(0xFF2E7D32),
      ),
      body: Consumer<DroneSurveyProvider>(
        builder: (context, provider, _) {
          final report = provider.surveyReport;

          if (report == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final totalTrees = report['trees_analyzed'] ?? 0;
          final healthyCount = report['healthy_count'] ?? 0;
          final unhealthyCount = report['unhealthy_count'] ?? 0;
          final criticalCount = report['critical_count'] ?? 0;
          final avgHealth = report['average_health_percentage'] ?? 0.0;
          final overallStatus = report['overall_status'] ?? 'unknown';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF2E7D32),
                        const Color(0xFF2E7D32).withOpacity(0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Overall Farm Health',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${avgHealth.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          overallStatus.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildSummaryCard(
                  'Trees Analyzed',
                  '$totalTrees',
                  Icons.eco,
                  Colors.blue,
                ),
                _buildSummaryCard(
                  'Healthy Trees',
                  '$healthyCount',
                  Icons.check_circle,
                  Colors.green,
                ),
                _buildSummaryCard(
                  'Unhealthy Trees',
                  '$unhealthyCount',
                  Icons.warning_amber,
                  Colors.orange,
                ),
                _buildSummaryCard(
                  'Critical Trees',
                  '$criticalCount',
                  Icons.error,
                  Colors.red,
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.yellow[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.yellow[700]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb, color: Colors.yellow[700]),
                          const SizedBox(width: 8),
                          const Text(
                            'Recommendations',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (criticalCount > 0)
                        const Text(
                          '• Immediate attention needed for critical trees',
                        ),
                      if (unhealthyCount > 0)
                        const Text('• Monitor unhealthy trees closely'),
                      const Text('• Regular inspection recommended'),
                      const Text(
                        '• Maintain proper irrigation and fertilization',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                DroneButton(
                  text: 'Done',
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/drone-home',
                      (route) => false,
                    );
                  },
                  icon: Icons.check,
                ),
                const SizedBox(height: 12),
                DroneButton(
                  text: 'View History',
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/drone-history');
                  },
                  isPrimary: false,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
