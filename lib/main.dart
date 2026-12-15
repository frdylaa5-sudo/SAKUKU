import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/splash_screen.dart';
import 'database/database_helper.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  try {
    final settings = await DatabaseHelper.instance.getUserSettings();

    appThemeMode.value =
        settings.themeMode == 'dark' ? ThemeMode.dark : ThemeMode.light;
  } catch (e) {
    appThemeMode.value = ThemeMode.light;
  }

  runApp(const AturUangApp());
}

class AturUangApp extends StatelessWidget {
  const AturUangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'SAKUKU',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorSchemeSeed: const Color(0xFF6558F5),
            scaffoldBackgroundColor: const Color(0xFFF7F7FC),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorSchemeSeed: const Color(0xFF9B85FF),
            scaffoldBackgroundColor: const Color(0xFF151421),
            cardColor: const Color(0xFF252336),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
