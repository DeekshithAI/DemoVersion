import 'package:flutter/material.dart';

/// Sideview Analysis Result Screen
///
/// Purpose: Display tree health analysis results from video analysis
/// Data: Receives Map with total_trees, survey_id, farmer_id, and trees array
/// Trees: Each tree contains parts (stem, bud, leaves) with health_status and confidence
///
/// Navigation: Called from SideviewVideoCaptureScreen after successful analysis
class SideviewResultScreen extends StatelessWidget {
  const SideviewResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final results =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (results == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Analysis Result')),
        body: const Center(child: Text('No results available')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sideview Analysis'),
        backgroundColor: Colors.green.shade700,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(results),
            const SizedBox(height: 16),
            _buildTreesList(results['trees'] as List? ?? []),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/dashboard', (route) => false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Back to Dashboard',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(Map<String, dynamic> results) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Analysis Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            _buildInfoRow(
              'Total Trees',
              results['total_trees']?.toString() ?? '0',
            ),
            _buildInfoRow(
              'Survey ID',
              results['survey_id']?.toString() ?? 'N/A',
            ),
            _buildInfoRow(
              'Farmer ID',
              results['farmer_id']?.toString() ?? 'N/A',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildTreesList(List trees) {
    if (trees.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No tree data available'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tree Analysis',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...trees.asMap().entries.map((entry) {
          final index = entry.key;
          final tree = entry.value as Map<String, dynamic>;
          return _buildTreeCard(index + 1, tree);
        }),
      ],
    );
  }

  Widget _buildTreeCard(int treeNumber, Map<String, dynamic> tree) {
    final parts = tree['parts'] as List? ?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          'Tree #$treeNumber',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: [
          if (parts.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No part data available'),
            )
          else
            ...parts.map((part) => _buildPartRow(part as Map<String, dynamic>)),
        ],
      ),
    );
  }

  Widget _buildPartRow(Map<String, dynamic> part) {
    final partType = part['part_type'] ?? 'Unknown';
    final healthStatus = part['health_status'] ?? 'Unknown';
    final confidence = part['confidence'];

    Color statusColor;
    if (healthStatus.toString().toLowerCase().contains('healthy')) {
      statusColor = Colors.green;
    } else if (healthStatus.toString().toLowerCase().contains('disease')) {
      statusColor = Colors.red;
    } else {
      statusColor = Colors.orange;
    }

    return ListTile(
      leading: Icon(_getIconForPart(partType), color: statusColor),
      title: Text(partType),
      subtitle: Text(healthStatus),
      trailing: confidence != null
          ? Chip(
              label: Text('${(confidence * 100).toStringAsFixed(0)}%'),
              backgroundColor: statusColor.withOpacity(0.2),
            )
          : null,
    );
  }

  IconData _getIconForPart(String partType) {
    switch (partType.toLowerCase()) {
      case 'stem':
        return Icons.height;
      case 'bud':
        return Icons.bubble_chart;
      case 'leaf':
      case 'leaves':
        return Icons.eco;
      default:
        return Icons.circle;
    }
  }
}
