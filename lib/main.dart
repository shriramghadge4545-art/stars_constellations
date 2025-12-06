import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/celestial_forecast_screen.dart';
import 'app_state.dart';
import 'services/notification_service.dart';

import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  await initializeDateFormatting();
  runApp(const StellariumApp());
}

class StellariumApp extends StatelessWidget {
  const StellariumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, locale, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Celestial Forecasting',
          locale: locale,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'), // English
            Locale('hi'), // Hindi
            Locale('bn'), // Bengali
            Locale('ta'), // Tamil
            Locale('te'), // Telugu
            Locale('mr'), // Marathi
            Locale('gu'), // Gujarati
            Locale('kn'), // Kannada
            Locale('ml'), // Malayalam
          ],
          home: const CelestialForecastScreen(),
        );
      },
    );
  }
}
