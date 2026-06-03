import 'package:flutter/material.dart';
import '../core/theme.dart';

class SidebarWidget extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const SidebarWidget({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: Colors.white, // 사이드바 배경 화이트
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 32, top: 40, bottom: 40),
            child: Text(
              'Solar Panel\nMonitoring',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
                height: 1.2,
              ),
            ),
          ),
          _menuItem(0, Icons.home_filled, 'Dashboard'),
          _menuItem(1, Icons.build, 'Device'),
          _menuItem(2, Icons.warning_rounded, 'Alerts & Logs'),
          _menuItem(3, Icons.bar_chart, 'Statistics'),
          _menuItem(4, Icons.settings, 'Setting'),
        ],
      ),
    );
  }

  Widget _menuItem(int index, IconData icon, String title) {
    bool isActive = selectedIndex == index;

    return InkWell(
      onTap: () => onItemSelected(index),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            child: Row(
              children: [
                Icon(icon, color: isActive ? AppTheme.primaryBlue : AppTheme.textSecondary),
                const SizedBox(width: 20),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    color: isActive ? AppTheme.primaryBlue : AppTheme.textSecondary,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // 선택되었을 때 좌측에 파란색 바디 표시
          if (isActive)
            Positioned(
              left: 0,
              top: 10,
              bottom: 10,
              child: Container(
                width: 5,
                decoration: const BoxDecoration(
                  color: AppTheme.primaryBlue,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(5),
                    bottomRight: Radius.circular(5),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}