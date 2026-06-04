import 'package:flutter/material.dart';
import 'package:translation_earbuds/screens/bluetooth_screen.dart';
import 'package:translation_earbuds/screens/history_screen.dart';
import 'package:translation_earbuds/screens/home_screen.dart';
import 'package:translation_earbuds/screens/settings_screen.dart';
import 'package:translation_earbuds/screens/splash_screen.dart';
import 'package:translation_earbuds/screens/translation_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String translation = '/translation';
  static const String bluetooth = '/bluetooth';
  static const String history = '/history';
  static const String settings = '/settings';
}

final Map<String, WidgetBuilder> appRoutes = {
  AppRoutes.splash: (context) => const SplashScreen(),
  AppRoutes.home: (context) => const HomeScreen(),
  AppRoutes.translation: (context) => const TranslationScreen(),
  AppRoutes.bluetooth: (context) => const BluetoothScreen(),
  AppRoutes.history: (context) => const HistoryScreen(),
  AppRoutes.settings: (context) => const SettingsScreen(),
};
