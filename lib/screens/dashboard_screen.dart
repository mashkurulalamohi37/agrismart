import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_widgets.dart';
import '../providers/app_state.dart';

class DashboardScreen extends StatelessWidget {
  final AppStateProvider state;
  final Function(int) onNavigateTab;
  final Function(String) onOpenScreen;

  const DashboardScreen({
    super.key,
    required this.state,
    required this.onNavigateTab,
    required this.onOpenScreen,
  });

  @override
  Widget build(BuildContext context) {
    final isBn = state.currentLanguage == 'bn';
    final telemetry = state.telemetry;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.tr('greeting'),
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              state.tr('farmer_name'),
              style: AppTypography.headlineSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryForest,
                fontSize: 17,
              ),
            ),
          ],
        ),
        actions: [
          // Language toggle button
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
          IconButton(
            tooltip: 'Agro Alerts',
            icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
            onPressed: () => onOpenScreen('weather'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primaryEmerald,
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 600));
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Weather & Severe Warning Glance
              _buildWeatherGlanceCard(context, isBn),
              const SizedBox(height: 16),

              // Active Farm Summary Card
              _buildActivePlotCard(context, isBn),
              const SizedBox(height: 16),

              // Live IoT Field Telemetry Quick Strip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    state.tr('live_telemetry_glance'),
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  TextButton(
                    onPressed: () => onNavigateTab(2), // IoT tab
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(48, 32),
                    ),
                    child: Text(
                      isBn ? 'বিস্তারিত দেখুন >' : 'View All >',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.primaryEmerald,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildTelemetryGrid(telemetry, isBn),
              const SizedBox(height: 20),

              // High-Priority DAE Alert Banner
              AdvisoryBanner(
                title: isBn ? 'কালবৈশাখী ঝড়ের জরুরি সতর্কতা' : 'Severe Thunderstorm Advisory',
                message: isBn
                    ? 'আগামী ২৪ ঘণ্টায় রংপুর ও দিনাজপুর অঞ্চলে দমকা হাওয়াসহ বৃষ্টির সম্ভাবনা। ইউরিয়া প্রয়োগ বন্ধ রাখুন।'
                    : 'Heavy convective showers expected in Rangpur/Dinajpur in next 24h. Postpone urea top-dressing.',
                icon: Icons.warning_amber_rounded,
                backgroundColor: AppColors.statusWarningBg,
                borderColor: AppColors.statusWarningBorder,
                iconColor: AppColors.statusWarning,
                onTap: () => onOpenScreen('weather'),
              ),
              const SizedBox(height: 20),

              // Core Module Quick Services Grid (6 Clean Cards)
              Text(
                state.tr('quick_actions'),
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 12),
              _buildSoilScanCard(isBn),
              const SizedBox(height: 10),
              _buildServiceGrid(context, isBn),
              const SizedBox(height: 24),

              // Daily Farming Advisory Card
              _buildDailyTipCard(isBn),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherGlanceCard(BuildContext context, bool isBn) {
    return InkWell(
      onTap: () => onOpenScreen('weather'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primaryForest,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x181B5E20),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.thunderstorm_outlined, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '29°C',
                        style: AppTypography.headlineSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.harvestGold,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isBn ? 'ঝড়ের পূর্বাভাস' : 'Storm Alert',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isBn
                        ? 'দিনাজপুর • আর্দ্রতা ৭৮% • বৃষ্টির সম্ভাবনা ৮৫%'
                        : 'Dinajpur • Humidity 78% • Rain 85%',
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildActivePlotCard(BuildContext context, bool isBn) {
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
              Row(
                children: [
                  const Icon(Icons.grass_rounded, size: 20, color: AppColors.primaryEmerald),
                  const SizedBox(width: 8),
                  Text(
                    state.tr('active_crop'),
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              StatusBadge.optimal(label: isBn ? 'সুস্থ' : 'Healthy'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            state.tr('crop_stage'),
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          // Progress to Harvest bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isBn ? 'ফসল পরিপক্বতা চক্র' : 'Crop Maturity Cycle',
                style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
              ),
              Text(
                isBn ? '৪৮ / ১২০ দিন (৪০%)' : 'Day 48 / 120 (40%)',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.primaryForest,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: const LinearProgressIndicator(
              value: 0.40,
              minHeight: 6,
              backgroundColor: AppColors.surfaceHover,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryEmerald),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryGrid(dynamic telemetry, bool isBn) {
    return Row(
      children: [
        Expanded(
          child: _buildTelemetryMiniCard(
            title: isBn ? 'মাটির আর্দ্রতা' : 'Soil Moisture',
            value: '${telemetry.soilMoisture}%',
            icon: Icons.water_drop_rounded,
            color: AppColors.iotAzure,
            status: telemetry.isMoistureOptimal
                ? (isBn ? 'পরিমিত' : 'Optimal')
                : (isBn ? 'কম' : 'Low'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildTelemetryMiniCard(
            title: isBn ? 'মাটির পিএইচ' : 'Soil pH',
            value: '${telemetry.soilPh}',
            icon: Icons.science_outlined,
            color: AppColors.harvestGold,
            status: telemetry.isPhOptimal ? (isBn ? 'সঠিক' : 'Balanced') : (isBn ? 'অম্লীয়' : 'Acidic'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildTelemetryMiniCard(
            title: isBn ? 'তাপমাত্রা' : 'Soil Temp',
            value: '${telemetry.soilTemp}°C',
            icon: Icons.thermostat_rounded,
            color: AppColors.sunlitAmber,
            status: isBn ? 'অনুকূল' : 'Normal',
          ),
        ),
      ],
    );
  }

  Widget _buildTelemetryMiniCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String status,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 10,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            status,
            style: AppTypography.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  /// Featured entry point for the Endoscope Soil Test
  Widget _buildSoilScanCard(bool isBn) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onOpenScreen('soil'),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [AppColors.primaryForest, AppColors.primaryEmerald],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.biotech_outlined, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBn ? 'এন্ডোস্কোপ ক্যামেরায় মাটি পরীক্ষা' : 'Endoscope Soil Test',
                      style: AppTypography.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      isBn
                          ? 'মাটির গঠন, রং, শিকড় ও পোকা — এআই বিশ্লেষণ'
                          : 'Texture, color, roots & pests — AI analysis',
                      style: AppTypography.labelSmall.copyWith(
                        color: Colors.white.withOpacity(0.85),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.harvestGold,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isBn ? 'নতুন' : 'NEW',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceGrid(BuildContext context, bool isBn) {
    final services = [
      {
        'id': 'disease',
        'title': isBn ? 'এআই রোগ নির্ণয়' : 'AI Disease Scan',
        'desc': isBn ? 'পাতার ছবি বিশ্লেষণ' : 'Vision Diagnostics',
        'icon': Icons.center_focus_strong_rounded,
        'color': AppColors.primaryEmerald,
      },
      {
        'id': 'irrigation',
        'title': isBn ? 'বুদ্ধিমান সেচ' : 'Smart Irrigation',
        'desc': isBn ? 'স্বয়ংক্রিয় মোটর কন্ট্রোল' : 'Water Automation',
        'icon': Icons.water_drop_rounded,
        'color': AppColors.iotAzure,
      },
      {
        'id': 'advisor',
        'title': isBn ? 'ফসল ও ফলন' : 'Crop & Yield',
        'desc': isBn ? 'মাটি উপযোগী ফসল' : 'Suitability Ranking',
        'icon': Icons.insights_rounded,
        'color': AppColors.sunlitAmber,
      },
      {
        'id': 'fertilizer',
        'title': isBn ? 'সার ক্যালকুলেটর' : 'Fertilizer Calc',
        'desc': isBn ? 'পরিমিত পুষ্টি ডোজ' : 'Precision Nutrients',
        'icon': Icons.calculate_outlined,
        'color': AppColors.soilBronze,
      },
      {
        'id': 'weather',
        'title': isBn ? 'আবহাওয়া বার্তা' : 'Agro Weather',
        'desc': isBn ? '৭ দিনের পূর্বাভাস' : '7-Day DAE Forecast',
        'icon': Icons.wb_sunny_outlined,
        'color': AppColors.harvestGold,
      },
      {
        'id': 'marketplace',
        'title': isBn ? 'ডিজিটাল কৃষি বাজার' : 'Krishi Market',
        'desc': isBn ? 'সরকারি পাইকারি দর' : 'Wholesale Trade',
        'icon': Icons.storefront_rounded,
        'color': AppColors.primaryForest,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.55,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final item = services[index];
        final color = item['color'] as Color;

        return InkWell(
          onTap: () {
            final id = item['id'] as String;
            if (id == 'disease') {
              onNavigateTab(1);
            } else if (id == 'irrigation') {
              onOpenScreen('irrigation');
            } else if (id == 'advisor') {
              onOpenScreen('advisor');
            } else if (id == 'fertilizer') {
              onOpenScreen('fertilizer');
            } else if (id == 'weather') {
              onOpenScreen('weather');
            } else if (id == 'marketplace') {
              onNavigateTab(3);
            }
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderDefault),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x04000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(item['icon'] as IconData, size: 18, color: color),
                ),
                const SizedBox(height: 8),
                Text(
                  item['title'] as String,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  item['desc'] as String,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDailyTipCard(bool isBn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceHover,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline_rounded, color: AppColors.harvestGold, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBn ? 'আজকের কৃষি পরামর্শ' : 'Daily Agronomic Tip',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isBn
                      ? 'আমন ধানের শীষ বের হওয়ার সময়ে জমিতে সর্বদা ২-৩ ইঞ্চি পানি ধরে রাখুন। এ সময় জমির পানি শুকিয়ে গেলে ধানের ফলন উল্লেখযোগ্যভাবে কমে যেতে পারে।'
                      : 'Maintain 2-3 inches of standing water during panicle emergence in Aman paddy. Moisture stress now directly reduces grain filling.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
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
