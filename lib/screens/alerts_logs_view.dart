import 'package:flutter/material.dart';
import '../core/theme.dart';

class AlertsLogsView extends StatelessWidget {
  const AlertsLogsView({super.key});

  @override
  Widget build(BuildContext context) {
    // 탭 구성을 위해 DefaultTabController 사용 (Alerts, Logs 2개 탭)
    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. 타이틀 및 탭바 영역
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Alerts & Logs', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 30),

                // 커스텀 디자인된 TabBar
                Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: TabBar(
                    indicator: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: AppTheme.primaryBlue,
                    unselectedLabelColor: AppTheme.textSecondary,
                    labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                    dividerColor: Colors.transparent, // 기본 밑줄 제거
                    tabs: const [
                      Tab(text: 'Alerts'),
                      Tab(text: 'System Logs'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 2. 탭별 리스트 뷰 영역
          Expanded(
            child: TabBarView(
              children: [
                _buildAlertsList(), // Alerts 탭 내용
                _buildLogsList(),   // Logs 탭 내용
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 위젯 빌더 ---

  // 🚨 Alerts 탭: 경고나 에러 등을 붉은/주황 톤으로 표시하는 리스트
  Widget _buildAlertsList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      itemCount: 5, // 더미 개수
      itemBuilder: (context, index) {
        // 인덱스에 따라 에러/경고 스타일 분기 (레이아웃 확인용)
        bool isCritical = index % 2 == 0;
        return _buildListItem(
          title: isCritical ? 'Voltage Drop Detected' : 'Panel Connection Unstable',
          description: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit.',
          time: '10:${45 - index} AM',
          icon: isCritical ? Icons.error_outline : Icons.warning_amber_rounded,
          iconColor: isCritical ? AppTheme.panelRed : Colors.orange,
          bgColor: isCritical ? AppTheme.panelRed.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
        );
      },
    );
  }

  // 📝 Logs 탭: 일반적인 시스템 동작이나 통신 기록을 파란/회색 톤으로 표시하는 리스트
  Widget _buildLogsList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      itemCount: 10, // 더미 개수
      itemBuilder: (context, index) {
        return _buildListItem(
          title: 'WebSocket Data Received',
          description: 'Payload: { pan: 40, tilt: 35, voltage: 4.9 }',
          time: '09:${30 - index} AM',
          icon: Icons.data_object,
          iconColor: AppTheme.primaryBlue,
          bgColor: AppTheme.primaryBlue.withOpacity(0.1),
        );
      },
    );
  }

  // 공통 리스트 아이템 디자인 (카드 형태)
  Widget _buildListItem({
    required String title,
    required String description,
    required String time,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 5,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 아이콘 영역
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 20),

          // 텍스트 영역 (가운데 확장)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                const SizedBox(height: 6),
                Text(description, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // 시간 영역 (우측 끝)
          Text(time, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}