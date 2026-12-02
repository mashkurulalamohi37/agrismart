import 'dart:async';
import 'package:flutter/material.dart';
import '../models/app_models.dart';
import 'localization.dart';

class AppStateProvider extends ChangeNotifier {
  String _currentLanguage = 'bn'; // Default to Bangla for BD farmers
  int _activePlotIndex = 0; // 0: Rice, 1: Potato
  int _currentNavIndex = 0; // Bottom navigation tab

  // IoT Sensor Telemetry
  late SensorTelemetry _telemetry;
  Timer? _telemetryTimer;

  // Smart Irrigation State
  bool _isAutoIrrigation = true;
  bool _isPumpRunning = false;
  double _moistureAutoThreshold = 38.0;
  int _waterSavedLiters = 42500;

  // AI Disease Scanner
  bool _isScanning = false;
  DiseaseDiagnosis? _currentDiagnosis;
  final List<DiseaseDiagnosis> _scanHistory = [];

  // Krishi AI Chat
  final List<ChatMessage> _chatMessages = [];
  bool _isAiTyping = false;
  bool _isVoiceSpeaking = false;

  // Marketplace Listings
  final List<MarketProduct> _marketProducts = [];

  // Constructor
  AppStateProvider() {
    _initializeData();
    _startSimulatedTelemetry();
  }

  @override
  void dispose() {
    _telemetryTimer?.cancel();
    super.dispose();
  }

