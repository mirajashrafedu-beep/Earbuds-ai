import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/translation_provider.dart';
import 'screens/splash_screen.dart';

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TranslationProvider>(context);

    return MaterialApp(
      title: 'AI Earbuds Translation',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: SplashScreen(),
    );
  }
}
