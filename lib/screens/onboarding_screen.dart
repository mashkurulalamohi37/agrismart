import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../providers/app_state.dart';

class OnboardingScreen extends StatelessWidget {
  final AppStateProvider state;
  final VoidCallback onGetStarted;

  const OnboardingScreen({
    super.key,
    required this.state,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    final isBn = state.currentLanguage == 'bn';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Language Switcher Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryEmerald.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.eco_rounded,
                          color: AppColors.primaryEmerald,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'AgriSmart-BD',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryForest,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: state.toggleLanguage,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.borderStrong),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.language_rounded, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            isBn ? 'English' : 'বাংলা',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.primaryForest,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),

              // Brand Hero Illustration / Badges
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.primaryWash,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.primaryMint.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.primaryEmerald,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x2016A34A),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.agriculture_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      isBn
                          ? 'স্মার্ট কৃষি ও আধুনিক কৃষক সেবা'
                          : 'Precision Agriculture for Bangladesh',
                      textAlign: TextAlign.center,
                      style: AppTypography.displayMedium.copyWith(
                        color: AppColors.primaryForest,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isBn
                          ? 'এআই রোগ নির্ণয়, স্বয়ংক্রিয় সেচ নিয়ন্ত্রণ, সার হিসাব এবং সরাসরি বাজার দর—সবকিছু এক অ্যাপে।'
                          : 'AI crop disease scanning, IoT automated irrigation, soil nutrient planning, and real-time market prices.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Feature Highlights List
              _buildFeatureRow(
                icon: Icons.camera_alt_outlined,
                title: isBn ? 'এআই রোগ ও বালাই সনাক্তকরণ' : 'Computer Vision Disease Doctor',
                desc: isBn ? 'পাতার ছবি তুলে কয়েক সেকেন্ডে সমাধান জানুন' : 'Instant diagnostics with chemical & organic cures',
              ),
              const SizedBox(height: 14),
              _buildFeatureRow(
                icon: Icons.water_drop_outlined,
                title: isBn ? 'আইওটি স্মার্ট সেচ ব্যবস্থাপনা' : 'IoT Soil & Automated Irrigation',
                desc: isBn ? 'মাটির আর্দ্রতা মেপে পানির অপচয় ৩৪% পর্যন্ত কমান' : 'Live sensor telemetry and automated pump triggers',
              ),
              const SizedBox(height: 14),
              _buildFeatureRow(
                icon: Icons.storefront_outlined,
                title: isBn ? 'ডিজিটাল কৃষি বাজার ও আবহাওয়া' : 'Digital Marketplace & DAE Bulletins',
                desc: isBn ? 'সরকারি পাইকারি বাজার দর ও ৭ দিনের পূর্বাভাস' : 'Official wholesale rates and hyperlocal alerts',
              ),

              const Spacer(),

              // Primary Action CTA
              SizedBox(
                width: double.infinity,
                height: 52, // 48dp+ accessibility compliant
                child: ElevatedButton(
                  onPressed: onGetStarted,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryForest,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isBn ? 'খামার পরিচালনা শুরু করুন' : 'Enter Smart Farm Hub',
                        style: AppTypography.titleMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  isBn ? 'গণপ্রজাতন্ত্রী বাংলাদেশ সরকারের কৃষি সম্প্রসারণের সহযোগী' : 'Aligned with Bangladesh Ministry of Agriculture',
                  style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureRow({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: Icon(icon, size: 22, color: AppColors.primaryEmerald),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Text(
                desc,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
