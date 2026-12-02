import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_widgets.dart';
import '../models/weather_data.dart';
import '../models/app_models.dart';
import '../providers/app_state.dart';

class WeatherScreen extends StatelessWidget {
  final AppStateProvider state;

  const WeatherScreen({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final isBn = state.currentLanguage == 'bn';
    final forecast = SampleWeather.forecast;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(
          state.tr('weather_title'),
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
              state.tr('weather_sub'),
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Today's Hero Weather Card
            _buildTodayHeroCard(isBn),
            const SizedBox(height: 18),

            // DAE Severe Agro-Alert Bulletin
            AdvisoryBanner(
              title: isBn ? 'ডিএই (DAE) কালবৈশাখী ঝড় ও শিলাবৃষ্টির সতর্কতা' : 'DAE Flash Flood & Thunderstorm Warning',
              message: isBn
                  ? 'রংপুর ও রাজশাহী বিভাগে ৮০% পরিপক্ব আমন বা বোরো ধান অবিলম্বে কেটে ফেলুন। শাকসবজির জমিতে পানি নিষ্কাশন নালা উন্মুক্ত রাখুন।'
                  : 'Harvest 80% matured paddy immediately in Rangpur/Rajshahi divisions. Clear all drainage canals.',
              icon: Icons.warning_amber_rounded,
              backgroundColor: AppColors.statusCriticalBg,
              borderColor: AppColors.statusCriticalBorder,
              iconColor: AppColors.statusCritical,
            ),
            const SizedBox(height: 20),

            // 7-Day Forecast Heading
            Text(
              isBn ? '৭ দিনের বিস্তারিত কৃষি পূর্বাভাস' : '7-Day Agricultural Forecast',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),

            // Forecast List
            ...forecast.map((item) => _buildForecastDayCard(item, isBn)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayHeroCard(bool isBn) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryForest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x181B5E20),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isBn ? 'দিনাজপুর সদর, রংপুর' : 'Dinajpur Sadar, Rangpur',
                    style: AppTypography.titleMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isBn ? 'আজকের আবহাওয়া' : 'Today\'s Weather',
                    style: AppTypography.labelSmall.copyWith(color: Colors.white70),
                  ),
                ],
              ),
              const Icon(Icons.wb_cloudy_rounded, color: Colors.white, size: 36),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '29°',
                style: AppTypography.displayLarge.copyWith(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isBn ? 'আংশিক মেঘলা • সর্বোচ্চ ৩১° / সর্বনিম্ন ২০°' : 'Partly Cloudy • H: 31° / L: 20°',
                style: AppTypography.bodyMedium.copyWith(color: Colors.white.withOpacity(0.9)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildHeroMetric(Icons.water_drop_outlined, isBn ? 'বৃষ্টি' : 'Rain', '25%'),
                _buildHeroMetric(Icons.air_rounded, isBn ? 'বাতাস' : 'Wind', '14 km/h'),
                _buildHeroMetric(Icons.water_outlined, isBn ? 'আর্দ্রতা' : 'Humidity', '78%'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroMetric(IconData icon, String label, String val) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.white),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
            Text(
              val,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildForecastDayCard(WeatherForecast item, bool isBn) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isBn ? item.dayBn : item.dayEn,
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              Row(
                children: [
                  Icon(
                    item.rainProbability > 50 ? Icons.thunderstorm_outlined : Icons.wb_sunny_outlined,
                    size: 18,
                    color: item.rainProbability > 50 ? AppColors.statusCritical : AppColors.harvestGold,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${item.tempMax}° / ${item.tempMin}°',
                    style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                isBn ? item.conditionBn : item.conditionEn,
                style: AppTypography.bodyMedium.copyWith(
                  color: item.rainProbability > 50 ? AppColors.statusCritical : AppColors.textSecondary,
                  fontWeight: item.rainProbability > 50 ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                '${isBn ? 'বৃষ্টির সম্ভাবনা' : 'Rain'}: ${item.rainProbability}%',
                style: AppTypography.labelSmall.copyWith(
                  color: item.rainProbability > 50 ? AppColors.statusCritical : AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 14, color: AppColors.primaryEmerald),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isBn ? item.advisoryBn : item.advisoryEn,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
