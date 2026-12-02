import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_widgets.dart';
import '../providers/app_state.dart';

class IoTTelemetryScreen extends StatelessWidget {
  final AppStateProvider state;
  final VoidCallback onOpenIrrigation;

  const IoTTelemetryScreen({
    super.key,
    required this.state,
    required this.onOpenIrrigation,
  });

  @override
  Widget build(BuildContext context) {
    final isBn = state.currentLanguage == 'bn';
    final telemetry = state.telemetry;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(
          state.tr('iot_title'),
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
              state.tr('iot_sub'),
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Multi-Plot Selector Pills
            Row(
              children: [
                Expanded(
                  child: _buildPlotPill(
                    index: 0,
                    title: state.tr('plot_rice'),
                    isSelected: state.activePlotIndex == 0,
                    onTap: () => state.switchPlot(0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildPlotPill(
                    index: 1,
                    title: state.tr('plot_potato'),
                    isSelected: state.activePlotIndex == 1,
                    onTap: () => state.switchPlot(1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Gateway Telemetry Status Chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryMint,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      state.tr('gateway_status'),
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(Icons.sync_rounded, size: 16, color: AppColors.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Live Sensor Gauges Grid
            Row(
              children: [
                Expanded(
                  child: SensorGaugeCard(
                    title: state.tr('moisture'),
                    value: '${telemetry.soilMoisture}',
                    unit: '%',
                    percentage: telemetry.soilMoisture / 100.0,
                    accentColor: AppColors.iotAzure,
                    icon: Icons.water_drop_rounded,
                    statusText: telemetry.isMoistureOptimal
                        ? (isBn ? 'পরিমিত' : 'Optimal')
                        : (isBn ? 'সেচ প্রয়োজন' : 'Low'),
                    isOptimal: telemetry.isMoistureOptimal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SensorGaugeCard(
                    title: state.tr('ph'),
                    value: '${telemetry.soilPh}',
                    unit: 'pH',
                    percentage: telemetry.soilPh / 14.0,
                    accentColor: AppColors.harvestGold,
                    icon: Icons.science_outlined,
                    statusText: telemetry.isPhOptimal
                        ? (isBn ? 'আদর্শ' : 'Neutral')
                        : (isBn ? 'অতিরিক্ত অম্ল' : 'Acidic'),
                    isOptimal: telemetry.isPhOptimal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SensorGaugeCard(
                    title: state.tr('temp'),
                    value: '${telemetry.soilTemp}',
                    unit: '°C',
                    percentage: telemetry.soilTemp / 50.0,
                    accentColor: AppColors.sunlitAmber,
                    icon: Icons.thermostat_rounded,
                    statusText: isBn ? 'স্বাভাবিক' : 'Normal',
                    isOptimal: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SensorGaugeCard(
                    title: state.tr('air_humidity'),
                    value: '${telemetry.humidity}',
                    unit: '%',
                    percentage: telemetry.humidity / 100.0,
                    accentColor: AppColors.primaryEmerald,
                    icon: Icons.cloud_queue_rounded,
                    statusText: isBn ? 'উচ্চ' : 'High',
                    isOptimal: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // N-P-K Soil Nutrients Detailed Card
            _buildNpkCard(telemetry, isBn),
            const SizedBox(height: 20),

            // 24-Hour Trend Dynamics Card
            _buildHistoricalTrendCard(telemetry, isBn),
            const SizedBox(height: 20),

            // Link to Smart Irrigation
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: onOpenIrrigation,
                icon: const Icon(Icons.water_drop_rounded, size: 20),
                label: Text(
                  isBn ? 'বুদ্ধিমান সেচ নিয়ন্ত্রণে যান' : 'Configure Smart Irrigation',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPlotPill({
    required int index,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryForest : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryForest : AppColors.borderStrong,
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: AppTypography.labelSmall.copyWith(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildNpkCard(dynamic telemetry, bool isBn) {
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
                isBn ? 'মাটির প্রধান পুষ্টি উপাদান (এন-পি-কে)' : 'Soil Nutrient Profiling (N-P-K)',
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              StatusBadge.optimal(label: isBn ? 'উর্বর' : 'Fertile'),
            ],
          ),
          const SizedBox(height: 14),
          _buildNutrientRow(
            symbol: 'N',
            name: isBn ? 'নাইট্রোজেন (ইউরিয়া সমৃদ্ধ)' : 'Nitrogen',
            value: '${telemetry.nitrogen} mg/kg',
            percentage: 0.65,
            color: AppColors.primaryEmerald,
          ),
          const SizedBox(height: 12),
          _buildNutrientRow(
            symbol: 'P',
            name: isBn ? 'ফসফরাস (টিএসপি সমৃদ্ধ)' : 'Phosphorus',
            value: '${telemetry.phosphorus} mg/kg',
            percentage: 0.52,
            color: AppColors.harvestGold,
          ),
          const SizedBox(height: 12),
          _buildNutrientRow(
            symbol: 'K',
            name: isBn ? 'পটাশিয়াম (এমওপি সমৃদ্ধ)' : 'Potassium',
            value: '${telemetry.potassium} mg/kg',
            percentage: 0.82,
            color: AppColors.nutrientPurple,
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientRow({
    required String symbol,
    required String name,
    required String value,
    required double percentage,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            symbol,
            style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(name, style: AppTypography.bodyMedium.copyWith(fontSize: 12)),
                  Text(value, style: AppTypography.labelSmall.copyWith(color: AppColors.textPrimary)),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percentage,
                  minHeight: 5,
                  backgroundColor: AppColors.surfaceHover,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistoricalTrendCard(dynamic telemetry, bool isBn) {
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
                state.tr('trend_24h'),
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              Text(
                state.tr('optimal_range'),
                style: AppTypography.labelSmall.copyWith(color: AppColors.primaryEmerald),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Time-series bar simulation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildTrendBar('00:00', 0.52, '52%'),
              _buildTrendBar('04:00', 0.50, '50%'),
              _buildTrendBar('08:00', 0.46, '46%'),
              _buildTrendBar('12:00', 0.38, '38%'),
              _buildTrendBar('16:00', 0.42, '42%'),
              _buildTrendBar('20:00', 0.45, '45%'),
              _buildTrendBar(isBn ? 'এখন' : 'Now', telemetry.soilMoisture / 100.0, '${telemetry.soilMoisture}%', isCurrent: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendBar(String time, double heightFactor, String label, {bool isCurrent = false}) {
    return Column(
      children: [
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            fontSize: 9,
            color: isCurrent ? AppColors.primaryForest : AppColors.textMuted,
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 24,
          height: (heightFactor * 100).clamp(20.0, 100.0),
          decoration: BoxDecoration(
            color: isCurrent ? AppColors.primaryEmerald : AppColors.iotAzure.withOpacity(0.35),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          time,
          style: AppTypography.labelSmall.copyWith(
            fontSize: 9,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