  // Getters
  String get currentLanguage => _currentLanguage;
  int get activePlotIndex => _activePlotIndex;
  int get currentNavIndex => _currentNavIndex;
  SensorTelemetry get telemetry => _telemetry;
  bool get isAutoIrrigation => _isAutoIrrigation;
  bool get isPumpRunning => _isPumpRunning;
  double get moistureAutoThreshold => _moistureAutoThreshold;
  int get waterSavedLiters => _waterSavedLiters;
  bool get isScanning => _isScanning;
  DiseaseDiagnosis? get currentDiagnosis => _currentDiagnosis;
  List<DiseaseDiagnosis> get scanHistory => List.unmodifiable(_scanHistory);
  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);
  bool get isAiTyping => _isAiTyping;
  bool get isVoiceSpeaking => _isVoiceSpeaking;
  List<MarketProduct> get marketProducts => List.unmodifiable(_marketProducts);

  String tr(String key) => AppStrings.get(key, _currentLanguage);

  void setLanguage(String lang) {
    if (_currentLanguage != lang) {
      _currentLanguage = lang;
      notifyListeners();
    }
  }

  void toggleLanguage() {
    setLanguage(_currentLanguage == 'bn' ? 'en' : 'bn');
  }

  void setNavIndex(int index) {
    _currentNavIndex = index;
    notifyListeners();
  }

  void switchPlot(int index) {
    _activePlotIndex = index;
    if (index == 0) {
      _telemetry = SensorTelemetry(
        soilMoisture: 44.5,
        soilTemp: 24.2,
        ambientTemp: 29.5,
        humidity: 78.0,
        soilPh: 6.4,
        nitrogen: 145,
        phosphorus: 38,
        potassium: 190,
        timestamp: DateTime.now(),
      );
    } else {
      _telemetry = SensorTelemetry(
        soilMoisture: 36.8,
        soilTemp: 21.0,
        ambientTemp: 28.0,
        humidity: 68.0,
        soilPh: 5.8,
        nitrogen: 180,
        phosphorus: 48,
        potassium: 220,
        timestamp: DateTime.now(),
      );
    }
    notifyListeners();
  }

  // Irrigation Controls
  void toggleAutoIrrigation(bool value) {
    _isAutoIrrigation = value;
    if (_isAutoIrrigation && _telemetry.soilMoisture < _moistureAutoThreshold) {
      _isPumpRunning = true;
    }
    notifyListeners();
  }

  void setPumpState(bool state) {
    _isPumpRunning = state;
    if (state) {
      _waterSavedLiters += 12;
    }
    notifyListeners();
  }

  void setMoistureThreshold(double val) {
    _moistureAutoThreshold = val;
    notifyListeners();
  }

  // AI Leaf Scan Simulation
  Future<void> runLeafDiagnosis(DiseaseDiagnosis sample) async {
    _isScanning = true;
    _currentDiagnosis = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1400));

    _currentDiagnosis = sample;
    _scanHistory.insert(0, sample);
    _isScanning = false;
    notifyListeners();
  }

  void clearCurrentDiagnosis() {
    _currentDiagnosis = null;
    notifyListeners();
  }

  // Krishi Chat Assistant
  Future<void> sendChatMessage(String message) async {
    if (message.trim().isEmpty) return;

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      isUser: true,
      textEn: message,
      textBn: message,
      timestamp: DateTime.now(),
    );
    _chatMessages.add(userMsg);
    _isAiTyping = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1200));

    // Automated agronomic advisory response
    String replyBn = 'আপনার ফসলের সমস্যার বিবরণ বিশ্লেষণ করা হয়েছে। আমন বা বোরো ধানের ক্ষেত্রে আক্রান্ত জমিতে ইউরিয়া সার সাময়িকভাবে বন্ধ রাখুন এবং ৫ শতক জমিতে ১০ গ্রাম পটাশ সার ছিটান। তীব্র আক্রমণের ক্ষেত্রে ট্রাইসাইক্লাজোল জাতীয় ছত্রাকনাশক (যেমন: ট্রপার বা অটোস্টিন) প্রতি লিটার পানিতে ১ গ্রাম হারে মিশিয়ে স্প্রে করুন।';
    String replyEn = 'Based on your inquiry, temporarily withhold top-dressing of Urea. Apply MOP (Potash) at 10g per decimal. For blast or fungal spots, spray Tricyclazole 75 WP at 1g/liter of water in late afternoon.';

    if (message.contains('আলু') || message.toLowerCase().contains('potato')) {
      replyBn = 'আলুর নাবি ধসা (Late Blight) প্রতিরোধে কুয়াশাচ্ছন্ন আবহাওয়ায় ম্যানকোজেব (যেমন ডাইথেন এম-৪৫) প্রতি লিটার পানিতে ২ গ্রাম হারে ৭ দিন পর পর স্প্রে করুন। জমিতে পানি নিষ্কাশনের ব্যবস্থা নিশ্চিত করুন।';
      replyEn = 'For Potato Late Blight prevention during foggy weather, spray Mancozeb 75 WP at 2g/liter at 7-day intervals and ensure proper drainage in the furrow.';
    }

    final aiMsg = ChatMessage(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      isUser: false,
      textEn: replyEn,
      textBn: replyBn,
      timestamp: DateTime.now(),
      quickChipsBn: ['কীটনাশকের সঠিক ডোজ', 'সার ক্যালকুলেটরে যান', 'কৃষি কল সেন্টারে ফোন'],
      quickChipsEn: ['Pesticide Dosage', 'Go to Fertilizer Tool', 'Call Hotline 16123'],
    );

    _chatMessages.add(aiMsg);
    _isAiTyping = false;
    notifyListeners();
  }

  void toggleVoiceReading() {
    _isVoiceSpeaking = !_isVoiceSpeaking;
    notifyListeners();
  }

  // Marketplace Listing
  void addMarketProduct(MarketProduct product) {
    _marketProducts.insert(0, product);
    notifyListeners();
  }

  // Internal Initializers
  void _initializeData() {
    _telemetry = SensorTelemetry(
      soilMoisture: 44.5,
      soilTemp: 24.2,
      ambientTemp: 29.5,
      humidity: 78.0,
      soilPh: 6.4,
      nitrogen: 145,
      phosphorus: 38,
      potassium: 190,
      timestamp: DateTime.now(),
    );

    // Initial Chat messages
    _chatMessages.add(
      ChatMessage(
        id: '1',
        isUser: false,
        textEn: 'Hello Md. Rafiqul! I am your AI Krishi Assistant. How can I help your crops today?',
        textBn: 'আসসালামু আলাইকুম মোঃ রফিকুল ইসলাম! আমি আপনার এআই কৃষি সহকারী। আপনার ফসল বা জমি সম্পর্কে যেকোনো প্রশ্ন করতে পারেন।',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        quickChipsEn: ['Rice leaf yellowing remedies', 'Potato late blight prevention', 'Fertilizer guide for Aman'],
        quickChipsBn: ['ধানের পাতা হলুদ হওয়ার সমাধান', 'আলুর নাবি ধসা রোগ প্রতিরোধ', 'আমন ধানের সুষম সার ব্যবস্থাপনা'],
      ),
    );

    // Initial Marketplace items
    _marketProducts.addAll([
      const MarketProduct(
        id: 'm1',
        titleEn: 'BRRI dhan-28 Certified Seed Paddy',
        titleBn: 'ব্রি ধান-২৮ উন্নত প্রত্যয়িত বীজ ধান',
        categoryEn: 'Certified Seeds',
        categoryBn: 'উন্নত বীজ',
        price: 110.0,
        unitEn: 'per kg',
        unitBn: 'প্রতি কেজি',
        marketEn: 'Dinajpur Sadar BADC Hub',
        marketBn: 'দিনাজপুর সদর বিএডিসি হাব',
        sellerName: 'Al-Haj Nazrul Islam',
        sellerPhone: '01712-345678',
        isVerified: true,
        timeAgoEn: '2 hrs ago',
        timeAgoBn: '২ ঘণ্টা আগে',
      ),
      const MarketProduct(
        id: 'm2',
        titleEn: 'Fresh Aman Paddy (BRRI dhan-51)',
        titleBn: 'তাজা আমন ধান (ব্রি ধান-৫১)',
        categoryEn: 'Fresh Produce',
        categoryBn: 'তাজা ফসল',
        price: 1320.0,
        unitEn: 'per maund (40kg)',
        unitBn: 'প্রতি মণ (৪০ কেজি)',
        marketEn: 'Ranirbandar Market, Dinajpur',
        marketBn: 'রানীরবন্দর মোকাম, দিনাজপুর',
        sellerName: 'Md. Faruk Hossain',
        sellerPhone: '01823-987654',
        isVerified: true,
        timeAgoEn: '4 hrs ago',
        timeAgoBn: '৪ ঘণ্টা আগে',
      ),
      const MarketProduct(
        id: 'm3',
        titleEn: 'Granular Vermicompost (Organic Fertilizer)',
        titleBn: 'দানাদার কেঁচো সার (উন্নত ভার্মিকম্পোস্ট)',
        categoryEn: 'Organic Inputs',
        categoryBn: 'জৈব সার ও বালাইনাশক',
        price: 18.0,
        unitEn: 'per kg',
        unitBn: 'প্রতি কেজি',
        marketEn: 'Birol Krishi Complex',
        marketBn: 'বিরল কৃষি কমপ্লেক্স',
        sellerName: 'Green Bio Agro Ltd.',
        sellerPhone: '01911-223344',
        isVerified: true,
        timeAgoEn: '1 day ago',
        timeAgoBn: '১ দিন আগে',
      ),
      const MarketProduct(
        id: 'm4',
        titleEn: 'Combined Paddy Harvester Machine Rental',
        titleBn: 'কম্বাইন্ড হার্ভেস্টার ধান কাটার মেশিন ভাড়া',
        categoryEn: 'Machinery Rental',
        categoryBn: 'কৃষি যন্ত্রপাতি ভাড়া',
        price: 1800.0,
        unitEn: 'per Bigha',
        unitBn: 'প্রতি বিঘা',
        marketEn: 'Setabganj Upazila Center',
        marketBn: 'সেতাবগঞ্জ উপজেলা কেন্দ্র',
        sellerName: 'Hazi Agro Machinery',
        sellerPhone: '01677-889900',
        isVerified: true,
        timeAgoEn: 'Yesterday',
        timeAgoBn: 'গতকাল',
      ),
    ]);
  }

  void _startSimulatedTelemetry() {
    _telemetryTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_isPumpRunning) {
        // Moisture climbs smoothly when pump is ON
        final newMoisture = (_telemetry.soilMoisture + 1.2).clamp(20.0, 85.0);
        _telemetry = SensorTelemetry(
          soilMoisture: double.parse(newMoisture.toStringAsFixed(1)),
          soilTemp: _telemetry.soilTemp,
          ambientTemp: _telemetry.ambientTemp,
          humidity: _telemetry.humidity,
          soilPh: _telemetry.soilPh,
          nitrogen: _telemetry.nitrogen,
          phosphorus: _telemetry.phosphorus,
          potassium: _telemetry.potassium,
          timestamp: DateTime.now(),
        );

        // Auto-stop pump if upper optimal limit reached
        if (_isAutoIrrigation && newMoisture >= 72.0) {
          _isPumpRunning = false;
        }
        notifyListeners();
      } else {
        // Subtle natural fluctuation
        final delta = (DateTime.now().second % 2 == 0) ? 0.1 : -0.1;
        final newMoisture = (_telemetry.soilMoisture + delta).clamp(30.0, 75.0);
        _telemetry = SensorTelemetry(
          soilMoisture: double.parse(newMoisture.toStringAsFixed(1)),
          soilTemp: _telemetry.soilTemp,
          ambientTemp: _telemetry.ambientTemp,
          humidity: _telemetry.humidity,
          soilPh: _telemetry.soilPh,
          nitrogen: _telemetry.nitrogen,
          phosphorus: _telemetry.phosphorus,
          potassium: _telemetry.potassium,
          timestamp: DateTime.now(),
        );

        // Auto-start pump if lower threshold reached in auto mode
        if (_isAutoIrrigation && newMoisture < _moistureAutoThreshold) {
          _isPumpRunning = true;
        }
        notifyListeners();
      }
    });
  }
}
