import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // 💡 Provider 추가
import '../core/theme.dart';
import '../services/api_service.dart';
import '../services/websocket_service.dart'; // 💡 웹소켓 서비스 추가

class DeviceView extends StatelessWidget {
  const DeviceView({super.key});

  @override
  Widget build(BuildContext context) {
    // 💡 웹소켓 서비스에서 실시간 상태와 데이터를 가져옴
    final wsService = context.watch<WebSocketService>();
    final isConnected = wsService.isConnected;
    final data = wsService.currentData;

    // --- 1. MCU 상태 로직 ---
    String mcuStatus = '연결 끊김';
    Color mcuColor = Colors.grey;
    if (isConnected) {
      mcuStatus = (data?.errCode == 0) ? '정상 동작' : '오류 발생';
      mcuColor = (data?.errCode == 0) ? const Color(0xFF4318FF) : AppTheme.panelRed;
    }

    // --- 2. SENSOR 상태 로직 ---
    String sensorStatus = '대기 중';
    Color sensorColor = Colors.grey;
    if (isConnected && data != null) {
      // 예시: err_code가 2면 센서 오류라고 가정 (C++ 팀원과 합의 필요)
      sensorStatus = (data.errCode == 2) ? '점검 필요' : '정상 측정 중';
      sensorColor = (data.errCode == 2) ? AppTheme.panelRed : const Color(0xFFFFB547);
    }

    // --- 3. MOTOR 상태 로직 ---
    String motorStatus = '대기 중';
    Color motorColor = Colors.grey;
    if (isConnected && data != null) {
      switch (data.status) {
        case 0:
          motorStatus = '대기 중';
          motorColor = Colors.orange;
          break;
        case 1:
          motorStatus = '태양 추적 중';
          motorColor = AppTheme.panelGreen;
          break;
        case 2:
          motorStatus = '절전 모드';
          motorColor = Colors.blueGrey;
          break;
        default:
          motorStatus = '알 수 없음';
          motorColor = Colors.grey;
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Device', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 30),

          // 💡 실시간 변수를 매핑하여 카드 렌더링
          Row(
            children: [
              Expanded(child: _buildDeviceStatusCard('MCU', mcuStatus, Icons.memory, mcuColor.withOpacity(0.1), mcuColor)),
              const SizedBox(width: 20),
              Expanded(child: _buildDeviceStatusCard('SENSOR', sensorStatus, Icons.sensors, sensorColor.withOpacity(0.1), sensorColor)),
              const SizedBox(width: 20),
              Expanded(child: _buildDeviceStatusCard('MOTOR', motorStatus, Icons.rotate_right, motorColor.withOpacity(0.1), motorColor)),
            ],
          ),
          const SizedBox(height: 40),

          Text('동작', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 20),

          _buildActionList(context),
        ],
      ),
    );
  }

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
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 30),
          ),
          const SizedBox(width: 20),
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

  Widget _buildActionList(BuildContext context) {
    // 💡 실제 명령어가 매핑된 데이터 리스트
    final List<Map<String, dynamic>> actions = [
      {'title': 'MCU REBOOT', 'command': 'MCU_REBOOT', 'desc': 'ESP32 하드웨어 재부팅', 'icon': Icons.restart_alt, 'bgColor': const Color(0xFFE1E9F8), 'iconColor': const Color(0xFF4318FF)},
      {'title': 'MCU CHECK', 'command': 'MCU_CHECK', 'desc': 'MCU 상태 및 통신 점검', 'icon': Icons.fact_check, 'bgColor': const Color(0xFFE1E9F8), 'iconColor': const Color(0xFF4318FF)},
      {'title': 'SENSOR RESET', 'command': 'SENSOR_RESET', 'desc': 'INA219 및 조도 센서 초기화', 'icon': Icons.sensors_off, 'bgColor': const Color(0xFFFFF4DE), 'iconColor': const Color(0xFFFFB547)},
      {'title': 'MOTOR RESET', 'command': 'MOTOR_RESET', 'desc': '서보 모터 초기 위치 복귀', 'icon': Icons.settings_backup_restore, 'bgColor': const Color(0xFFE2F8F0), 'iconColor': const Color(0xFF05CD99)},
      {'title': 'SUN SEARCH', 'command': 'SUN_SEARCH', 'desc': 'P&O 태양 추적 1회 강제 실행', 'icon': Icons.wb_sunny, 'bgColor': const Color(0xFFE2F8F0), 'iconColor': const Color(0xFF05CD99)},
      {'title': 'MOTOR OFF', 'command': 'MOTOR_OFF', 'desc': '저전력 대기 모드 진입', 'icon': Icons.power_settings_new, 'bgColor': const Color(0xFFE2F8F0), 'iconColor': const Color(0xFF05CD99)},
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        // 💡 개별 동작 버튼을 가진 Stateful 위젯 호출
        return ActionRowItem(actionData: action);
      },
    );
  }
}

