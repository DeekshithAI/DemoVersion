import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/drone_survey_provider.dart';
import '../models/survey_model.dart';
import '../widgets/tree_card.dart';

class SurveyHistoryDetailScreen extends StatefulWidget {
  const SurveyHistoryDetailScreen({Key? key}) : super(key: key);

  @override
  State<SurveyHistoryDetailScreen> createState() =>
      _SurveyHistoryDetailScreenState();
}

class _SurveyHistoryDetailScreenState extends State<SurveyHistoryDetailScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSurveyDetails();
    });
  }

  Future<void> _loadSurveyDetails() async {
    final survey = ModalRoute.of(context)?.settings.arguments as SurveyModel?;
    if (survey == null) return;

    final provider = context.read<DroneSurveyProvider>();

    try {
      await provider.loadSurveyTrees(survey.id);
      await provider.loadSurveyReport(survey.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load details: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final survey = ModalRoute.of(context)?.settings.arguments as SurveyModel?;

    if (survey == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Survey Details'),
          backgroundColor: const Color(0xFF2E7D32),
        ),
        body: const Center(child: Text('Survey not found')),
      );
    }

    final dateFormat = DateFormat('MMMM dd, yyyy • hh:mm a');

    return Scaffold(
      appBar: AppBar(
        title: Text('Survey #${survey.id}'),
        backgroundColor: const Color(0xFF2E7D32),
      ),
      body: Consumer<DroneSurveyProvider>(
        builder: (context, provider, _) {
          if (_isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final trees = provider.currentTrees;
          final report = provider.surveyReport;

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: const Color(0xFF2E7D32).withOpacity(0.1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 16, color: Colors.black54),
                        const SizedBox(width: 8),
                        Text(
                          dateFormat.format(survey.createdAt),
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    if (survey.landLocation != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              size: 16, color: Colors.black54),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              survey.landLocation!,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (report != null) ...[
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatChip(
                            'Healthy',
                            '${report['healthy_count'] ?? 0}',
                            Colors.green,
                          ),
                          _buildStatChip(
                            'Unhealthy',
                            '${report['unhealthy_count'] ?? 0}',
                            Colors.orange,
                          ),
                          _buildStatChip(
                            'Critical',
                            '${report['critical_count'] ?? 0}',
                            Colors.red,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (trees != null && trees.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: trees.length,
                    itemBuilder: (context, index) {
                      return TreeCard(tree: trees[index]);
                    },
                  ),
                )
              else
                const Expanded(
                  child: Center(
                    child: Text('No tree data available'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
