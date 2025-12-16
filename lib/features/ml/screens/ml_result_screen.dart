import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:final_version/core/theme/app_colors.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/l10n/app_localizations.dart';
import 'package:final_version/shared/widgets/custom_button.dart';
import 'package:final_version/shared/widgets/donut_chart.dart';
import 'package:flutter_tts/flutter_tts.dart';

class MlResultScreen extends StatefulWidget {
  const MlResultScreen({super.key});

  @override
  State<MlResultScreen> createState() => _MlResultScreenState();
}

class _MlResultScreenState extends State<MlResultScreen> {
  late final FlutterTts _tts;
  String _currentLocale = 'en-US';

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();
    _setupTts();
  }

  Future<void> _setupTts() async {
    final langCode = WidgetsBinding
        .instance
        .platformDispatcher
        .locale
        .languageCode
        .toLowerCase();
    // Map simple language codes to TTS locales
    _currentLocale = langCode == 'kn' ? 'kn-IN' : 'en-US';
    await _tts.setLanguage(_currentLocale);
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
  }

  Future<void> _speak(String text) async {
    if (text.trim().isEmpty) return;
    try {
      await _tts.stop();
      await _tts.setLanguage(_currentLocale);
      await _tts.speak(text);
    } catch (_) {}
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  String _labelFromValue(dynamic candidate, {String fallback = 'Unknown'}) {
    if (candidate == null) return fallback;
    if (candidate is String) return candidate.isNotEmpty ? candidate : fallback;
    if (candidate is Map) {
      for (final key in ['label', 'prediction', 'class', 'name', 'title']) {
        final value = candidate[key];
        if (value is String && value.isNotEmpty) return value;
      }
    }
    if (candidate is Iterable && candidate.isNotEmpty) {
      return _labelFromValue(candidate.first, fallback: fallback);
    }
    return candidate.toString();
  }

  double _normalizeNumber(double value) {
    if (value.isNaN) return 0.0;
    if (value <= 1) {
      return (value * 100).clamp(0.0, 100.0);
    }
    return value.clamp(0.0, 100.0);
  }

  double _convertConfidence(dynamic candidate) {
    if (candidate is num) return _normalizeNumber(candidate.toDouble());
    if (candidate is String) {
      final parsed = double.tryParse(candidate);
      if (parsed != null) {
        return _normalizeNumber(parsed);
      }
    }
    return 0.0;
  }

  List<String> _normalizeList(dynamic raw) {
    if (raw is Iterable) {
      return raw
          .map((item) => _labelFromValue(item, fallback: ''))
          .where((value) => value.isNotEmpty)
          .toList();
    }
    if (raw is String && raw.isNotEmpty) {
      return [raw];
    }
    return [];
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: AppTextStyles.h3),
    );
  }

  Widget _infoCard({required Widget child}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: AppColors.colorCard,
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (args == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.resultsTitle)),
        body: Center(child: Text(l10n.noResults)),
      );
    }

    final result = args['result'] as Map<String, dynamic>;
    final File? imageFile = args['imageFile'] as File?;
    final bool isFromHistory = args['isFromHistory'] == true;

    // Handle invalid/out-of-distribution images
    if (result["error"] != null) {
      return Scaffold(
        backgroundColor: AppColors.colorBg,
        appBar: AppBar(
          title: Text("Invalid Image", style: AppTextStyles.h3),
          backgroundColor: AppColors.colorBg,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_rounded, size: 80, color: AppColors.danger),
                const SizedBox(height: 24),
                Text(
                  result["error"],
                  style: AppTextStyles.h2.copyWith(color: AppColors.danger),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                if (result["reason"] != null)
                  Text(
                    result["reason"],
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 32),
                CustomButton(
                  text: "Try Again",
                  icon: Icons.refresh,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Extract part prediction (nested format: result['part']['prediction'])
    final partRaw = result['part'];
    final partDetected = partRaw is Map
        ? _labelFromValue(partRaw['prediction'], fallback: l10n.notAvailable)
        : _labelFromValue(partRaw, fallback: l10n.notAvailable);

    // Extract status prediction (nested format: result['status']['prediction'])
    final statusRaw = result['status'];
    final statusLabel = statusRaw is Map
        ? _labelFromValue(statusRaw['prediction'], fallback: l10n.unknown)
        : _labelFromValue(statusRaw, fallback: l10n.unknown);

    final disease = statusLabel;
    final isHealthy = statusLabel.toLowerCase().contains('healthy');

    // Extract confidence from nested status object
    final statusConfidence = statusRaw is Map ? statusRaw['confidence'] : null;
    final score = _convertConfidence(statusConfidence ?? 0.0);

    final recommendations = _normalizeList(result['recommendations']);
    final fertilizers = _normalizeList(result['fertilizers']);

    final screenWidth = MediaQuery.of(context).size.width;
    final donutSize = screenWidth < 360 ? 130.0 : 160.0;

    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        backgroundColor: AppColors.colorBg,
        elevation: 0,
        title: Text(l10n.analysisResults, style: AppTextStyles.h3),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (imageFile != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    imageFile,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
              else if (isFromHistory)
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.colorAccent.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.image, size: 64),
                ),
              const SizedBox(height: 16),
              Center(
                child: DonutChart(
                  score: score.clamp(0.0, 100.0),
                  size: donutSize,
                  isHealthy: isHealthy,
                ),
              ),
              const SizedBox(height: 20),
              const SizedBox(height: 24),
              _sectionTitle(l10n.partDetected),
              _infoCard(
                child: Row(
                  children: [
                    const Icon(
                      Icons.category_outlined,
                      color: AppColors.colorPrimary,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.partDetected,
                            style: AppTextStyles.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(partDetected, style: AppTextStyles.h3),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _sectionTitle(l10n.statusLabel),
              _infoCard(
                child: Row(
                  children: [
                    Icon(
                      isHealthy ? Icons.check_circle : Icons.warning,
                      color: isHealthy
                          ? AppColors.colorPrimary
                          : AppColors.danger,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.statusLabel,
                            style: AppTextStyles.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            statusLabel,
                            style: AppTextStyles.h3.copyWith(
                              color: isHealthy
                                  ? AppColors.colorPrimary
                                  : AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (recommendations.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.recommendations,
                          style: AppTextStyles.h3,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Speak recommendations',
                        onPressed: () => _speak(recommendations.join('. ')),
                        icon: const Icon(Icons.volume_up),
                        color: AppColors.colorPrimary,
                      ),
                    ],
                  ),
                ),
                Column(
                  children: recommendations
                      .map(
                        (text) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _infoCard(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.lightbulb_outline,
                                  color: AppColors.colorAccent,
                                  size: 22,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    text,
                                    style: AppTextStyles.bodyLarge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 24),
              ],
              if (fertilizers.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.recommendedFertilizers,
                          style: AppTextStyles.h3,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Speak fertilizers',
                        onPressed: () => _speak(fertilizers.join('. ')),
                        icon: const Icon(Icons.volume_up),
                        color: AppColors.colorPrimary,
                      ),
                    ],
                  ),
                ),
                Column(
                  children: fertilizers
                      .map(
                        (text) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _infoCard(
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.eco,
                                  color: AppColors.colorPrimary,
                                  size: 22,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    text,
                                    style: AppTextStyles.bodyLarge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 24),
              ],
              CustomButton(
                text: l10n.askChatbot,
                icon: Icons.chat,
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/chat',
                    arguments: {'disease': disease},
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 6, bottom: 16),
                child: Text(
                  'Ask AI about this disease',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              CustomButton(
                text: l10n.contactExpert,
                icon: Icons.person,
                backgroundColor: AppColors.colorAccent,
                onPressed: () =>
                    Navigator.pushNamed(context, '/expert-connect'),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 6, bottom: 16),
                child: Text(
                  'Connect to plant doctor',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: imageFile != null
                    ? () async {
                        try {
                          await Share.shareXFiles(
                            [XFile(imageFile.path)],
                            text: l10n.analysisShareMessage(
                              disease,
                              score.toStringAsFixed(1),
                            ),
                          );
                        } catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${l10n.errorOccurred}: $error'),
                              ),
                            );
                          }
                        }
                      }
                    : null,
                icon: const Icon(Icons.share),
                label: Text(l10n.shareResults),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.colorPrimary,
                  side: const BorderSide(
                    color: AppColors.colorPrimary,
                    width: 2,
                  ),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 6, bottom: 16),
                child: Text(
                  'Share image + diagnosis',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/history'),
                icon: const Icon(Icons.history),
                label: Text(l10n.viewHistory),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.colorAccent,
                  side: const BorderSide(
                    color: AppColors.colorAccent,
                    width: 2,
                  ),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 6, bottom: 16),
                child: Text(
                  'View all previous reports',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
