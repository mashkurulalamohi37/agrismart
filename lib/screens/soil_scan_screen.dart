import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../providers/app_state.dart';
import '../widgets/app_widgets.dart';
import 'fertilizer_calculator_screen.dart';

/// Endoscope Soil Test
/// A USB / Wi-Fi endoscope (inspection) camera is pushed into the soil.
/// The captured frame is analysed for texture, colour (organic matter),
/// moisture, roots, pests and compaction, then linked to a fertilizer plan.
class SoilScanScreen extends StatefulWidget {
  final AppStateProvider state;

  const SoilScanScreen({super.key, required this.state});

  @override
  State<SoilScanScreen> createState() => _SoilScanScreenState();
}

enum _Level { ok, warn, critical, neutral }

class SoilScanResult {
  final String plotBn, plotEn, typeBn, typeEn;
  final double confidence;
  final int sand, silt, clay;
  final String moisture, moistureBn, moistureEn;
  final _Level moistureLevel;
  final Color swatch;
  final String organicMatter, colourBn, colourEn;
  final String rootsBn, rootsEn, rootsDetailBn, rootsDetailEn;
  final _Level rootsLevel;
  final String compactionBn, compactionEn, compactionDetailBn, compactionDetailEn;
  final _Level compactionLevel;
  final String fertTitleBn, fertTitleEn;
  final List<MapEntry<String, String>> fertilizer; // value 'Hold' = postpone
  final String fertNoteBn, fertNoteEn;
  // Painter hints
  final List<Color> grains;
  final double grainSize;
  final int roots, larvae;
  final bool mottles;

  const SoilScanResult({
    required this.plotBn,
    required this.plotEn,
    required this.typeBn,
    required this.typeEn,
    required this.confidence,
    required this.sand,
    required this.silt,
    required this.clay,
    required this.moisture,
    required this.moistureBn,
    required this.moistureEn,
    required this.moistureLevel,
    required this.swatch,
    required this.organicMatter,
    required this.colourBn,
    required this.colourEn,
    required this.rootsBn,
    required this.rootsEn,
    required this.rootsDetailBn,
    required this.rootsDetailEn,
    required this.rootsLevel,
    required this.compactionBn,
    required this.compactionEn,
    required this.compactionDetailBn,
    required this.compactionDetailEn,
    required this.compactionLevel,
    required this.fertTitleBn,
    required this.fertTitleEn,
    required this.fertilizer,
    required this.fertNoteBn,
    required this.fertNoteEn,
    required this.grains,
    required this.grainSize,
    required this.roots,
    required this.larvae,
    required this.mottles,
  });
}

