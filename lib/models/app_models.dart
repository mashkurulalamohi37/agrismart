enum SeverityLevel { low, moderate, severe }

class DiseaseDiagnosis {
  final String id;
  final String cropNameEn;
  final String cropNameBn;
  final String diseaseNameEn;
  final String diseaseNameBn;
  final double confidence;
  final SeverityLevel severity;
  final List<String> symptomsEn;
  final List<String> symptomsBn;
  final String chemicalTreatmentEn;
  final String chemicalTreatmentBn;
  final String organicTreatmentEn;
  final String organicTreatmentBn;
  final String preventionEn;
  final String preventionBn;
  final String sampleCode;

  const DiseaseDiagnosis({
    required this.id,
    required this.cropNameEn,
    required this.cropNameBn,
    required this.diseaseNameEn,
    required this.diseaseNameBn,
    required this.confidence,
    required this.severity,
    required this.symptomsEn,
    required this.symptomsBn,
    required this.chemicalTreatmentEn,
    required this.chemicalTreatmentBn,
    required this.organicTreatmentEn,
    required this.organicTreatmentBn,
    required this.preventionEn,
    required this.preventionBn,
    required this.sampleCode,
  });
}

class SensorTelemetry {
  final double soilMoisture; // Percentage 0 - 100
  final double soilTemp; // Celsius
  final double ambientTemp; // Celsius
  final double humidity; // Percentage
  final double soilPh; // 0 - 14
  final int nitrogen; // mg/kg
  final int phosphorus; // mg/kg
  final int potassium; // mg/kg
  final DateTime timestamp;
  final bool gatewayOnline;

  const SensorTelemetry({
    required this.soilMoisture,
    required this.soilTemp,
    required this.ambientTemp,
    required this.humidity,
    required this.soilPh,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.timestamp,
    this.gatewayOnline = true,
  });

  bool get isMoistureOptimal => soilMoisture >= 40.0 && soilMoisture <= 75.0;
  bool get isPhOptimal => soilPh >= 6.0 && soilPh <= 7.2;
}

class CropRecommendation {
  final String cropNameEn;
  final String cropNameBn;
  final int suitabilityPercentage;
  final String seasonEn;
  final String seasonBn;
  final double expectedYieldMaund; // Maund per acre (40kg = 1 maund)
  final int estimatedRevenueTk;
  final int estimatedCostTk;
  final int netProfitTk;
  final String soilCompatibilityEn;
  final String soilCompatibilityBn;

  const CropRecommendation({
    required this.cropNameEn,
    required this.cropNameBn,
    required this.suitabilityPercentage,
    required this.seasonEn,
    required this.seasonBn,
    required this.expectedYieldMaund,
    required this.estimatedRevenueTk,
    required this.estimatedCostTk,
    required this.netProfitTk,
    required this.soilCompatibilityEn,
    required this.soilCompatibilityBn,
  });
}

class WeatherForecast {
  final String dayEn;
  final String dayBn;
  final int tempMax;
  final int tempMin;
  final String conditionEn;
  final String conditionBn;
  final int rainProbability;
  final int humidity;
  final int windSpeedKmh;
  final String advisoryEn;
  final String advisoryBn;

  const WeatherForecast({
    required this.dayEn,
    required this.dayBn,
    required this.tempMax,
    required this.tempMin,
    required this.conditionEn,
    required this.conditionBn,
    required this.rainProbability,
    required this.humidity,
    required this.windSpeedKmh,
    required this.advisoryEn,
    required this.advisoryBn,
  });
}

class MarketProduct {
  final String id;
  final String titleEn;
  final String titleBn;
  final String categoryEn;
  final String categoryBn;
  final double price;
  final String unitEn;
  final String unitBn;
  final String marketEn;
  final String marketBn;
  final String sellerName;
  final String sellerPhone;
  final bool isVerified;
  final String timeAgoEn;
  final String timeAgoBn;

  const MarketProduct({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.categoryEn,
    required this.categoryBn,
    required this.price,
    required this.unitEn,
    required this.unitBn,
    required this.marketEn,
    required this.marketBn,
    required this.sellerName,
    required this.sellerPhone,
    this.isVerified = true,
    required this.timeAgoEn,
    required this.timeAgoBn,
  });
}

class ChatMessage {
  final String id;
  final bool isUser;
  final String textEn;
  final String textBn;
  final DateTime timestamp;
  final List<String>? quickChipsEn;
  final List<String>? quickChipsBn;

  const ChatMessage({
    required this.id,
    required this.isUser,
    required this.textEn,
    required this.textBn,
    required this.timestamp,
    this.quickChipsEn,
    this.quickChipsBn,
  });
}
