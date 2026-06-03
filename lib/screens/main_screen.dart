import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'dashboard_view.dart';
import 'sidebar_widget.dart';
// TODO: 향후 만들어질 페이지들 import
// import 'device_view.dart';
// import 'alerts_logs_view.dart';
// import 'statistics_view.dart';
// import 'setting_view.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // 사이드바 인덱스에 매칭되는 페이지 리스트
  final List<Widget> _pages = [
    const DashboardView(),
    const Center(child: Text('Device Page Placeholder')), // 임시
    const Center(child: Text('Alerts & Logs Page Placeholder')), // 임시
    const Center(child: Text('Statistics Page Placeholder')), // 임시
    const Center(child: Text('Setting Page Placeholder')), // 임시
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // 1. 동작하는 사이드바
          SidebarWidget(
            selectedIndex: _selectedIndex,
            onItemSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
          ),

          // 2. 선택된 페이지 렌더링 영역
          Expanded(
            child: Column(
              children: [
                const HeaderWidget(), // 상단 검색창/프로필 헤더
                Expanded(
                  // 선택된 인덱스에 따라 _pages 배열에서 위젯을 가져와 보여줌
                  child: _pages[_selectedIndex],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 상단 헤더 위젯 (모든 페이지 공통)
class HeaderWidget extends StatelessWidget {
  const HeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      color: AppTheme.background,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 페이지 제목은 라우팅 구조에 따라 동적으로 바꿀 수 있지만,
          // 디자인상 각 뷰 내부에 포함하거나 헤더에서 분기 처리 가능합니다.
          const SizedBox(), // 현재는 각 뷰 상단에 타이틀을 배치하도록 비워둠
          Row(
            children: [
              Container(
                width: 250,
                height: 45,
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    hintText: 'Search for something',
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.settings_outlined, color: Colors.grey[600])),
              const SizedBox(width: 15),
              const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.notifications_none, color: Colors.redAccent)),
              const SizedBox(width: 15),
              CircleAvatar(backgroundColor: Colors.grey[300], child: const Icon(Icons.person, color: Colors.white)),
            ],
          )
        ],
      ),
    );
  }
}