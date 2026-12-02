import 'package:flutter/material.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'providers/app_state.dart';
import 'screens/onboarding_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/disease_detection_screen.dart';
import 'screens/iot_telemetry_screen.dart';
import 'screens/irrigation_screen.dart';
import 'screens/crop_suitability_screen.dart';
import 'screens/fertilizer_calculator_screen.dart';
import 'screens/weather_screen.dart';
import 'screens/marketplace_screen.dart';
import 'screens/krishi_assistant_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/soil_scan_screen.dart';

void main() {
  runApp(const AgriSmartApp());
}

class AgriSmartApp extends StatefulWidget {
  const AgriSmartApp({super.key});

  @override
  State<AgriSmartApp> createState() => _AgriSmartAppState();
}

class _AgriSmartAppState extends State<AgriSmartApp> {
  final AppStateProvider _appState = AppStateProvider();
  bool _isOnboarded = true; // Set to true for instant prototype access

  @override
  void initState() {
    super.initState();
    _appState.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriSmart-BD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _isOnboarded
          ? MainShell(
              state: _appState,
              onOpenOnboarding: () => setState(() => _isOnboarded = false),
            )
          : OnboardingScreen(
              state: _appState,
              onGetStarted: () => setState(() => _isOnboarded = true),
            ),
    );
  }
}

class MainShell extends StatefulWidget {
  final AppStateProvider state;
  final VoidCallback onOpenOnboarding;

  const MainShell({
    super.key,
    required this.state,
    required this.onOpenOnboarding,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  void _openSubScreen(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _handleOpenScreen(String screenKey) {
    switch (screenKey) {
      case 'irrigation':
        _openSubScreen(IrrigationScreen(state: widget.state));
        break;
      case 'advisor':
        _openSubScreen(CropSuitabilityScreen(state: widget.state));
        break;
      case 'fertilizer':
        _openSubScreen(FertilizerCalculatorScreen(state: widget.state));
        break;
      case 'weather':
        _openSubScreen(WeatherScreen(state: widget.state));
        break;
      case 'soil':
        _openSubScreen(SoilScanScreen(state: widget.state));
        break;
      case 'profile':
        _openSubScreen(ProfileScreen(state: widget.state));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final navIndex = state.currentNavIndex;

    final List<Widget> pages = [
      DashboardScreen(
        state: state,
        onNavigateTab: (idx) => state.setNavIndex(idx),
        onOpenScreen: _handleOpenScreen,
      ),
      DiseaseDetectionScreen(
        state: state,
        onOpenChat: () => state.setNavIndex(4), // Go to Chat
      ),
      IoTTelemetryScreen(
        state: state,
        onOpenIrrigation: () => _handleOpenScreen('irrigation'),
      ),
      MarketplaceScreen(
        state: state,
      ),
      KrishiAssistantScreen(
        state: state,
      ),
      ProfileScreen(
        state: state,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: navIndex.clamp(0, pages.length - 1),
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navIndex.clamp(0, 4),
        onTap: (index) => state.setNavIndex(index),
        selectedItemColor: AppColors.primaryForest,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home_rounded),
            label: state.tr('nav_home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.camera_alt_outlined),
            activeIcon: const Icon(Icons.camera_alt_rounded),
            label: state.tr('nav_scan'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.sensors_outlined),
            activeIcon: const Icon(Icons.sensors_rounded),
            label: state.tr('nav_iot'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.storefront_outlined),
            activeIcon: const Icon(Icons.storefront_rounded),
            label: state.tr('nav_market'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.support_agent_rounded),
            activeIcon: const Icon(Icons.support_agent_rounded),
            label: state.tr('nav_chat'),
          ),
        ],
      ),
    );
  }
}
