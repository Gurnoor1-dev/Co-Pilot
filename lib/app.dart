import 'package:flutter/material.dart';
import 'features/dashboard/dashboard_screen.dart';
class CoPilotApp extends StatelessWidget {
  const CoPilotApp({super.key});
  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF080D18);
    return MaterialApp(
      title: 'Co-Pilot',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C6CFF),
          brightness: Brightness.dark,
          surface: const Color(0xFF101827),
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}
