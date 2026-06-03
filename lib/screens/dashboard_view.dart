import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart'; // 차트가 필요할 때 사용 (현재 틀만 잡혀있음)
import '../core/theme.dart';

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
              Expanded(flex: 2, child: _buildSystemAlertCard()),
              const SizedBox(width: 20),
              Expanded(flex: 3, child: _buildProductionChartCard()),
              const SizedBox(width: 20),
              Expanded(flex: 2, child: _buildConsumptionChartCard()),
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
          // 스크롤 뷰 내에서 높이 충돌이 나지 않도록 Row의 기본 start 정렬을 사용합니다.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 좌측 3x3 패널 그리드
              Expanded(
                flex: 3,
                child: _buildPanelGrid(),
              ),
              const SizedBox(width: 24),

              // 우측 센서 및 상태 정보 영역
              Expanded(
                flex: 8,
                child: _buildSensorInfoCards(),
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

  Widget _buildSystemAlertCard() {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(24),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('시스템 알림', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 20),
          // 추후 ListView 연동 예정
          Text('SUN TRACKING\nCONNECTION CHECK\nESP32 CONNECT', style: TextStyle(color: Colors.white70, height: 2.0)),
        ],
      ),
    );
  }

  Widget _buildProductionChartCard() {
    return Container(
      height: 260,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: const Text('생산 전력', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary)),
    );
  }

  Widget _buildConsumptionChartCard() {
    return Container(
      height: 260,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]
      ),
      child: const Text('소비 전력 분석', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.textPrimary)),
    );
  }

  Widget _buildPanelGrid() {
    return Container(
      // 패널이 너무 꽉 차서 커 보이는 것을 막기 위해 안쪽 여백을 넉넉히 줍니다.
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4)
            )
          ]
      ),
      child: Center(
        child: AspectRatio(
          aspectRatio: 1.0, // 항상 정사각형 비율 유지
          // 바깥쪽 전체 모서리만 둥글게 깎아줍니다 (하나의 덩어리처럼 보이게 함)
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 0, // 💡 좌우 간격 0으로 연결
                mainAxisSpacing: 0,  // 💡 상하 간격 0으로 연결
                childAspectRatio: 1.0,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                // 인덱스별 색상 배분
                Color bgColor = AppTheme.panelGreen;
                if (index > 2) bgColor = const Color(0xFFA3D30C);
                if (index > 5) bgColor = const Color(0xFFE87A14);
                if (index == 8) bgColor = AppTheme.panelRed;

                return Container(
                  decoration: BoxDecoration(
                    color: bgColor,
                    // 💡 개별 박스의 둥근 모서리는 제거하고, 대신 얇은 흰색 선을 넣어 패널 셀을 구분합니다.
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.0),
                  ),
                  // 박스 크기가 작아질 것을 대비해 패딩과 폰트 사이즈를 소폭 조절했습니다.
                  padding: const EdgeInsets.all(8.0),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center, // 가운데 정렬로 통일감 부여
                    children: [
                      Text('0.49 W', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
                      SizedBox(height: 4),
                      Text('4.9 V\n100 mA', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 14, height: 1.2)),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSensorInfoCards() {
    return Column(
      children: [
        // 첫 번째 줄 (고도각 / 온도 / 총 생산 전력)
        Row(
          children: [
            Expanded(flex: 1, child: _buildInfoCard('(극각/양각, Elevation)', '40°')),
            const SizedBox(width: 16),
            Expanded(flex: 1, child: _buildInfoCard('온도', '27 °C')),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _buildTotalPowerCard()),
          ],
        ),
        const SizedBox(height: 16),
        // 두 번째 줄 (방위각 / 습도 / 현재 상태)
        Row(
          children: [
            Expanded(flex: 1, child: _buildInfoCard('(방위각, Azimuth)', '140°')),
            const SizedBox(width: 16),
            Expanded(flex: 1, child: _buildInfoCard('습도', '65 %')),
            const SizedBox(width: 16),
            Expanded(flex: 2, child: _buildStatusCard()),
          ],
        ),

      ],
    );
  }

  // 그리드 밸런스를 위한 고정 높이(height: 130) 부여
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

  Widget _buildTotalPowerCard() {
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
              Text('현재 생산 전력', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
            ],
          ),
          const Spacer(),
          const Text('92 Wh', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          const SizedBox(height: 4),
          const Text('4.1 W', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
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
              const Text('전력 생산 중', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              const SizedBox(width: 12),
              Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                  color: AppTheme.panelGreen,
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