import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi format tanggal Indonesia
  await initializeDateFormatting('id_ID', null);

  runApp(const AturUangApp());
}

class AturUangApp extends StatelessWidget {
  const AturUangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AturUang',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6558F5),
        scaffoldBackgroundColor: const Color(0xFFF7F7FC),
      ),
      home: const HomeScreen(),
    );
  }
}

