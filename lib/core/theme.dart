import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFFF4F7FE); // 배경 옅은 그레이/블루
  static const Color cardColor = Colors.white;
  static const Color textPrimary = Color(0xFF2B3674); // 짙은 네이비 (제목 등)
  static const Color textSecondary = Color(0xFFA3AED0); // 회색 (서브텍스트)

  static const Color primaryBlue = Color(0xFF4318FF); // 알림창, 활성 탭 색상
  static const Color panelGreen = Color(0xFF05CD99); // 패널 정상
  static const Color panelRed = Color(0xFFEE5D50);   // 패널 위험

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,
      primaryColor: primaryBlue,
      cardColor: cardColor,
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textPrimary),
        titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary),
        bodyLarge: TextStyle(fontSize: 16, color: textPrimary),
        bodyMedium: TextStyle(fontSize: 14, color: textSecondary),
      ),
    );
  }
}