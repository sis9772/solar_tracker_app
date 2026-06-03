import 'package:flutter/material.dart';
import '../core/theme.dart';

class DeviceView extends StatelessWidget {
  const DeviceView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Device', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 30),

          // 1. 상단 장치 상태 카드 영역
          Row(
            children: [
              Expanded(child: _buildDeviceStatusCard('MCU', '정상 동작', Icons.memory, const Color(0xFFE1E9F8), const Color(0xFF4318FF))),
              const SizedBox(width: 20),
              Expanded(child: _buildDeviceStatusCard('SENSOR', '정상 동작', Icons.sensors, const Color(0xFFFFF4DE), const Color(0xFFFFB547))),
              const SizedBox(width: 20),
              Expanded(child: _buildDeviceStatusCard('MOTOR', '태양 추적 중', Icons.rotate_right, const Color(0xFFE2F8F0), const Color(0xFF05CD99))),
            ],
          ),
          const SizedBox(height: 40),

          // 2. 하단 제어 동작 리스트 영역
          Text('동작', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 20),

          // 제어 명령 리스트
          _buildActionList(context),
        ],
      ),
    );
  }

  // 상단 장치 상태 카드 빌더
  Widget _buildDeviceStatusCard(String title, String status, IconData icon, Color bgColor, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          // 아이콘 배경 원
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 30),
          ),
          const SizedBox(width: 20),
          // 텍스트 정보
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              const SizedBox(height: 4),
              Text(status, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
            ],
          )
        ],
      ),
    );
  }

  // 하단 동작 리스트 빌더
  Widget _buildActionList(BuildContext context) {
    // Figma 디자인에 있는 리스트 데이터 (실제 연동 시에는 상태 관리 도구와 연결)
    final List<Map<String, dynamic>> actions = [
      {'title': 'MCU REBOOT', 'icon': Icons.restart_alt, 'bgColor': const Color(0xFFE1E9F8), 'iconColor': const Color(0xFF4318FF)},
      {'title': 'MCU CHECK', 'icon': Icons.fact_check, 'bgColor': const Color(0xFFE1E9F8), 'iconColor': const Color(0xFF4318FF)},
      {'title': 'SENSOR RESET', 'icon': Icons.sensors_off, 'bgColor': const Color(0xFFFFF4DE), 'iconColor': const Color(0xFFFFB547)},
      {'title': 'MOTOR RESET', 'icon': Icons.settings_backup_restore, 'bgColor': const Color(0xFFE2F8F0), 'iconColor': const Color(0xFF05CD99)},
      {'title': 'SUN SEARCH', 'icon': Icons.wb_sunny, 'bgColor': const Color(0xFFE2F8F0), 'iconColor': const Color(0xFF05CD99)},
      {'title': 'MOTOR OFF', 'icon': Icons.power_settings_new, 'bgColor': const Color(0xFFE2F8F0), 'iconColor': const Color(0xFF05CD99)},
    ];

    return ListView.builder(
      shrinkWrap: true, // 스크롤 뷰 안에서 ListView가 자리 잡도록 설정
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return _buildActionRow(
          title: action['title'],
          icon: action['icon'],
          bgColor: action['bgColor'],
          iconColor: action['iconColor'],
          onRun: () {
            // TODO: ESP32로 HTTP POST 요청을 보내는 로직 추가
            print('${action['title']} 명령 실행!');
          },
        );
      },
    );
  }

  // 개별 동작 리스트 아이템 (Row)
  Widget _buildActionRow({
    required String title,
    required IconData icon,
    required Color bgColor,
    required Color iconColor,
    required VoidCallback onRun,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: Row(
        children: [
          // 1. 아이콘
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 24),

          // 2. 타이틀 & 설명 (ESP32 통신 API 엔드포인트 설명 등으로 대체 가능)
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                const Text('시스템 제어 명령', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
              ],
            ),
          ),

          // 3. 현재 상태 (임시 더미 데이터)
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('현재 상태', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Text('대기 중', style: TextStyle(fontSize: 13, color: AppTheme.primaryBlue.withOpacity(0.8))),
              ],
            ),
          ),

          // 4. 추가 설명 (Lorem Ipsum 자리)
          const Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('파라미터', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                SizedBox(height: 4),
                Text('Default', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
              ],
            ),
          ),

          // 5. 실행 버튼 (RUN)
          OutlinedButton(
            onPressed: onRun,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              side: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30), // 알약(Pill) 모양 버튼
              ),
            ),
            child: const Text('RUN', style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          )
        ],
      ),
    );
  }
}