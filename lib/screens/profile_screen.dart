import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_widgets.dart';
import '../providers/app_state.dart';

class ProfileScreen extends StatelessWidget {
  final AppStateProvider state;

  const ProfileScreen({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final isBn = state.currentLanguage == 'bn';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(
          state.tr('profile_title'),
          style: AppTypography.headlineSmall.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Farmer Identity Card
            _buildFarmerIdentityCard(isBn),
            const SizedBox(height: 20),

            // National Krishi Call Center Hotline Banner
            _buildHotlineCard(context, isBn),
            const SizedBox(height: 20),

            // Registered Plots Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  state.tr('registered_plots'),
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  isBn ? 'মোট ৩টি খণ্ড' : '3 Plots Registered',
                  style: AppTypography.labelSmall.copyWith(color: AppColors.primaryEmerald),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildPlotCard(
              title: isBn ? 'প্লট ০১: উত্তর মাঠ (ধান খেত)' : 'Plot 01: North Field (Rice)',
              size: isBn ? '৩.৫ বিঘা (১১৫ শতাংশ)' : '3.5 Bigha (115 Decimals)',
              crop: isBn ? 'আমন ধান (ব্রি ধান৫১)' : 'Aman Paddy (BRRI dhan51)',
              status: isBn ? 'থোর পর্যায় (৪৮ দিন)' : 'Panicle Stage (Day 48)',
              isOptimal: true,
            ),
            const SizedBox(height: 10),
            _buildPlotCard(
              title: isBn ? 'প্লট ০২: পূর্ব ভেলি (আলুর জমি)' : 'Plot 02: East Furrow (Potato)',
              size: isBn ? '১.২ বিঘা (৪০ শতাংশ)' : '1.2 Bigha (40 Decimals)',
              crop: isBn ? 'গোল আলু (ডায়মন্ড জাত)' : 'Potato (Diamant)',
              status: isBn ? 'জমি তৈরি সম্পন্ন' : 'Basal Prepared',
              isOptimal: true,
            ),
            const SizedBox(height: 10),
            _buildPlotCard(
              title: isBn ? 'প্লট ০৩: দক্ষিণ বাগান (শাকসবজি)' : 'Plot 03: South Orchard (Vegetables)',
              size: isBn ? '০.৮ বিঘা (২৬ শতাংশ)' : '0.8 Bigha (26 Decimals)',
              crop: isBn ? 'বারি সরিষা-১৪ ও সবজি' : 'Mustard & Seasonal Veg',
              status: isBn ? 'ফুল ফোটা পর্যায়' : 'Flowering Stage',
              isOptimal: false,
            ),
            const SizedBox(height: 20),

            // Settings & Preferences
            Text(
              isBn ? 'অ্যাপ সেটিংস ও সংযোগ' : 'App Settings & Sync',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            _buildSettingsCard(context, isBn),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildFarmerIdentityCard(bool isBn) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primaryWash,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryMint.withOpacity(0.4)),
            ),
            child: const Icon(Icons.person_rounded, size: 32, color: AppColors.primaryForest),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      state.tr('farmer_name'),
                      style: AppTypography.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.verified_rounded, size: 16, color: AppColors.primaryEmerald),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  state.tr('farmer_location'),
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  'কৃষক কার্ড আইডি: BD-AGRI-8832',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHotlineCard(BuildContext context, bool isBn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryWash,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryMint.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryForest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.phone_in_talk_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.tr('hotline'),
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.primaryForest,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  state.tr('hotline_sub'),
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isBn ? '১৬১২৩ নম্বরে সংযোগ করা হচ্ছে...' : 'Connecting to 16123...'),
                  backgroundColor: AppColors.primaryForest,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryForest,
              minimumSize: const Size(80, 38),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: Text(
              isBn ? 'কল' : 'Call',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlotCard({
    required String title,
    required String size,
    required String crop,
    required String status,
    required bool isOptimal,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 2),
                Text('$size • $crop', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary, fontSize: 11)),
                const SizedBox(height: 2),
                Text(status, style: AppTypography.labelSmall.copyWith(color: AppColors.primaryEmerald)),
              ],
            ),
          ),
          StatusBadge(
            label: isOptimal ? 'সক্রিয়' : 'নজরদারি',
            backgroundColor: isOptimal ? AppColors.statusOptimalBg : AppColors.statusWarningBg,
            textColor: isOptimal ? AppColors.statusOptimal : AppColors.statusWarning,
            borderColor: isOptimal ? AppColors.statusOptimalBorder : AppColors.statusWarningBorder,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context, bool isBn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                state.tr('language_setting'),
                style: AppTypography.titleMedium.copyWith(fontSize: 14),
              ),
              InkWell(
                onTap: state.toggleLanguage,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryWash,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primaryMint.withOpacity(0.4)),
                  ),
                  child: Text(
                    isBn ? 'বাংলা (Bangla)' : 'English',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.primaryForest,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(state.tr('offline_sync'), style: AppTypography.titleMedium.copyWith(fontSize: 14)),
                  Text(
                    isBn ? '৪৮টি সেন্সর রিডিং সংরক্ষিত • সিঙ্ক সম্পন্ন' : '48 sensor logs synced to server',
                    style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
              const Icon(Icons.cloud_done_rounded, color: AppColors.primaryEmerald, size: 22),
            ],
          ),
        ],
      ),
    );
  }
}
