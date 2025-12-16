import 'package:flutter/material.dart';
import '../models/tree_model.dart';
import '../models/tree_part_model.dart';

/// Card widget to display tree information and health status
class TreeCard extends StatelessWidget {
  final TreeModel tree;
  final VoidCallback? onTap;

  const TreeCard({Key? key, required this.tree, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Determine health status color
    Color getStatusColor() {
      if (tree.criticalAlert) return Colors.red;
      if (tree.finalStatus == 'healthy') return Colors.green;
      if (tree.finalStatus == 'unhealthy') return Colors.orange;
      if (tree.finalStatus == 'critical') return Colors.red;
      return Colors.grey;
    }

    // Determine status icon
    IconData getStatusIcon() {
      if (tree.criticalAlert) return Icons.warning_amber_rounded;
      if (tree.finalStatus == 'healthy') return Icons.check_circle;
      if (tree.finalStatus == 'unhealthy') return Icons.error_outline;
      if (tree.finalStatus == 'critical') return Icons.dangerous;
      return Icons.help_outline;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with tree number and status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tree #${tree.treeNumber}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: getStatusColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: getStatusColor(), width: 1.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          getStatusIcon(),
                          size: 16,
                          color: getStatusColor(),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          tree.finalStatus?.toUpperCase() ?? 'PENDING',
                          style: TextStyle(
                            color: getStatusColor(),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Health percentage
              if (tree.finalHealthPercentage != null) ...[
                Row(
                  children: [
                    Icon(Icons.favorite, size: 18, color: getStatusColor()),
                    const SizedBox(width: 8),
                    Text(
                      'Health: ${tree.finalHealthPercentage!.toStringAsFixed(1)}%',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],

              // Tree parts summary
              if (tree.parts.isNotEmpty) ...[
                Text(
                  'Parts analyzed: ${tree.parts.length}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tree.parts.map((part) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getPartColor(part).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _getPartColor(part),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        part.partName,
                        style: TextStyle(
                          fontSize: 11,
                          color: _getPartColor(part),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              // Position information
              if (tree.cx != null && tree.cy != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.my_location,
                      size: 14,
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Position: (${tree.cx}, ${tree.cy})',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ],

              // Tap hint
              if (onTap != null) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Tap for details',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 12,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getPartColor(TreePartModel part) {
    final status = part.status.toLowerCase();
    if (status == 'healthy') return Colors.green;
    if (status.contains('unhealthy') || status.contains('disease'))
      return Colors.orange;
    if (status.contains('critical') || status.contains('rot'))
      return Colors.red;
    return Colors.grey;
  }
}