/// Demo samples — replace with the on-device / cloud model output.
const Map<String, SoilScanResult> soilSamples = {
  'rice': SoilScanResult(
    plotBn: 'ধানক্ষেত • দিনাজপুর',
    plotEn: 'Rice field • Dinajpur',
    typeBn: 'এঁটেল দোআঁশ মাটি',
    typeEn: 'Clay Loam',
    confidence: 93.1,
    sand: 32, silt: 38, clay: 30,
    moisture: '38%',
    moistureBn: 'পরিমিত — সেচের দরকার নেই',
    moistureEn: 'Optimal — no irrigation needed',
    moistureLevel: _Level.ok,
    swatch: Color(0xFF5B4636),
    organicMatter: '1.6%',
    colourBn: 'গাঢ় ধূসর-বাদামি (10YR 4/2) • জৈব পদার্থ কম',
    colourEn: 'Dark greyish brown (10YR 4/2) • Low OM',
    rootsBn: 'সুস্থ', rootsEn: 'Healthy',
    rootsDetailBn: 'প্রতি ফ্রেমে ১৪টি সাদা শিকড় • পোকা নেই',
    rootsDetailEn: '14 white roots per frame • No pests',
    rootsLevel: _Level.ok,
    compactionBn: '২২ সেমি', compactionEn: 'At 22 cm',
    compactionDetailBn: 'চাষের নিচে হালকা শক্ত স্তর',
    compactionDetailEn: 'Mild plow pan below tillage',
    compactionLevel: _Level.neutral,
    fertTitleBn: 'আমন ধানের জন্য প্রস্তাবিত সার (প্রতি বিঘা)',
    fertTitleEn: 'Recommended for Aman rice (per bigha)',
    fertilizer: [
      MapEntry('Urea', '8 kg'), MapEntry('TSP', '14 kg'), MapEntry('MoP', '10 kg'),
      MapEntry('Gypsum', '9 kg'), MapEntry('Zinc', '1.5 kg'), MapEntry('Compost', '270 kg'),
    ],
    fertNoteBn: 'জৈব পদার্থ কম, তাই জৈব সার যোগ করা হয়েছে। চূড়ান্ত মাত্রার জন্য স্থানীয় কৃষি অফিসের মাটি পরীক্ষার সাথে মিলিয়ে নিন।',
    fertNoteEn: 'Compost added because organic matter is low. Confirm final doses with a lab soil test from your local DAE office.',
    grains: [Color(0xFF5C4836), Color(0xFF4A3A2C), Color(0xFF6E5842), Color(0xFF3C2F24)],
    grainSize: 1.0, roots: 14, larvae: 0, mottles: false,
  ),
  'potato': SoilScanResult(
    plotBn: 'আলুক্ষেত • বগুড়া',
    plotEn: 'Potato plot • Bogura',
    typeBn: 'বেলে দোআঁশ মাটি',
    typeEn: 'Sandy Loam',
    confidence: 91.4,
    sand: 62, silt: 26, clay: 12,
    moisture: '19%',
    moistureBn: 'কম — ২৪ ঘণ্টার মধ্যে সেচ দিন',
    moistureEn: 'Low — irrigate within 24 h',
    moistureLevel: _Level.warn,
    swatch: Color(0xFF8A6A4A),
    organicMatter: '0.9%',
    colourBn: 'বাদামি (10YR 5/3) • জৈব পদার্থ খুব কম',
    colourEn: 'Brown (10YR 5/3) • Very low OM',
    rootsBn: '৩টি কাটুই পোকা', rootsEn: '3 cutworm larvae',
    rootsDetailBn: 'শিকড় মাঝারি • পোকা দমন প্রয়োজন',
    rootsDetailEn: 'Moderate roots • Pest control needed',
    rootsLevel: _Level.warn,
    compactionBn: 'নেই', compactionEn: 'None',
    compactionDetailBn: '৩০ সেমি পর্যন্ত মাটি নরম',
    compactionDetailEn: 'Loose soil down to 30 cm',
    compactionLevel: _Level.ok,
    fertTitleBn: 'আলুর জন্য প্রস্তাবিত সার (প্রতি বিঘা)',
    fertTitleEn: 'Recommended for potato (per bigha)',
    fertilizer: [
      MapEntry('Urea', '35 kg'), MapEntry('TSP', '28 kg'), MapEntry('MoP', '32 kg'),
      MapEntry('Gypsum', '14 kg'), MapEntry('Zinc', '2.5 kg'), MapEntry('Compost', '400 kg'),
    ],
    fertNoteBn: 'বেলে মাটিতে পুষ্টি দ্রুত চুইয়ে যায় — ইউরিয়া দুই কিস্তিতে দিন। কাটুই পোকার জন্য এআই সহকারীর পরামর্শ নিন।',
    fertNoteEn: 'Sandy soil leaches fast — split urea into two doses. Ask Krishi AI for cutworm control.',
    grains: [Color(0xFF967656), Color(0xFF806448), Color(0xFFAA8A68), Color(0xFF6C543C)],
    grainSize: 1.6, roots: 7, larvae: 3, mottles: false,
  ),
  'hardpan': SoilScanResult(
    plotBn: 'সমস্যাযুক্ত প্লট • রংপুর',
    plotEn: 'Problem plot • Rangpur',
    typeBn: 'পলি এঁটেল মাটি',
    typeEn: 'Silty Clay',
    confidence: 88.7,
    sand: 12, silt: 44, clay: 44,
    moisture: '52%',
    moistureBn: 'জলাবদ্ধ — নিষ্কাশন দরকার',
    moistureEn: 'Waterlogged — improve drainage',
    moistureLevel: _Level.warn,
    swatch: Color(0xFF4A4A44),
    organicMatter: '2.1%',
    colourBn: 'গাঢ় ধূসর, মরিচা দাগ (2.5Y 4/1) • নিষ্কাশন দুর্বল',
    colourEn: 'Dark grey with rust mottles (2.5Y 4/1) • Poor drainage',
    rootsBn: 'দুর্বল', rootsEn: 'Weak',
    rootsDetailBn: 'অগভীর, বাদামি ডগার শিকড়',
    rootsDetailEn: 'Shallow roots with brown tips',
    rootsLevel: _Level.critical,
    compactionBn: '১২ সেমি', compactionEn: 'At 12 cm',
    compactionDetailBn: 'শক্ত স্তর — গভীর চাষ দিন',
    compactionDetailEn: 'Hardpan — deep-plow before sowing',
    compactionLevel: _Level.critical,
    fertTitleBn: 'মাটি সংশোধন (প্রতি বিঘা)',
    fertTitleEn: 'Soil amendment (per bigha)',
    fertilizer: [
      MapEntry('Gypsum', '20 kg'), MapEntry('Compost', '300 kg'), MapEntry('Urea', 'Hold'),
    ],
    fertNoteBn: 'জলাবদ্ধ মাটিতে ইউরিয়া নষ্ট হয় — নিষ্কাশন ও গভীর চাষের পর সার দিন।',
    fertNoteEn: 'Urea is lost in waterlogged soil — fertilize only after drainage and deep plowing.',
    grains: [Color(0xFF4E4E48), Color(0xFF40403C), Color(0xFF605E56), Color(0xFF363632)],
    grainSize: 0.9, roots: 4, larvae: 0, mottles: true,
  ),
};

