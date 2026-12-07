import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'data/app_database.dart';
import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

const _locale = Locale('uz');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Sana va raqamlar o'zbekcha formatda bo'lishi uchun.
  await initializeDateFormatting('uz');
  Intl.defaultLocale = 'uz';

  // Baza ilova ochilishidan oldin o'qiladi — birinchi ekranda
  // ma'lumot darhol tayyor turadi.
  final state = await AppState.load(await AppDatabase.open());
  runApp(CarTrackerApp(state: state));
}

class CarTrackerApp extends StatelessWidget {
  const CarTrackerApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: state,
      child: MaterialApp(
        title: 'Car Tracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        locale: _locale,
        supportedLocales: const [_locale],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const AppShell(),
      ),
    );
  }
}
