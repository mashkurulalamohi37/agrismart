import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_widgets.dart';
import '../providers/app_state.dart';

class IrrigationScreen extends StatelessWidget {
  final AppStateProvider state;

  const IrrigationScreen({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final isBn = state.currentLanguage == 'bn';
    final telemetry = state.telemetry;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(
          state.tr('irrigation_title'),
          style: AppTypography.headlineSmall.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Language Toggle',
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryWash,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primaryMint.withOpacity(0.4)),
              ),
              child: Text(
                isBn ? 'EN' : 'বাং',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.primaryForest,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            onPressed: state.toggleLanguage,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.tr('irrigation_sub'),
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Water Source Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.skyTint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.iotAzure.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.solar_power_outlined, size: 20, color: AppColors.iotAzure),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      state.tr('source'),
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Main Motor Pump State & Control Card
            _buildPumpControlCard(state, isBn, telemetry),
            const SizedBox(height: 20),

            // Mode Switcher Card (Auto AI vs Manual)
            _buildModeSwitcherCard(state, isBn),
            const SizedBox(height: 20),

            // Moisture Trigger Slider
            _buildThresholdSliderCard(state, isBn),
            const SizedBox(height: 20),

            // Water Savings & Sustainability Metrics (Project Doc Objective #3)
            _buildWaterConservationCard(state, isBn),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPumpControlCard(AppStateProvider state, bool isBn, dynamic telemetry) {
    final isRunning = state.isPumpRunning;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRunning ? AppColors.primaryMint : AppColors.borderDefault,
          width: isRunning ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: isRunning ? const Color(0x1810B981) : const Color(0x06000000),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                state.tr('pump_state'),
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w600),
              ),
              StatusBadge(
                label: isRunning ? state.tr('pump_on') : state.tr('pump_off'),
                backgroundColor: isRunning ? AppColors.statusOptimalBg : AppColors.surfaceHover,
                textColor: isRunning ? AppColors.statusOptimal : AppColors.textMuted,
                borderColor: isRunning ? AppColors.statusOptimalBorder : AppColors.borderStrong,
                icon: isRunning ? Icons.power_rounded : Icons.power_off_rounded,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Central Motor Status Graphic
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isRunning ? AppColors.primaryWash : AppColors.canvas,
              border: Border.all(
                color: isRunning ? AppColors.primaryMint : AppColors.borderDefault,
                width: 3,
              ),
            ),
            child: Icon(
              Icons.water_drop_rounded,
              size: 48,
              color: isRunning ? AppColors.iotAzure : AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),

          Text(
            '${state.tr('moisture')}: ${telemetry.soilMoisture}%',
            style: AppTypography.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 20),

          // Big 48dp+ Action Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => state.setPumpState(!isRunning),
              style: ElevatedButton.styleFrom(
                backgroundColor: isRunning ? AppColors.statusCritical : AppColors.primaryEmerald,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: Icon(isRunning ? Icons.stop_circle_outlined : Icons.play_circle_outline, size: 22),
              label: Text(
                isRunning ? state.tr('stop_pump') : state.tr('start_pump'),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSwitcherCard(AppStateProvider state, bool isBn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.isAutoIrrigation ? state.tr('mode_auto') : state.tr('mode_manual'),
                  style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  state.isAutoIrrigation
                      ? (isBn
                          ? 'মাটির আর্দ্রতা নির্দিষ্ট সীমার নিচে নামলে মোটর নিজে থেকেই চালু হবে।'
                          : 'Pump automatically engages when moisture drops below threshold.')
                      : (isBn
                          ? 'মোটর শুধুমাত্র আপনার নির্দেশনায় চালু ও বন্ধ থাকবে।'
                          : 'Automated triggers disabled; user manually operates the pump.'),
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: state.isAutoIrrigation,
            activeColor: AppColors.primaryEmerald,
            onChanged: state.toggleAutoIrrigation,
          ),
        ],
      ),
    );
  }

  Widget _buildThresholdSliderCard(AppStateProvider state, bool isBn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                state.tr('moisture_trigger'),
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryWash,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${state.moistureAutoThreshold.toInt()}%',
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.primaryForest,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isBn
                ? 'আর্দ্রতা এই সীমার নিচে নামলে এআই স্বয়ংক্রিয়ভাবে সেচ চালু করবে।'
                : 'When soil moisture drops below this percentage, auto-pump activates.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted, fontSize: 12),
          ),
          Slider(
            value: state.moistureAutoThreshold,
            min: 25.0,
            max: 55.0,
            divisions: 6,
            activeColor: AppColors.primaryEmerald,
            inactiveColor: AppColors.surfaceHover,
            label: '${state.moistureAutoThreshold.toInt()}%',
            onChanged: state.isAutoIrrigation ? state.setMoistureThreshold : null,
          ),
        ],
      ),
    );
  }

  Widget _buildWaterConservationCard(AppStateProvider state, bool isBn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.savings_outlined, color: AppColors.iotAzure, size: 22),
              const SizedBox(width: 10),
              Text(
                state.tr('water_saved_metric'),
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${state.waterSavedLiters} Liters',
            style: AppTypography.displayMedium.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.iotAzure,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isBn
                ? 'ঐতিহ্যবাহী প্লাবন সেচের তুলনায় ৩৪% ভূগর্ভস্থ পানি ও ১১৪ ইউনিট বিদ্যুৎ সাশ্রয় হয়েছে।'
                : '34% water conservation and 114 kWh solar electricity saved vs flood irrigation.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