// ---------------------------------------------------------
// 개별 리스트 아이템 위젯 (로딩 상태를 가지기 위해 StatefulWidget 사용)
// ---------------------------------------------------------
class ActionRowItem extends StatefulWidget {
  final Map<String, dynamic> actionData;

  const ActionRowItem({super.key, required this.actionData});

  @override
  State<ActionRowItem> createState() => _ActionRowItemState();
}

class _ActionRowItemState extends State<ActionRowItem> {
  bool _isLoading = false; // 버튼 로딩 상태 변수

  void _handleRunCommand() async {
    // 1. 로딩 상태 시작
    setState(() {
      _isLoading = true;
    });

    // 2. ApiService를 통해 실제 HTTP POST 요청 발송
    String command = widget.actionData['command'];
    bool isSuccess = await ApiService.sendCommand(command);

    // 3. 로딩 상태 종료
    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    // 💡 4. 중앙 로깅 서비스에 기록 추가 (새로 추가된 부분)
    final wsService = context.read<WebSocketService>();
    final title = widget.actionData['title'];

    if (isSuccess) {
      // 성공 시 일반 로그(Logs)에 파란색으로 기록
      wsService.addLog('Command Sent Success', '[$title] 명령이 기기로 전송되었습니다.');
    } else {
      // 실패 시 경고(Alerts)에 빨간색으로 기록
      wsService.addAlert('Command Failed', '[$title] 전송 실패. 기기 연결 상태를 확인하세요.', isError: true);
    }

    // 5. 결과를 SnackBar로 화면 하단에 팝업 알림 (기존 유지)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isSuccess
            ? '✅ [$title] 명령 전송 성공!'
            : '❌ 명령 전송 실패. ESP32와의 Wi-Fi 연결을 확인하세요.'),
        backgroundColor: isSuccess ? AppTheme.panelGreen : AppTheme.panelRed,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.actionData;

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
            decoration: BoxDecoration(color: data['bgColor'], shape: BoxShape.circle),
            child: Icon(data['icon'], color: data['iconColor'], size: 24),
          ),
          const SizedBox(width: 24),

          // 2. 타이틀 & 설명
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['title'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Text(data['desc'], style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
              ],
            ),
          ),

          // 3. 현재 상태 (임시)
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('현재 상태', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Text('대기 중', style: TextStyle(fontSize: 13, color: AppTheme.primaryBlue)),
              ],
            ),
          ),

          // 4. 추가 파라미터 (임시)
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

          // 5. 실행 버튼 (로딩 처리 포함)
          SizedBox(
            width: 100, // 버튼 크기 고정 (로딩 스피너로 바뀔 때 크기 안 변하게)
            height: 45,
            child: OutlinedButton(
              onPressed: _isLoading ? null : _handleRunCommand, // 로딩 중에는 클릭 방지
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: _isLoading ? Colors.grey : AppTheme.primaryBlue, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: _isLoading
                  ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryBlue)
              )
                  : const Text('RUN', style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ),
          )
        ],
      ),
    );
  }
}