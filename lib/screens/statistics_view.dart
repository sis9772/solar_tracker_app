import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/theme.dart';

class StatisticsView extends StatelessWidget {
  const StatisticsView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Statistics', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 30),

          // 1. 첫 번째 섹션 타이틀
          const Text(
            '발전량 추이 (Generation History)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 16),

          // 1-1. 상단 차트 영역 (라인 차트 + 싱글 바 차트)
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildLineChartCard(),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 1,
                child: _buildHighlightBarChartCard(),
              ),
            ],
          ),
          const SizedBox(height: 40),

          // 2. 두 번째 섹션 타이틀 영역
          Row(
            children: [
              const Expanded(
                flex: 2,
                child: Text(
                  '생산 및 소비 전력 개요',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 1,
                child: const Text(
                  '전력 소비 통계',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 2-1. 하단 차트 영역 (그룹 바 차트 + 파이 차트)
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildGroupedBarChartCard(),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 1,
                child: _buildPieChartCard(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- 차트 위젯 빌더 ---

  // 부드러운 곡선과 그라데이션이 들어간 라인 차트
  Widget _buildLineChartCard() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.2), strokeWidth: 1, dashArray: [5, 5]),
          ),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  const months = ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', 'Jan'];
                  if (value.toInt() >= 0 && value.toInt() < months.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(months[value.toInt()], style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text('${value.toInt()}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12));
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: const [
                FlSpot(0, 100), FlSpot(1, 300), FlSpot(2, 250),
                FlSpot(3, 450), FlSpot(4, 750), FlSpot(5, 200),
                FlSpot(6, 600),
              ],
              isCurved: true,
              color: AppTheme.primaryBlue,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [AppTheme.primaryBlue.withOpacity(0.3), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 특정 달(최대 발전량)을 하이라이트하는 바 차트
  Widget _buildHighlightBarChartCard() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.topRight,
            child: Text('12,500 Wh', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary)),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const labels = ['Aug', 'Sep', 'Oct', 'Nov', 'Dec', 'Jan'];
                        if (value.toInt() >= 0 && value.toInt() < labels.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(labels[value.toInt()], style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _makeSingleBar(0, 5, isHighlight: false),
                  _makeSingleBar(1, 8, isHighlight: false),
                  _makeSingleBar(2, 5, isHighlight: false),
                  _makeSingleBar(3, 3, isHighlight: false),
                  _makeSingleBar(4, 10, isHighlight: true), // 하이라이트 (Dec)
                  _makeSingleBar(5, 6, isHighlight: false),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 생산(파랑) vs 소비(노랑/주황) 그룹 바 차트
  Widget _buildGroupedBarChartCard() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 범례 (Legend)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('생산량 7,560 Wh & 소비량 5,420 Wh (이번 주)', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              Row(
                children: [
                  _legendItem(AppTheme.primaryBlue, '생산'),
                  const SizedBox(width: 12),
                  _legendItem(Colors.orange, '소비'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(days[value.toInt()], style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _makeGroupBar(0, 6, 9),
                  _makeGroupBar(1, 4, 7),
                  _makeGroupBar(2, 4, 5),
                  _makeGroupBar(3, 8, 5),
                  _makeGroupBar(4, 6, 8),
                  _makeGroupBar(5, 5, 4),
                  _makeGroupBar(6, 7, 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 파이 차트 (대시보드와 유사하게 상세 소비 비율량 표시)
  Widget _buildPieChartCard() {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: PieChart(
        PieChartData(
          sectionsSpace: 4,
          centerSpaceRadius: 0,
          sections: [
            PieChartSectionData(color: const Color(0xFF2B3674), value: 30, title: '30%\nMotor', radius: 100, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            PieChartSectionData(color: Colors.orange, value: 15, title: '15%\nMCU', radius: 110, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            PieChartSectionData(color: AppTheme.primaryBlue, value: 35, title: '35%\nOthers', radius: 100, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            PieChartSectionData(color: Colors.purpleAccent, value: 20, title: '20%\nSensor', radius: 100, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // --- 유틸리티 및 스타일 메서드 ---

  // 공통 카드 배경 스타일
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
    );
  }

  // 범례 표시용 위젯
  Widget _legendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      ],
    );
  }

  // 싱글 바 차트 데이터 생성기
  BarChartGroupData _makeSingleBar(int x, double y, {required bool isHighlight}) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: isHighlight ? const Color(0xFF05CD99) : const Color(0xFFF1F5F9),
          width: 25,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }

  // 그룹 바 차트 데이터 생성기 (생산 vs 소비)
  BarChartGroupData _makeGroupBar(int x, double y1, double y2) {
    return BarChartGroupData(
      x: x,
      barsSpace: 8,
      barRods: [
        BarChartRodData(toY: y1, color: AppTheme.primaryBlue, width: 15, borderRadius: BorderRadius.circular(4)),
        BarChartRodData(toY: y2, color: Colors.orange, width: 15, borderRadius: BorderRadius.circular(4)),
      ],
    );
  }
}