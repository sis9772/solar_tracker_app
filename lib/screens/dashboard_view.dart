import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart'; // 💡 Provider 추가
import '../core/theme.dart';
import '../services/websocket_service.dart'; // 💡 WebSocketService 추가
import '../models/solar_data.dart'; // 💡 PanelData 모델 추가
import 'alerts_logs_view.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. 상단 차트 및 시스템 알림 영역
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildSystemAlertCard(context)),
              const SizedBox(width: 20),
              // 💡 수정: 차트 빌더에 context 전달
              Expanded(flex: 3, child: _buildProductionChartCard(context)),
              const SizedBox(width: 20),
              Expanded(flex: 2, child: _buildConsumptionChartCard(context)),
            ],
          ),
          const SizedBox(height: 40),

          // 2. 탭 메뉴 (Device, electricity, operation)
          Text('현재 상태', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildTab('Device', isActive: true),
              const SizedBox(width: 30),
              _buildTab('electricity'),
              const SizedBox(width: 30),
              _buildTab('operation'),
            ],
          ),
          const Divider(color: Color(0xFFE2E8F0), height: 1, thickness: 1),
          const SizedBox(height: 24),

          // 3. 하단 3x3 패널 및 센서 정보 영역
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 좌측 3개의 패널 그리드
              Expanded(
                flex: 3,
                child: _buildPanelGrid(context), // 💡 에러 1번 해결: (context) 추가
              ),
              const SizedBox(width: 24),

              // 우측 센서 및 상태 정보 영역
              Expanded(
                flex: 5,
                child: _buildSensorInfoCards(context), // 💡 여기도 (context) 추가
              ),
            ],
          )
        ],
      ),
    );
  }

  // --- 위젯 빌더 ---

  Widget _buildTab(String title, {bool isActive = false}) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            color: isActive ? AppTheme.primaryBlue : AppTheme.textSecondary,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        if (isActive)
          Container(
            margin: const EdgeInsets.only(top: 12),
            height: 3,
            width: 40,
            decoration: const BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(2), topRight: Radius.circular(2))
            ),
          )
      ],
    );
  }

  // 💡 시스템 알림 카드 (실시간 통합 로그 연동)
  Widget _buildSystemAlertCard(BuildContext context) {
    final wsService = context.watch<WebSocketService>();

    // 1. 알림과 로그를 하나의 리스트로 통합
    List<SystemLog> combinedLogs = [...wsService.alerts, ...wsService.logs];

    // 2. 최신 시간순으로 정렬 (내림차순)
    combinedLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    // 3. 카드 공간에 맞춰 상위 4개만 추출
    final displayLogs = combinedLogs.take(4).toList();

    return Container(
      height: 260,
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('시스템 알림', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),

          // 통합 로그 리스트 렌더링
          Expanded(
            child: displayLogs.isEmpty
                ? const Center(
                child: Text('최신 기록이 없습니다.', style: TextStyle(color: Colors.white54, fontSize: 14))
            )
                : ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayLogs.length,
              itemBuilder: (context, index) {
                final log = displayLogs[index];
                // 시간 포맷팅 (예: 09:30:05)
                final timeStr = '${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}:${log.timestamp.second.toString().padLeft(2, '0')}';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // 상태 표시 점 (에러면 빨간색, 일반이면 연두색)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: log.isError ? Colors.redAccent : AppTheme.panelGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // 로그 내용
                      Expanded(
                        child: Text(
                          log.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: log.isError ? Colors.red[100] : Colors.white,
                            fontWeight: log.isError ? FontWeight.bold : FontWeight.normal,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      // 시간 표시
                      Text(timeStr, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // 💡 생산 전력 실시간 라인 차트
  Widget _buildProductionChartCard(BuildContext context) {
    final wsService = context.watch<WebSocketService>();
    final history = wsService.dataHistory;

    // 그래프에 표시할 최대 데이터 개수 (X축)
    const int maxPoints = 10;
    List<FlSpot> spots = [];

    // 1. 데이터가 없을 때 0으로 채우기 (바닥을 기는 그래프)
    if (history.isEmpty) {
      for (int i = 0; i < maxPoints; i++) {
        spots.add(FlSpot(i.toDouble(), 0));
      }
    } else {
      // 2. 데이터가 있을 때 최근 데이터 10개 추출
      if (history.length >= maxPoints) {
        var recent = history.sublist(history.length - maxPoints);
        for (int i = 0; i < maxPoints; i++) {
          spots.add(FlSpot(i.toDouble(), recent[i].totalPower));
        }
      } else {
        // 데이터가 10개 미만이면 왼쪽은 0으로 채우고 오른쪽에 데이터 배치
        int padCount = maxPoints - history.length;
        for (int i = 0; i < padCount; i++) {
          spots.add(FlSpot(i.toDouble(), 0));
        }
        for (int i = 0; i < history.length; i++) {
          spots.add(FlSpot((padCount + i).toDouble(), history[i].totalPower));
        }
      }
    }

    // Y축 최대값 동적 계산 (최소 5W 보장)
    double maxY = 5.0;
    for (var spot in spots) {
      if (spot.y > maxY) maxY = spot.y + 2.0; // 데이터보다 여유 있게 공간 확보
    }

    return Container(
      height: 260,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('생산 전력 추세', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary)),
          const SizedBox(height: 20),
          Expanded(
            child: LineChart(
              LineChartData(
                minY: 0, // 💡 바닥을 0으로 고정
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.2), strokeWidth: 1, dashArray: [5, 5]),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) => Text('${value.toInt()}W', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
                    ),
                  ),
                  bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), // X축 텍스트 숨김
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true, // 곡선 처리
                    color: AppTheme.panelGreen,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false), // 꼭짓점 점 숨기기
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [AppTheme.panelGreen.withOpacity(0.3), Colors.transparent],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
              // 애니메이션 지속 시간 설정 (데이터가 들어올 때 부드럽게 꿀렁임)
              curve: Curves.easeInOut,
              duration: const Duration(milliseconds: 500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsumptionChartCard(BuildContext context) {
    return Container(
      height: 260,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('소비 전력 분석', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary)),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 4,
                      centerSpaceRadius: 20, // 도넛 모양 굵기 조절
                      sections: [
                        PieChartSectionData(color: const Color(0xFF2B3674), value: 30, title: '30%', radius: 40, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        PieChartSectionData(color: Colors.orange, value: 15, title: '15%', radius: 45, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        PieChartSectionData(color: const Color(0xFFB1B8D0), value: 35, title: '35%', radius: 40, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        PieChartSectionData(color: Colors.purpleAccent, value: 20, title: '20%', radius: 40, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                // 파이 차트 우측 범례 (Legend)
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _legendItem(const Color(0xFF2B3674), 'Motor'),
                      const SizedBox(height: 8),
                      _legendItem(Colors.orange, 'MCU'),
                      const SizedBox(height: 8),
                      _legendItem(Colors.purpleAccent, 'Sensor'),
                      const SizedBox(height: 8),
                      _legendItem(const Color(0xFFB1B8D0), 'Others'),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 파이 차트 범례 아이템 헬퍼
  Widget _legendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // 💡 패널 그리드 (실시간 데이터 연동)
  Widget _buildPanelGrid(BuildContext context) {
    // 💡 에러 2번, 3번 해결: 상단에 provider import를 추가하여 해결됨
    final wsService = context.watch<WebSocketService>();
    final currentData = wsService.currentData;

    // 데이터가 없으면 임시로 3개의 0 데이터 생성
    final panels = currentData?.panels ?? [
      PanelData(voltage: 0, current: 0, power: 0),
      PanelData(voltage: 0, current: 0, power: 0),
      PanelData(voltage: 0, current: 0, power: 0),
    ];

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 0,
              mainAxisSpacing: 0,
              childAspectRatio: 0.8,
            ),
            itemCount: panels.length, // 실제 들어온 패널 개수(3개)
            itemBuilder: (context, index) {
              final panel = panels[index];
              List<Color> colors = [AppTheme.panelGreen, const Color(0xFFA3D30C), const Color(0xFFE87A14)];
              Color bgColor = colors[index % colors.length];

              return Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.0),
                ),
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text('Panel ${index + 1}', style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('${panel.power.toStringAsFixed(2)} W', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                    const SizedBox(height: 6),
                    Text('${panel.voltage.toStringAsFixed(1)} V\n${panel.current.toStringAsFixed(0)} mA',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.3)
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // 💡 우측 센서 정보 카드 (실시간 데이터 연동)
  Widget _buildSensorInfoCards(BuildContext context) {
    final wsService = context.watch<WebSocketService>();
    final currentData = wsService.currentData;

    final String tiltStr = currentData != null ? '${currentData.tiltAngle.toStringAsFixed(1)}°' : '--°';
    final String tempStr = currentData != null ? '${currentData.temperature.toStringAsFixed(1)} °C' : '-- °C';
    final String panStr = currentData != null ? '${currentData.panAngle.toStringAsFixed(1)}°' : '--°';
    final String humStr = currentData != null ? '${currentData.humidity.toStringAsFixed(1)} %' : '-- %';
    final String powerStr = currentData != null ? '${currentData.totalPower.toStringAsFixed(2)} W' : '-- W';
    final String energyStr = '${wsService.totalEnergyWh.toStringAsFixed(2)} Wh';

    // 💡 에러 해결 부분: .status 대신 .statusText를 사용합니다.
    final String statusStr = currentData?.statusText ?? '연결 대기';

    return Column(
      children: [
        Row(
          children: [
            Expanded(flex: 1, child: _buildInfoCard('(극각/양각, Elevation)', tiltStr)),
            const SizedBox(width: 16),
            Expanded(flex: 1, child: _buildInfoCard('온도', tempStr)),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _buildTotalPowerCard(energyStr, powerStr)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(flex: 1, child: _buildInfoCard('(방위각, Azimuth)', panStr)),
            const SizedBox(width: 16),
            Expanded(flex: 1, child: _buildInfoCard('습도', humStr)),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _buildStatusCard(statusStr)), // 💡 statusStr 변수 전달
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard(String title, String value) {
    return Container(
      height: 130,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildTotalPowerCard(String totalEnergy, String currentPower) {
    return Container(
      height: 130,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              const Text('총 생산 전력', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
              const SizedBox(width: 8),
              Text('현재 생산 전력', style: TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
          const Spacer(),
          Text(totalEnergy, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          const SizedBox(height: 4),
          Text(currentPower, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildStatusCard(String status) {
    return Container(
      height: 130,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('현재 상태', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          const Spacer(),
          Row(
            children: [
              Text(status, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              const SizedBox(width: 12),
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: status == '연결 대기' ? Colors.grey : AppTheme.panelGreen,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}