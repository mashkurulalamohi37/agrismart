import 'app_models.dart';

class SampleCropAdvisor {
  SampleCropAdvisor._();

  static final List<CropRecommendation> recommendations = [
    const CropRecommendation(
      cropNameEn: 'Potato (Diamant / Granola)',
      cropNameBn: 'উন্নত জাতের গোল আলু (ডায়মন্ড / কার্ডিনাল)',
      suitabilityPercentage: 98,
      seasonEn: 'Rabi Season (Nov - Feb)',
      seasonBn: 'রবি মৌসুম (কার্তিক - ফাল্গুন)',
      expectedYieldMaund: 185.0,
      estimatedRevenueTk: 148000,
      estimatedCostTk: 82000,
      netProfitTk: 66000,
      soilCompatibilityEn: 'Highly suitable for Dinajpur sandy-loam with pH 5.8 - 6.5',
      soilCompatibilityBn: 'দিনাজপুরের বেলে-দোআঁশ ও দোআঁশ মাটিতে সর্বোচ্চ ফলন উপযোগী (পিএইচ ৫.৮ - ৬.৫)',
    ),
    const CropRecommendation(
      cropNameEn: 'Boro Rice (BRRI dhan89 / 92)',
      cropNameBn: 'উচ্চফলনশীল বোরো ধান (ব্রি ধান৮৯ / ৯২)',
      suitabilityPercentage: 94,
      seasonEn: 'Rabi / Winter (Dec - May)',
      seasonBn: 'বোরো মৌসুম (পৌষ - বৈশাখ)',
      expectedYieldMaund: 68.0,
      estimatedRevenueTk: 91800,
      estimatedCostTk: 46000,
      netProfitTk: 45800,
      soilCompatibilityEn: 'Excellent water retention in alluvial clay-loam',
      soilCompatibilityBn: 'পলি-দোআঁশ মাটিতে পরিমিত সেচ ব্যবস্থাপনায় প্রচুর কুশি ও শীষ গঠিত হয়',
    ),
    const CropRecommendation(
      cropNameEn: 'Mustard (BARI Sarisha-14 / 17)',
      cropNameBn: 'স্বল্পমেয়াদী উন্নত সরিষা (বারি সরিষা-১৪ / ১৭)',
      suitabilityPercentage: 91,
      seasonEn: 'Early Rabi (Oct - Jan)',
      seasonBn: 'আগাম রবি মৌসুম (আশ্বিন - মাঘ)',
      expectedYieldMaund: 19.5,
      estimatedRevenueTk: 54600,
      estimatedCostTk: 16500,
      netProfitTk: 38100,
      soilCompatibilityEn: 'Requires low moisture and well-drained loam',
      soilCompatibilityBn: 'মাত্র ১-২টি সেচেই কম খরচে ধান কাটার পর অনাবাদি জমিতে লাভজনক ফলন',
    ),
    const CropRecommendation(
      cropNameEn: 'Hybrid Maize (Pioneer / PAC-751)',
      cropNameBn: 'হাইব্রিড ভুট্টা (পায়োনিয়ার / এনকে-৪০)',
      suitabilityPercentage: 88,
      seasonEn: 'Rabi / Kharif (Nov - Apr)',
      seasonBn: 'রবি ও খরিফ মৌসুম',
      expectedYieldMaund: 110.0,
      estimatedRevenueTk: 121000,
      estimatedCostTk: 58000,
      netProfitTk: 63000,
      soilCompatibilityEn: 'Thrives in warm sunny conditions with deep loamy soil',
      soilCompatibilityBn: 'গভীর দোআঁশ মাটিতে উচ্চ বাজারমূল্য ও রোগবালাই প্রতিরোধী জাত',
    ),
  ];
}
