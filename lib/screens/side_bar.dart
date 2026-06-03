import 'package:flutter/material.dart';
import '../core/theme.dart';

// 좌측 네비게이션 메뉴 (사이드바)
class SidebarWidget extends StatelessWidget {
  const SidebarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: AppTheme.cardColor,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(32.0),
            child: Text(
              'Solar Panel\nMonitoring',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
          ),
          _menuItem(Icons.home, 'Dashboard', isActive: true),
          _menuItem(Icons.build, 'Device'),
          _menuItem(Icons.warning, 'Alerts & Logs'),
          _menuItem(Icons.bar_chart, 'Statistics'),
          _menuItem(Icons.settings, 'Setting'),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, {bool isActive = false}) {
    return ListTile(
      leading: Icon(icon, color: isActive ? AppTheme.primaryBlue : AppTheme.textSecondary),
      title: Text(
        title,
        style: TextStyle(
          color: isActive ? AppTheme.primaryBlue : AppTheme.textSecondary,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isActive,
    );
  }
}

// 상단 헤더 영역
class HeaderWidget extends StatelessWidget {
  const HeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: AppTheme.background,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Dashboard', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          Row(
            children: [
              // 검색창 틀
              Container(
                width: 250,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, size: 20),
                    hintText: 'Search for something',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.settings, color: Colors.grey)),
              const SizedBox(width: 10),
              const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.notifications_none, color: Colors.redAccent)),
              const SizedBox(width: 10),
              const CircleAvatar(backgroundColor: Colors.grey, child: Icon(Icons.person, color: Colors.white)),
            ],
          )
        ],
      ),
    );
  }
}