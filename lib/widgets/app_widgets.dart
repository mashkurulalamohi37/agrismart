import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../models/app_models.dart';

/// Standardized Loading Spinner complying with Vercel Accessibility guidelines
class AppLoadingSpinner extends StatelessWidget {
  final String? message;
  final double size;

  const AppLoadingSpinner({
    super.key,
    this.message,
    this.size = 28.0,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: const CircularProgressIndicator(
                strokeWidth: 2.8,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryEmerald),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 14),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Status Badge for health states, tags, and severity chips
class StatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color borderColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.borderColor,
    this.icon,
  });

  factory StatusBadge.optimal({required String label, IconData? icon}) {
    return StatusBadge(
      label: label,
      backgroundColor: AppColors.statusOptimalBg,
      textColor: AppColors.statusOptimal,
      borderColor: AppColors.statusOptimalBorder,
      icon: icon ?? Icons.check_circle_outline,
    );
  }

  factory StatusBadge.warning({required String label, IconData? icon}) {
    return StatusBadge(
      label: label,
      backgroundColor: AppColors.statusWarningBg,
      textColor: AppColors.statusWarning,
      borderColor: AppColors.statusWarningBorder,
      icon: icon ?? Icons.warning_amber_rounded,
    );
  }

  factory StatusBadge.critical({required String label, IconData? icon}) {
    return StatusBadge(
      label: label,
      backgroundColor: AppColors.statusCriticalBg,
      textColor: AppColors.statusCritical,
      borderColor: AppColors.statusCriticalBorder,
      icon: icon ?? Icons.error_outline,
    );
  }

  factory StatusBadge.info({required String label, IconData? icon}) {
    return StatusBadge(
      label: label,
      backgroundColor: AppColors.statusInfoBg,
      textColor: AppColors.statusInfo,
      borderColor: AppColors.statusInfoBorder,
      icon: icon ?? Icons.info_outline,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// High-Craft Sensor Gauge Card for IoT Telemetry
class SensorGaugeCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final double percentage; // 0.0 to 1.0
  final Color accentColor;
  final IconData icon;
  final String statusText;
  final bool isOptimal;

  const SensorGaugeCard({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
    required this.percentage,
    required this.accentColor,
    required this.icon,
    required this.statusText,
    required this.isOptimal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: accentColor),
              ),
              StatusBadge(
                label: statusText,
                backgroundColor: isOptimal ? AppColors.statusOptimalBg : AppColors.statusWarningBg,
                textColor: isOptimal ? AppColors.statusOptimal : AppColors.statusWarning,
                borderColor: isOptimal ? AppColors.statusOptimalBorder : AppColors.statusWarningBorder,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(title, style: AppTypography.bodyMedium),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppTypography.displayMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percentage.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: AppColors.surfaceHover,
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// DAE / Weather Advisory Banner (Anti-Slop: clean solid container with clear border)
class AdvisoryBanner extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const AdvisoryBanner({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.campaign_rounded,
    this.backgroundColor = AppColors.statusInfoBg,
    this.borderColor = AppColors.statusInfoBorder,
    this.iconColor = AppColors.statusInfo,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
