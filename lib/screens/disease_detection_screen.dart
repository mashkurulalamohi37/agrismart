import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/app_widgets.dart';
import '../models/app_models.dart';
import '../models/sample_data.dart';
import '../providers/app_state.dart';

class DiseaseDetectionScreen extends StatefulWidget {
  final AppStateProvider state;
  final VoidCallback onOpenChat;

  const DiseaseDetectionScreen({
    super.key,
    required this.state,
    required this.onOpenChat,
  });

  @override
  State<DiseaseDetectionScreen> createState() => _DiseaseDetectionScreenState();
}

class _DiseaseDetectionScreenState extends State<DiseaseDetectionScreen> {
  int _activeRemedyTab = 0; // 0: Symptoms, 1: Chemical, 2: Organic, 3: Prevention

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isBn = state.currentLanguage == 'bn';
    final currentDiag = state.currentDiagnosis;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(
          state.tr('disease_scanner_title'),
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
            // Subtitle banner
            Text(
              state.tr('disease_scanner_sub'),
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Camera Viewfinder Box / Scanning View
            _buildCameraViewfinder(state, isBn),
            const SizedBox(height: 20),

            // Diagnostic Test Presets Bar
            Text(
              state.tr('sample_presets'),
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            _buildSamplePresets(state, isBn),
            const SizedBox(height: 20),

            // Result or Loading Area
            if (state.isScanning) ...[
              AppLoadingSpinner(
                message: state.tr('analyzing_leaf'),
                size: 36,
              ),
            ] else if (currentDiag != null) ...[
              _buildDiagnosisCard(currentDiag, isBn),
            ] else ...[
              _buildInstructionsCard(isBn),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraViewfinder(AppStateProvider state, bool isBn) {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderStrong),
        boxShadow: const [
          BoxShadow(
            color: Color(0x15000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background simulation
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.camera_alt_outlined,
                  size: 48,
                  color: Colors.white.withOpacity(0.4),
                ),
                const SizedBox(height: 8),
                Text(
                  isBn ? 'ক্যামেরা ফ্রেমের মাঝে পাতা রাখুন' : 'Align infected leaf in viewfinder',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Viewfinder Target Corners
          Positioned(
            top: 24,
            left: 24,
            child: _buildCorner(top: true, left: true),
          ),
          Positioned(
            top: 24,
            right: 24,
            child: _buildCorner(top: true, left: false),
          ),
          Positioned(
            bottom: 24,
            left: 24,
            child: _buildCorner(top: false, left: true),
          ),
          Positioned(
            bottom: 24,
            right: 24,
            child: _buildCorner(top: false, left: false),
          ),

          // Action Buttons at bottom
          Positioned(
            bottom: 14,
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    // Trigger scan with preset #1 (Rice blast)
                    state.runLeafDiagnosis(SampleDiseases.presets[0]);
                  },
                  icon: const Icon(Icons.camera_rounded, size: 18),
                  label: Text(
                    state.tr('take_photo'),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryEmerald,
                    minimumSize: const Size(140, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    // Trigger scan with preset #2 (Potato late blight)
                    state.runLeafDiagnosis(SampleDiseases.presets[1]);
                  },
                  icon: const Icon(Icons.photo_library_outlined, size: 18, color: Colors.white),
                  label: Text(
                    state.tr('upload_gallery'),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.15),
                    side: const BorderSide(color: Colors.white38),
                    minimumSize: const Size(140, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner({required bool top, required bool left}) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        border: Border(
          top: top ? const BorderSide(color: AppColors.primaryMint, width: 3) : BorderSide.none,
          bottom: !top ? const BorderSide(color: AppColors.primaryMint, width: 3) : BorderSide.none,
          left: left ? const BorderSide(color: AppColors.primaryMint, width: 3) : BorderSide.none,
          right: !left ? const BorderSide(color: AppColors.primaryMint, width: 3) : BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildSamplePresets(AppStateProvider state, bool isBn) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: SampleDiseases.presets.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final sample = SampleDiseases.presets[index];
          final isSelected = state.currentDiagnosis?.id == sample.id;

          return InkWell(
            onTap: () => state.runLeafDiagnosis(sample),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryForest : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primaryForest : AppColors.borderStrong,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.eco_outlined,
                    size: 16,
                    color: isSelected ? Colors.white : AppColors.primaryEmerald,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isBn ? sample.diseaseNameBn.split(' ')[0] : sample.diseaseNameEn.split(' ')[0],
                    style: AppTypography.titleMedium.copyWith(
                      fontSize: 13,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDiagnosisCard(DiseaseDiagnosis diag, bool isBn) {
    final bool isHealthy = diag.severity == SeverityLevel.low;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Crop & Severity
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isBn ? diag.cropNameBn : diag.cropNameEn,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.primaryEmerald,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (diag.severity == SeverityLevel.severe)
                StatusBadge.critical(label: isBn ? 'তীব্র আক্রমণ' : 'Severe')
              else if (diag.severity == SeverityLevel.moderate)
                StatusBadge.warning(label: isBn ? 'মাঝারি' : 'Moderate')
              else
                StatusBadge.optimal(label: isBn ? 'সুস্থ' : 'Healthy'),
            ],
          ),
          const SizedBox(height: 6),

          // Disease Title
          Text(
            isBn ? diag.diseaseNameBn : diag.diseaseNameEn,
            style: AppTypography.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          // Confidence Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primaryWash,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isBn ? 'এআই সনাক্তকরণের নির্ভুলতা' : 'AI Detection Confidence',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryForest,
                    fontSize: 12,
                  ),
                ),
                Text(
                  '${(diag.confidence * 100).toStringAsFixed(1)}%',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryForest,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Remedy Segment Tabs
          Row(
            children: [
              _buildTabButton(0, isBn ? 'লক্ষণ' : 'Symptoms'),
              const SizedBox(width: 6),
              _buildTabButton(1, isBn ? 'রাসায়নিক' : 'Chemical'),
              const SizedBox(width: 6),
              _buildTabButton(2, isBn ? 'জৈব' : 'Organic'),
              const SizedBox(width: 6),
              _buildTabButton(3, isBn ? 'প্রতিরোধ' : 'Prevent'),
            ],
          ),
          const SizedBox(height: 14),

          // Tab Content
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: _buildActiveTabContent(diag, isBn),
          ),
          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.state.clearCurrentDiagnosis,
                  child: Text(
                    isBn ? 'নতুন স্ক্যান' : 'Reset View',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: widget.onOpenChat,
                  icon: const Icon(Icons.support_agent_rounded, size: 18),
                  label: Text(
                    isBn ? 'সহকারীকে জিজ্ঞাসা' : 'Ask Krishi AI',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, String label) {
    final isSelected = _activeRemedyTab == index;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _activeRemedyTab = index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryEmerald : AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primaryEmerald : AppColors.borderDefault,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTabContent(DiseaseDiagnosis diag, bool isBn) {
    if (_activeRemedyTab == 0) {
      final symptoms = isBn ? diag.symptomsBn : diag.symptomsEn;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: symptoms.map((s) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.circle, size: 6, color: AppColors.primaryEmerald),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s,
                    style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary, height: 1.4),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    } else if (_activeRemedyTab == 1) {
      return Text(
        isBn ? diag.chemicalTreatmentBn : diag.chemicalTreatmentEn,
        style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary, height: 1.45),
      );
    } else if (_activeRemedyTab == 2) {
      return Text(
        isBn ? diag.organicTreatmentBn : diag.organicTreatmentEn,
        style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary, height: 1.45),
      );
    } else {
      return Text(
        isBn ? diag.preventionBn : diag.preventionEn,
        style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary, height: 1.45),
      );
    }
  }

  Widget _buildInstructionsCard(bool isBn) {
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
              const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primaryEmerald, size: 20),
              const SizedBox(width: 8),
              Text(
                isBn ? 'সঠিকভাবে রোগ সনাক্তের নির্দেশনা' : 'Photography Best Practices',
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isBn
                ? '১. পাতার আক্রান্ত অংশটি ক্যামেরার কেন্দ্রে ফোকাস করুন।\n২. তীব্র রোদে ছায়া তৈরি করে পরিষ্কার ও অনড় ছবি তুলুন।\n৩. অথবা উপরের নমুনা পাতাগুলো থেকে একটি নির্বাচন করে পরীক্ষা করুন।'
                : '1. Focus camera directly on the lesion center.\n2. Ensure adequate natural daylight without direct flash glare.\n3. Alternatively tap any sample preset above to test the AI model instantly.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
