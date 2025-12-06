// lib/shared/widgets/donut_chart.dart
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:final_version/core/theme/app_colors.dart';
import 'package:final_version/l10n/app_localizations.dart';

class DonutChartPainter extends CustomPainter {
  final double percentage;
  final Color color;
  final Color backgroundColor;

  DonutChartPainter({
    required this.percentage,
    required this.color,
    this.backgroundColor = const Color(0xFFE6EFE0),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final strokeWidth = radius * 0.22;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final foregroundPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: -math.pi / 2 + 2 * math.pi * (percentage / 100),
        colors: [color.withValues(alpha: 0.95), color.withValues(alpha: 0.7)],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius - strokeWidth / 2, backgroundPaint);

    final sweepAngle = (percentage / 100) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      -math.pi / 2,
      sweepAngle,
      false,
      foregroundPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class DonutChart extends StatelessWidget {
  final double score;
  final double size;
  final bool isHealthy;

  const DonutChart({
    super.key,
    required this.score,
    this.size = 180,
    this.isHealthy = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = isHealthy ? AppColors.colorPrimary : AppColors.danger;
    final l10n = AppLocalizations.of(context)!;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: score.clamp(0.0, 100.0)),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: DonutChartPainter(
                  percentage: animatedValue,
                  color: color,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${animatedValue.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: size * 0.18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    animatedValue >= 50
                        ? l10n.statusHealthy
                        : l10n.statusUnhealthy,
                    style: TextStyle(
                      fontSize: size * 0.08,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
