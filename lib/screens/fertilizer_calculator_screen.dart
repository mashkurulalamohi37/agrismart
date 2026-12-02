import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../providers/app_state.dart';

class FertilizerCalculatorScreen extends StatefulWidget {
  final AppStateProvider state;

  const FertilizerCalculatorScreen({
    super.key,
    required this.state,
  });

  @override
  State<FertilizerCalculatorScreen> createState() => _FertilizerCalculatorScreenState();
}

class _FertilizerCalculatorScreenState extends State<FertilizerCalculatorScreen> {
  final TextEditingController _landController = TextEditingController(text: '1.0');
  String _unit = 'Bigha';
  String _crop = 'Rice';
  String _stage = 'Basal';

  // Calculated doses
  double _urea = 22.0;
  double _tsp = 12.0;
  double _mop = 16.0;
  double _gypsum = 8.0;
  double _zinc = 1.5;

  @override
  void initState() {
    super.initState();
    _recalculate();
  }

  void _recalculate() {
    final land = double.tryParse(_landController.text) ?? 1.0;
    double multiplier = 1.0;

    // Normalize to Bigha (1 Bigha = 33 Decimals, 1 Acre = 3 Bighas approx)
    if (_unit == 'Acre') {
      multiplier = 3.03 * land;
    } else if (_unit == 'Decimal') {
      multiplier = (land / 33.0);
    } else {
      multiplier = land;
    }

    setState(() {
      if (_crop == 'Rice') {
        if (_stage == 'Basal') {
          _urea = 8.0 * multiplier;
          _tsp = 14.0 * multiplier;
          _mop = 10.0 * multiplier;
          _gypsum = 9.0 * multiplier;
          _zinc = 1.5 * multiplier;
        } else if (_stage == 'Tillering') {
          _urea = 14.0 * multiplier;
          _tsp = 0.0;
          _mop = 6.0 * multiplier;
          _gypsum = 0.0;
          _zinc = 0.0;
        } else {
          // Panicle
          _urea = 10.0 * multiplier;
          _tsp = 0.0;
          _mop = 4.0 * multiplier;
          _gypsum = 0.0;
          _zinc = 0.0;
        }
      } else if (_crop == 'Potato') {
        _urea = 35.0 * multiplier;
        _tsp = 28.0 * multiplier;
        _mop = 32.0 * multiplier;
        _gypsum = 14.0 * multiplier;
        _zinc = 2.5 * multiplier;
      } else {
        // Maize
        _urea = 30.0 * multiplier;
        _tsp = 22.0 * multiplier;
        _mop = 20.0 * multiplier;
        _gypsum = 12.0 * multiplier;
        _zinc = 2.0 * multiplier;
      }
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
          state.tr('fertilizer_title'),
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
              state.tr('fertilizer_sub'),
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Land & Crop Config Card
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
                  // Land Input + Unit
                  Text(state.tr('land_size'), style: AppTypography.bodyMedium),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: TextFormField(
                          controller: _landController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(hintText: '1.0'),
                          onChanged: (_) => _recalculate(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 6,
                        child: DropdownButtonFormField<String>(
                          value: _unit,
                          decoration: const InputDecoration(),
                          items: [
                            DropdownMenuItem(value: 'Bigha', child: Text(isBn ? 'বিঘা (৩৩ শতাংশ)' : 'Bigha (33 Dec)')),
                            DropdownMenuItem(value: 'Acre', child: Text(isBn ? 'একর (১০০ শতাংশ)' : 'Acre (100 Dec)')),
                            DropdownMenuItem(value: 'Decimal', child: Text(isBn ? 'শতাংশ / ডেসিমাল' : 'Decimal (Shatak)')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _unit = val);
                              _recalculate();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Target Crop
                  Text(state.tr('crop_type'), style: AppTypography.bodyMedium),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _crop,
                    decoration: const InputDecoration(),
                    items: [
                      DropdownMenuItem(value: 'Rice', child: Text(isBn ? 'উচ্চফলনশীল ধান (ব্রি/বিনা)' : 'High-Yielding Rice (BRRI)')),
                      DropdownMenuItem(value: 'Potato', child: Text(isBn ? 'গোল আলু (ডায়মন্ড/কার্ডিনাল)' : 'Potato (Diamant/Cardinal)')),
                      DropdownMenuItem(value: 'Maize', child: Text(isBn ? 'হাইব্রিড ভুট্টা' : 'Hybrid Maize')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _crop = val);
                        _recalculate();
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  // Growth Stage
                  Text(state.tr('growth_stage'), style: AppTypography.bodyMedium),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _stage,
                    decoration: const InputDecoration(),
                    items: [
                      DropdownMenuItem(value: 'Basal', child: Text(isBn ? 'জমি প্রস্তুতি / তলা সার' : 'Basal / Land Preparation')),
                      DropdownMenuItem(value: 'Tillering', child: Text(isBn ? 'কুশি পর্যায় / ১ম উপরিপ্রয়োগ' : 'Tillering / 1st Top-Dress')),
                      DropdownMenuItem(value: 'Panicle', child: Text(isBn ? 'থোর পর্যায় / ২য় উপরিপ্রয়োগ' : 'Panicle / 2nd Top-Dress')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _stage = val);
                        _recalculate();
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Dose Results Card
            Text(
              state.tr('recommended_doses'),
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            _buildDoseCard(state, isBn),
            const SizedBox(height: 20),

            // Application Timing & Safety Instructions
            _buildGuidelinesCard(isBn),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDoseCard(AppStateProvider state, bool isBn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          _buildFertRow(state.tr('urea'), _urea, AppColors.primaryEmerald, isBn),
          const Divider(height: 16),
          _buildFertRow(state.tr('tsp'), _tsp, AppColors.harvestGold, isBn),
          const Divider(height: 16),
          _buildFertRow(state.tr('mop'), _mop, AppColors.nutrientPurple, isBn),
          const Divider(height: 16),
          _buildFertRow(state.tr('gypsum'), _gypsum, AppColors.iotAzure, isBn),
          const Divider(height: 16),
          _buildFertRow(state.tr('zinc'), _zinc, AppColors.soilBronze, isBn),
        ],
      ),
    );
  }

  Widget _buildFertRow(String name, double amountKg, Color color, bool isBn) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Text(
              name,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
        Text(
          '${amountKg.toStringAsFixed(1)} ${isBn ? 'কেজি' : 'kg'}',
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: amountKg > 0 ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildGuidelinesCard(bool isBn) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryWash,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryMint.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_outline, color: AppColors.primaryEmerald, size: 20),
              const SizedBox(width: 8),
              Text(
                isBn ? 'সারের সঠিক প্রয়োগ নির্দেশিকা' : 'Application & Safety Best Practices',
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.primaryForest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isBn
                ? '• টিএসপি, জিপসাম এবং দস্তা সার জমি তৈরির শেষ চাষের সময় একসাথে মাটিতে মিশিয়ে দিতে হবে।\n• ইউরিয়া সার কখনো একসাথে সব দেবেন না; ৩ কিস্তিতে মাটি নরম ও ভেজা অবস্থায় প্রয়োগ করুন।\n• বৃষ্টির পূর্বাভাস থাকলে ইউরিয়ার উপরিপ্রয়োগ অবশ্যই সাময়িক স্থগিত রাখুন।'
                : '• Apply all TSP, Gypsum, and Zinc as basal dressing during final land tillage.\n• Split Urea into 3 split doses when soil is moist to prevent leaching.\n• Suspend urea application if heavy precipitation is forecast.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              height: 1.5,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
