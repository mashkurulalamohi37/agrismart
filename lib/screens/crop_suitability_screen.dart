import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_widgets.dart';
import '../models/app_models.dart';
import '../models/crop_advisor_data.dart';
import '../providers/app_state.dart';

class CropSuitabilityScreen extends StatefulWidget {
  final AppStateProvider state;

  const CropSuitabilityScreen({
    super.key,
    required this.state,
  });

  @override
  State<CropSuitabilityScreen> createState() => _CropSuitabilityScreenState();
}

class _CropSuitabilityScreenState extends State<CropSuitabilityScreen> {
  String _selectedDistrict = 'Dinajpur';
  String _selectedSoil = 'Sandy Loam';
  String _selectedSeason = 'Rabi';
  bool _isComputing = false;
  List<CropRecommendation> _results = [];

  @override
  void initState() {
    super.initState();
    _results = SampleCropAdvisor.recommendations;
  }

  void _runComputation() async {
    setState(() => _isComputing = true);
    await Future.delayed(const Duration(milliseconds: 900));
    setState(() {
      _isComputing = false;
      _results = SampleCropAdvisor.recommendations;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isBn = state.currentLanguage == 'bn';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(
          state.tr('suitability_title'),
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
              state.tr('suitability_sub'),
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Parameters Input Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isBn ? 'কৃষি জমি ও পরিবেশগত তথ্য' : 'Field Agro-Ecological Parameters',
                    style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 14),

                  // District Dropdown
                  Text(state.tr('select_district'), style: AppTypography.bodyMedium),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedDistrict,
                    decoration: const InputDecoration(),
                    items: [
                      DropdownMenuItem(value: 'Dinajpur', child: Text(isBn ? 'দিনাজপুর (বরেন্দ্র অঞ্চল)' : 'Dinajpur (Barind Tract)')),
                      DropdownMenuItem(value: 'Rangpur', child: Text(isBn ? 'রংপুর (তিস্তা অববাহিকা)' : 'Rangpur (Tista Floodplain)')),
                      DropdownMenuItem(value: 'Bogura', child: Text(isBn ? 'বগুড়া (করতোয়া সমভূমি)' : 'Bogura (Karatoya Alluvium)')),
                      DropdownMenuItem(value: 'Rajshahi', child: Text(isBn ? 'রাজশাহী (উচ্চ বরেন্দ্র)' : 'Rajshahi (High Barind)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedDistrict = val);
                    },
                  ),
                  const SizedBox(height: 14),

                  // Soil Texture Dropdown
                  Text(state.tr('select_soil'), style: AppTypography.bodyMedium),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedSoil,
                    decoration: const InputDecoration(),
                    items: [
                      DropdownMenuItem(value: 'Sandy Loam', child: Text(isBn ? 'বেলে দোআঁশ (pH ৫.৮ - ৬.৫)' : 'Sandy Loam (pH 5.8 - 6.5)')),
                      DropdownMenuItem(value: 'Clay Loam', child: Text(isBn ? 'পলি দোআঁশ (pH ৬.২ - ৭.০)' : 'Clay Loam (pH 6.2 - 7.0)')),
                      DropdownMenuItem(value: 'Alluvial', child: Text(isBn ? 'পলি মাটি (উর্বর পলি)' : 'Alluvial Silt (High OM)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedSoil = val);
                    },
                  ),
                  const SizedBox(height: 14),

                  // Season Dropdown
                  Text(state.tr('select_season'), style: AppTypography.bodyMedium),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedSeason,
                    decoration: const InputDecoration(),
                    items: [
                      DropdownMenuItem(value: 'Rabi', child: Text(isBn ? 'রবি মৌসুম (শীতকালীন / আলু, গম, সরিষা)' : 'Rabi Season (Winter / Potato, Wheat)')),
                      DropdownMenuItem(value: 'Kharif-1', child: Text(isBn ? 'খরিফ-১ (গ্রীষ্মকালীন / পাট, ভুট্টা, আউশ)' : 'Kharif-1 (Summer / Jute, Aus)')),
                      DropdownMenuItem(value: 'Kharif-2', child: Text(isBn ? 'খরিফ-২ (বর্ষাকালীন / আমন ধান)' : 'Kharif-2 (Monsoon / Aman Paddy)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedSeason = val);
                    },
                  ),
                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isComputing ? null : _runComputation,
                      icon: const Icon(Icons.psychology_outlined, size: 20),
                      label: Text(
                        state.tr('calculate_advisor'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Results Section
            Text(
              state.tr('top_recommendations'),
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),

            if (_isComputing) ...[
              AppLoadingSpinner(
                message: isBn ? 'মেশিন লার্নিং মডেল দ্বারা ফসল মূল্যায়ন করা হচ্ছে...' : 'Computing crop suitability scores...',
              ),
            ] else ...[
              ..._results.map((crop) => _buildCropCard(crop, isBn)),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCropCard(CropRecommendation crop, bool isBn) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04000000),
            blurRadius: 6,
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
              Expanded(
                child: Text(
                  isBn ? crop.cropNameBn : crop.cropNameEn,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              StatusBadge.optimal(
                label: '${crop.suitabilityPercentage}% ${isBn ? 'উপযুক্ত' : 'Match'}',
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isBn ? crop.soilCompatibilityBn : crop.soilCompatibilityEn,
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 14),

          // Yield and Profit Metrics Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.tr('yield_maund'),
                        style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted, fontSize: 10),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${crop.expectedYieldMaund} ${isBn ? 'মণ/একর' : 'Maund/Ac'}',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 28, color: AppColors.borderDefault),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.tr('net_profit'),
                        style: AppTypography.labelSmall.copyWith(color: AppColors.textMuted, fontSize: 10),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '৳${crop.netProfitTk.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: AppColors.primaryForest,
                        ),
                      ),
                    ],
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
