import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'screens/shell.dart';
import 'theme/app_theme.dart';

const _locale = Locale('uz');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Sana va raqamlar o'zbekcha formatda bo'lishi uchun.
  await initializeDateFormatting('uz');
  Intl.defaultLocale = 'uz';
  runApp(const CarTrackerApp());
}

class CarTrackerApp extends StatelessWidget {
  const CarTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Car Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      locale: _locale,
      supportedLocales: const [_locale],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const AppShell(),
    );
  }
}
