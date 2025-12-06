import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:final_version/core/theme/app_theme.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/features/ml/services/ml2_api_service.dart';
import 'package:final_version/l10n/app_localizations.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _ml2Service = Ml2ApiService();
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      debugPrint('=== Loading Analysis History ===');
      // Load from LOCAL database, not backend API
      final history = await _ml2Service.getLocalHistory();
      debugPrint('Loaded ${history.length} items from local database');

      history.sort((a, b) {
        final dateA =
            DateTime.tryParse(a['timestamp'] ?? a['date'] ?? '') ??
            DateTime(2000);
        final dateB =
            DateTime.tryParse(b['timestamp'] ?? b['date'] ?? '') ??
            DateTime(2000);
        return dateB.compareTo(dateA);
      });

      setState(() {
        _history = history;
        _isLoading = false;
      });

      debugPrint('History loaded successfully');
    } catch (e, stackTrace) {
      debugPrint('ERROR loading history: $e');
      debugPrint('Stack trace: $stackTrace');
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Widget _buildHistoryCard(Map<String, dynamic> item, AppLocalizations l10n) {
    final cropType = item['crop_type'] ?? item['part'] ?? l10n.unknown;
    final dateStr =
        item['timestamp'] ?? item['date'] ?? item['created_at'] ?? '';
    final status = item['status'] ?? item['disease'] ?? l10n.unknown;
    final confidence =
        item['confidence'] ??
        item['status_confidence'] ??
        item['health_score'] ??
        0.0;
    final score = (confidence is int)
        ? confidence.toDouble()
        : (confidence as double? ?? 0.0);
    final isHealthy = status.toString().toLowerCase().contains('healthy');
    // Local database stores file path, not URL
    final imagePath = item['image_path'] ?? '';
    final part = item['part'] ?? item['part_detected'] ?? l10n.notAvailable;

    DateTime? date;
    try {
      date = DateTime.parse(dateStr);
    } catch (e) {
      date = null;
    }

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/ml-result',
          arguments: {'result': item, 'isFromHistory': true},
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.colorCard,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                bottomLeft: Radius.circular(20),
              ),
              child: imagePath.isNotEmpty && File(imagePath).existsSync()
                  ? Image.file(
                      File(imagePath),
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 100,
                          height: 100,
                          color: AppColors.colorBg,
                          child: const Icon(
                            Icons.image_not_supported,
                            color: AppColors.iconGray,
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 100,
                      height: 100,
                      color: AppColors.colorBg,
                      child: const Icon(Icons.image, color: AppColors.iconGray),
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cropType,
                      style: AppTextStyles.h3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.category_outlined,
                          size: 14,
                          color: AppColors.iconGray,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.partWithValue(part),
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    if (date != null)
                      Text(
                        DateFormat('MMM dd, yyyy \u2022 hh:mm a').format(date),
                        style: AppTextStyles.caption,
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isHealthy
                                ? AppColors.colorPrimary
                                : AppColors.danger,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isHealthy ? Icons.check_circle : Icons.warning,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                status.length > 15
                                    ? '${status.substring(0, 15)}...'
                                    : status,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (score > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.colorAccent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${score.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(Icons.chevron_right, color: AppColors.iconGray),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        title: Text(l10n.analysisHistory),
        backgroundColor: AppColors.colorPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        color: AppColors.colorPrimary,
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.colorPrimary),
              )
            : _errorMessage != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppColors.danger,
                      ),
                      const SizedBox(height: 16),
                      Text(l10n.errorLoadingHistory, style: AppTextStyles.h3),
                      const SizedBox(height: 8),
                      Text(
                        _errorMessage!,
                        style: AppTextStyles.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            : _history.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history, size: 64, color: AppColors.iconGray),
                    const SizedBox(height: 16),
                    Text(l10n.noHistory, style: AppTextStyles.h3),
                    const SizedBox(height: 8),
                    Text(l10n.startAnalyzing, style: AppTextStyles.bodySmall),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _history.length,
                itemBuilder: (context, index) {
                  return _buildHistoryCard(_history[index], l10n);
                },
              ),
      ),
    );
  }
}
