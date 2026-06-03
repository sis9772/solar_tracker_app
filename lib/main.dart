import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(const SolarTrackerApp());
}

class SolarTrackerApp extends StatelessWidget {
  const SolarTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Solar Tracker Dashboard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // 임시로 대시보드 스크린을 연결 (나중에 파일로 분리)
      home: const DashboardScreen(),
    );
  }
}