class _SoilScanScreenState extends State<SoilScanScreen> {
  String _sample = 'rice';
  int _depthCm = 15;
  bool _isAnalyzing = false;

  static const _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

  String _num(String s, bool isBn) {
    if (!isBn) return s;
    return s.replaceAllMapped(RegExp(r'[0-9]'), (m) => _bnDigits[int.parse(m[0]!)]);
  }

  Color _levelColor(_Level l) {
    switch (l) {
      case _Level.ok:
        return AppColors.statusOptimal;
      case _Level.warn:
        return AppColors.statusWarning;
      case _Level.critical:
        return AppColors.statusCritical;
      case _Level.neutral:
        return AppColors.textPrimary;
    }
  }

  Future<void> _analyze([String? sample]) async {
    if (_isAnalyzing) return;
    setState(() {
      if (sample != null) _sample = sample;
      _isAnalyzing = true;
    });
    // Simulated inference latency (endoscope frame → texture/colour model)
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    setState(() => _isAnalyzing = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final isBn = widget.state.currentLanguage == 'bn';
        final r = soilSamples[_sample]!;
        String t(String bn, String en) => isBn ? bn : en;

        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t('এন্ডোস্কোপ মাটি পরীক্ষা', 'Endoscope Soil Test'),
                    style: AppTypography.headlineSmall.copyWith(fontWeight: FontWeight.w700)),
                Text(t('ক্যামেরা মাটির ভেতরে ঢুকিয়ে স্ক্যান করুন', 'Insert the camera into the soil and scan'),
                    style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w400)),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              _buildViewfinder(r, isBn, t),
              const SizedBox(height: 10),
              _buildDepthSelector(isBn),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isAnalyzing ? null : () => _analyze(),
                  icon: _isAnalyzing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                        )
                      : const Icon(Icons.center_focus_strong_rounded, size: 20),
                  label: Text(_isAnalyzing ? t('বিশ্লেষণ চলছে...', 'Analyzing...') : t('ছবি তুলুন ও বিশ্লেষণ করুন', 'Capture & Analyze')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryEmerald,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primaryEmerald.withOpacity(0.7),
                    disabledForegroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(t('নমুনা মাটি (ডেমো)', 'Sample plots (demo)'),
                  style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 8),
              _buildSampleChips(isBn, t),
              const SizedBox(height: 14),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: _isAnalyzing ? 0.45 : 1,
                child: _buildResultCard(context, r, isBn, t),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildViewfinder(SoilScanResult r, bool isBn, String Function(String, String) t) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 232,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: EndoscopeSoilPainter(
                  result: r,
                  seed: _sample.hashCode ^ _depthCm,
                  rootLabel: t('শিকড়', 'Root'),
                  pestLabel: t('কাটুই পোকা', 'Cutworm'),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              top: 10,
              child: Row(
                children: [
                  _hudPill(Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppColors.primaryMint, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    Text(t('এন্ডোস্কোপ সংযুক্ত', 'Endoscope connected'), style: _hudText),
                  ])),
                  const Spacer(),
                  _hudPill(Text('1080p • LED 60%', style: _hudText)),
                ],
              ),
            ),
            Positioned(
              left: 12,
              bottom: 10,
              child: Text('${t('গভীরতা', 'Depth')} ${_num('$_depthCm', isBn)} cm • ${t('লাইভ', 'Live')}', style: _hudText),
            ),
            // Depth rail
            Positioned(
              right: 12,
              top: 44,
              bottom: 34,
              child: LayoutBuilder(builder: (context, c) {
                return Stack(children: [
                  Container(width: 3, height: c.maxHeight, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    width: 3,
                    height: c.maxHeight * _depthCm / 30,
                    decoration: BoxDecoration(color: AppColors.primaryMint, borderRadius: BorderRadius.circular(2)),
                  ),
                ]);
              }),
            ),
            if (_isAnalyzing)
              Positioned.fill(
                child: Container(
                  color: const Color(0xB80B1120),
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.primaryMint),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        t('মাটির দানা ও রং কম্পিউটার ভিশনে বিশ্লেষণ করা হচ্ছে...', 'Analyzing soil grain and color with computer vision...'),
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMedium.copyWith(color: const Color(0xFFE2E8F0)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static const _hudText = TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFFE2E8F0));

  Widget _hudPill(Widget child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: const Color(0xB30F172A), borderRadius: BorderRadius.circular(999)),
        child: child,
      );

  Widget _buildDepthSelector(bool isBn) {
    return Row(
      children: [5, 15, 30].map((cm) {
        final active = cm == _depthCm;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: cm == 30 ? 0 : 8),
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () => setState(() => _depthCm = cm),
                style: OutlinedButton.styleFrom(
                  backgroundColor: active ? AppColors.primaryWash : AppColors.surface,
                  foregroundColor: active ? AppColors.primaryForest : AppColors.textSecondary,
                  side: BorderSide(color: active ? AppColors.statusOptimalBorder : AppColors.borderStrong),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('${_num('$cm', isBn)} cm', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSampleChips(bool isBn, String Function(String, String) t) {
    final chips = {
      'rice': t('ধানক্ষেত (দিনাজপুর)', 'Rice field (Dinajpur)'),
      'potato': t('আলুক্ষেত (বগুড়া)', 'Potato plot (Bogura)'),
      'hardpan': t('সমস্যাযুক্ত প্লট', 'Problem plot'),
    };
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: chips.entries.map((e) {
          final active = e.key == _sample;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              selected: active,
              onSelected: _isAnalyzing ? null : (_) => _analyze(e.key),
              avatar: Icon(Icons.landscape_outlined, size: 16, color: active ? Colors.white : AppColors.soilBronze),
              label: Text(e.value),
              showCheckmark: false,
              selectedColor: AppColors.primaryForest,
              backgroundColor: AppColors.surface,
              labelStyle: TextStyle(color: active ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 12),
              side: BorderSide(color: active ? AppColors.primaryForest : AppColors.borderDefault),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              materialTapTargetSize: MaterialTapTargetSize.padded,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildResultCard(BuildContext context, SoilScanResult r, bool isBn, String Function(String, String) t) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${t(r.plotBn, r.plotEn)} • ${_num('$_depthCm', isBn)} cm',
                    style: AppTypography.labelSmall.copyWith(color: AppColors.soilBronze, fontWeight: FontWeight.w700)),
              ),
              StatusBadge(
                label: '${t('এআই নির্ভুলতা', 'AI confidence')} ${_num(r.confidence.toStringAsFixed(1), isBn)}%',
                backgroundColor: AppColors.statusOptimalBg,
                textColor: AppColors.statusOptimal,
                borderColor: AppColors.statusOptimalBorder,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(t(r.typeBn, r.typeEn), style: AppTypography.headlineSmall.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 10,
              child: Row(children: [
                Expanded(flex: r.sand, child: Container(color: AppColors.harvestGold)),
                Expanded(flex: r.silt, child: Container(color: AppColors.soilBronze)),
                Expanded(flex: r.clay, child: Container(color: AppColors.textSecondary)),
              ]),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(spacing: 12, children: [
            _legend(AppColors.harvestGold, '${t('বালি', 'Sand')} ${_num('${r.sand}', isBn)}%'),
            _legend(AppColors.soilBronze, '${t('পলি', 'Silt')} ${_num('${r.silt}', isBn)}%'),
            _legend(AppColors.textSecondary, '${t('কাদা', 'Clay')} ${_num('${r.clay}', isBn)}%'),
          ]),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.35,
            children: [
              _tile(Icons.water_drop_outlined, AppColors.iotAzure, t('আর্দ্রতা', 'Moisture'),
                  Text(_num(r.moisture, isBn), style: _tileValue.copyWith(color: _levelColor(r.moistureLevel))), t(r.moistureBn, r.moistureEn)),
              _tile(Icons.palette_outlined, AppColors.soilBronze, t('রং ও জৈব পদার্থ', 'Color & organic matter'),
                  Row(children: [
                    Container(width: 14, height: 14, decoration: BoxDecoration(color: r.swatch, borderRadius: BorderRadius.circular(4))),
                    const SizedBox(width: 6),
                    Text('${t('জৈব পদার্থ', 'OM')} ${_num(r.organicMatter, isBn)}', style: _tileValue),
                  ]),
                  t(r.colourBn, r.colourEn)),
              _tile(Icons.grass_rounded, AppColors.primaryEmerald, t('শিকড় ও পোকা', 'Roots & pests'),
                  Text(t(r.rootsBn, r.rootsEn), style: _tileValue.copyWith(color: _levelColor(r.rootsLevel))), t(r.rootsDetailBn, r.rootsDetailEn)),
              _tile(Icons.layers_outlined, AppColors.statusWarning, t('মাটির শক্ত স্তর', 'Compaction'),
                  Text(t(r.compactionBn, r.compactionEn), style: _tileValue.copyWith(color: _levelColor(r.compactionLevel))),
                  t(r.compactionDetailBn, r.compactionDetailEn)),
            ],
          ),
          const SizedBox(height: 12),
          _buildFertilizerCard(context, r, isBn, t),
        ],
      ),
    );
  }

  static final _tileValue = AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 15);

  Widget _legend(Color c, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
      ]);

  Widget _tile(IconData icon, Color color, String label, Widget value, String detail) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: AppTypography.labelSmall.copyWith(color: color, fontWeight: FontWeight.w500))),
          ]),
          const SizedBox(height: 4),
          value,
          const SizedBox(height: 2),
          Expanded(
            child: Text(detail, overflow: TextOverflow.fade, style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w400, height: 1.35)),
          ),
        ],
      ),
    );
  }

  Widget _buildFertilizerCard(BuildContext context, SoilScanResult r, bool isBn, String Function(String, String) t) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.compost_rounded, size: 18, color: AppColors.sunlitAmber),
            const SizedBox(width: 6),
            Expanded(child: Text(t(r.fertTitleBn, r.fertTitleEn), style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 13))),
          ]),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: r.fertilizer.map((e) {
              final v = e.value == 'Hold' ? t('স্থগিত', 'Hold') : _num(e.value, isBn);
              return Container(
                width: 92,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.key, style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w400)),
                  Text(v, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 13)),
                ]),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Text(t(r.fertNoteBn, r.fertNoteEn), style: AppTypography.bodyMedium.copyWith(fontSize: 11)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => FertilizerCalculatorScreen(state: widget.state)),
              ),
              icon: const Icon(Icons.calculate_outlined, size: 18),
              label: Text(t('সার ক্যালকুলেটরে খুলুন', 'Open in Fertilizer Calculator')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryForest,
                side: const BorderSide(color: AppColors.primaryEmerald),
                backgroundColor: AppColors.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws a simulated circular endoscope frame of soil: grains, roots,
/// larvae (with detection boxes), rust mottles and the LED ring.
/// In production this is replaced by the live camera texture.
class EndoscopeSoilPainter extends CustomPainter {
  final SoilScanResult result;
  final int seed;
  final String rootLabel;
  final String pestLabel;

  EndoscopeSoilPainter({required this.result, required this.seed, required this.rootLabel, required this.pestLabel});

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0B1120));
    final center = Offset(size.width / 2 - 10, size.height / 2 + 4);
    final radius = size.height * 0.46;
    final lens = Path()..addOval(Rect.fromCircle(center: center, radius: radius));

    canvas.save();
    canvas.clipPath(lens);
    canvas.drawRect(Offset.zero & size, Paint()..color = result.grains[1]);
    final grain = Paint();
    for (var i = 0; i < 1300; i++) {
      grain.color = result.grains[rnd.nextInt(result.grains.length)].withOpacity(0.55 + rnd.nextDouble() * 0.45);
      final p = center + Offset((rnd.nextDouble() * 2 - 1) * radius, (rnd.nextDouble() * 2 - 1) * radius);
      final s = (0.7 + rnd.nextDouble() * 1.7) * result.grainSize;
      canvas.drawOval(Rect.fromCenter(center: p, width: s * 2, height: s * (1.2 + rnd.nextDouble())), grain);
    }
    if (result.mottles) {
      final rust = Paint()..color = const Color(0x73B06028);
      for (var i = 0; i < 12; i++) {
        final p = center + Offset((rnd.nextDouble() * 2 - 1) * radius * .8, (rnd.nextDouble() * 2 - 1) * radius * .8);
        canvas.drawOval(Rect.fromCenter(center: p, width: 10 + rnd.nextDouble() * 14, height: 6 + rnd.nextDouble() * 8), rust);
      }
    }
    final root = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = result.mottles ? const Color(0xD9C8AA78) : const Color(0xE6F0E4C8);
    for (var i = 0; i < result.roots; i++) {
      root.strokeWidth = 0.6 + rnd.nextDouble() * 1.1;
      var x = center.dx + (rnd.nextDouble() * 2 - 1) * radius * .9;
      var y = center.dy - radius;
      final len = (result.mottles ? 0.5 : 1.0) * radius * (0.8 + rnd.nextDouble());
      final path = Path()..moveTo(x, y);
      for (var s = 0; s < 12; s++) {
        x += (rnd.nextDouble() - 0.5) * 11;
        y += len / 12;
        path.lineTo(x, y);
      }
      canvas.drawPath(path, root);
    }
    final boxes = <MapEntry<Rect, String>>[];
    for (var i = 0; i < result.larvae; i++) {
      final p = center + Offset((rnd.nextDouble() * 1.2 - .6) * radius, (rnd.nextDouble() * 1.2 - .6) * radius);
      final arc = Rect.fromCircle(center: p, radius: 8);
      canvas.drawArc(arc, 0.4, math.pi * 1.25, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFD8CBB0));
      boxes.add(MapEntry(Rect.fromCenter(center: p, width: 30, height: 30), '$pestLabel 0.9${i + 2}'));
    }
    if (result.roots > 0 && boxes.length < 2) {
      boxes.add(MapEntry(Rect.fromLTWH(center.dx - radius * .55, center.dy - radius * .5, 45, 35), '$rootLabel 0.94'));
    }
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0x00000000), Color(0xA6000000)],
          stops: const [0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    final box = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = AppColors.primaryMint;
    for (final b in boxes) {
      canvas.drawRect(b.key, box);
      final tp = TextPainter(
        text: TextSpan(text: b.value, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.drawRect(Rect.fromLTWH(b.key.left, b.key.top - 13, tp.width + 8, 12), Paint()..color = AppColors.primaryMint);
      tp.paint(canvas, Offset(b.key.left + 4, b.key.top - 12.5));
    }
    canvas.restore();

    canvas.drawCircle(center, radius + 1, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white24);
    final led = Paint()..color = const Color(0xE6FDE68A);
    for (var i = 0; i < 6; i++) {
      final a = i / 6 * math.pi * 2 - math.pi / 2;
      canvas.drawCircle(center + Offset(math.cos(a), math.sin(a)) * (radius + 7), 2, led);
    }
  }

  @override
  bool shouldRepaint(covariant EndoscopeSoilPainter old) =>
      old.result != result || old.seed != seed || old.rootLabel != rootLabel;
}
