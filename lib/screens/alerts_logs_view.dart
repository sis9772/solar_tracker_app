import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../services/websocket_service.dart';
import '../models/solar_data.dart'; // SystemLog 모델

class AlertsLogsView extends StatelessWidget {
  const AlertsLogsView({super.key});

  @override
  Widget build(BuildContext context) {
    // 💡 Provider로 서비스 연결
    final wsService = context.watch<WebSocketService>();
    final alertsList = wsService.alerts;
    final logsList = wsService.logs;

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
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(text: 'Alerts (${alertsList.length})'), // 개수 표시
                      Tab(text: 'System Logs (${logsList.length})'),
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
                _buildListView(alertsList, isAlertTab: true),
                _buildListView(logsList, isAlertTab: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 데이터 리스트를 화면에 그리는 통합 함수
  Widget _buildListView(List<SystemLog> items, {required bool isAlertTab}) {
    if (items.isEmpty) {
      return const Center(
        child: Text('기록된 데이터가 없습니다.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        // 시간 포맷 (예: 14:30:05)
        final timeStr = '${item.timestamp.hour.toString().padLeft(2, '0')}:${item.timestamp.minute.toString().padLeft(2, '0')}:${item.timestamp.second.toString().padLeft(2, '0')}';

        // 탭과 에러 여부에 따른 스타일 매핑
        IconData icon;
        Color iconColor;
        Color bgColor;

        if (isAlertTab) {
          icon = item.isError ? Icons.error_outline : Icons.warning_amber_rounded;
          iconColor = item.isError ? AppTheme.panelRed : Colors.orange;
          bgColor = iconColor.withOpacity(0.1);
        } else {
          icon = Icons.info_outline;
          iconColor = AppTheme.primaryBlue;
          bgColor = AppTheme.primaryBlue.withOpacity(0.1);
        }

        return _buildListItem(
          title: item.title,
          description: item.description,
          time: timeStr,
          icon: icon,
          iconColor: iconColor,
          bgColor: bgColor,
        );
      },
    );
  }

  // 공통 리스트 아이템 UI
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
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 20),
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
          Text(time, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

// (기존 PanelData, SolarData 코드는 그대로 유지) ...

// 💡 새롭게 추가할 로그 데이터 모델
class SystemLog {
  final DateTime timestamp;
  final String title;
  final String description;
  final bool isError; // true면 에러(빨간색), false면 일반/경고(파란/노란색)

  SystemLog({
    required this.timestamp,
    required this.title,
    required this.description,
    this.isError = false,
  });
}