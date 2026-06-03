import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart'; // 차트 구현용
import '../core/theme.dart';
import 'side_bar.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // 1. 좌측 사이드바 (고정 너비)
          const SidebarWidget(),

          // 2. 우측 메인 콘텐츠 영역
          Expanded(
            child: Column(
              children: [
                // 2-1. 상단 헤더 (검색, 아이콘 등)
                const HeaderWidget(),

                // 2-2. 스크롤 가능한 대시보드 내용
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 상단 차트 및 알림 영역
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
                        const SizedBox(height: 30),

                        // 탭바 뼈대 (현재 상태)
                        Text('현재 상태', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 10),
                        const Divider(),

                        const SizedBox(height: 20),

                        // 하단 패널 상태 및 센서 데이터 영역
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 3x3 패널 상태 그리드
                            Expanded(flex: 3, child: _buildPanelGrid()),
                            const SizedBox(width: 20),
                            // 우측 센서 및 종합 정보 카드
                            Expanded(flex: 4, child: _buildSensorInfoCards()),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 위젯 빌더 (차트 및 틀) ---

  Widget _buildSystemAlertCard() {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('시스템 알림', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          // TODO: ListView로 알림 리스트 구현
        ],
      ),
    );
  }

  // 생산 전력 뼈대 (fl_chart 적용)
  Widget _buildProductionChartCard() {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('생산 전력', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 20),
          Expanded(
            // TODO: BarChart와 LineChart를 겹치거나 세부 데이터 바인딩
            child: BarChart(
              BarChartData(
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(show: false),
                barGroups: [
                  BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 5, color: Colors.blue)]),
                  BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 6, color: Colors.blue)]),
                  BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 4, color: Colors.blue)]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 소비 전력 뼈대 (PieChart 적용)
  Widget _buildConsumptionChartCard() {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('소비 전력 분석', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 30,
                sections: [
                  PieChartSectionData(color: Colors.blue[900], value: 30, title: 'MOTOR', radius: 50),
                  PieChartSectionData(color: Colors.orange, value: 15, title: 'MCU', radius: 50),
                  PieChartSectionData(color: Colors.purpleAccent, value: 20, title: 'SENSOR', radius: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 하단 3x3 패널 컬러 그리드 뼈대
  Widget _buildPanelGrid() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 1.0,
        ),
        itemCount: 9,
        itemBuilder: (context, index) {
          // 인덱스에 따라 색상 임시 지정 (Figma 유사하게)
          Color bgColor = AppTheme.panelGreen;
          if (index > 2) bgColor = Colors.lime;
          if (index > 5) bgColor = Colors.orange;
          if (index == 8) bgColor = AppTheme.panelRed;

          return Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(8.0),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('0.49 W', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                Text('4.9 V\n100 mA', style: TextStyle(color: Colors.white70, fontSize: 10)),
              ],
            ),
          );
        },
      ),
    );
  }

  // 패널 우측의 센서 및 상태 정보 카드 뼈대
  Widget _buildSensorInfoCards() {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _infoCard('온도', '27 °C'),
        _infoCard('습도', '65 %'),
        _infoCard('(방위각, Azimuth)', '140°'),
        _infoCard('(고도각, Elevation)', '40°'),
        // TODO: 남은 총 생산전력, 현재 상태 카드 등 추가 구현
      ],
    );
  }

  Widget _infoCard(String title, String value) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }
}