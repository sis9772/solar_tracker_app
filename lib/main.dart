import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // 추가
import 'core/theme.dart';
import 'screens/main_screen.dart';
import 'services/websocket_service.dart'; // 추가

void main() {
  runApp(
    // MultiProvider를 통해 서비스 등록
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WebSocketService()),
      ],
      child: const SolarTrackerApp(),
    ),
  );
}

class SolarTrackerApp extends StatelessWidget {
  const SolarTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Solar Tracker Dashboard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainScreen(),
    );
  }
}