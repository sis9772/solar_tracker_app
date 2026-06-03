import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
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
          Text('Dashboard', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 30),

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

          Text('현재 상태', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildTab('Device', isActive: true),
              const SizedBox(width: 20),
              _buildTab('electricity'),
              const SizedBox(width: 20),
              _buildTab('operation'),
            ],
          ),
          const Divider(color: Colors.grey, height: 1),
          const SizedBox(height: 30),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: _buildPanelGrid()),
              const SizedBox(width: 20),
              Expanded(flex: 4, child: _buildSensorInfoCards()),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildTab(String title, {bool isActive = false}) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            color: isActive ? AppTheme.primaryBlue : AppTheme.textSecondary,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        if (isActive)
          Container(
            margin: const EdgeInsets.only(top: 8),
            height: 2,
            width: 50,
            color: AppTheme.primaryBlue,
          )
      ],
    );
  }

  // 이전 응답의 _buildSystemAlertCard, _buildProductionChartCard,
  // _buildConsumptionChartCard, _buildPanelGrid, _buildSensorInfoCards
  // 위젯 코드가 그대로 이곳에 들어갑니다. (생략 없이 이전 코드 삽입)

  Widget _buildSystemAlertCard() {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(24),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('시스템 알림', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          SizedBox(height: 20),
          // TODO: 실제 리스트뷰 연동
        ],
      ),
    );
  }

  Widget _buildProductionChartCard() {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: const Text('생산 전력', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }

  Widget _buildConsumptionChartCard() {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: const Text('소비 전력 분석', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }

  Widget _buildPanelGrid() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1.0,
        ),
        itemCount: 9,
        itemBuilder: (context, index) => Container(color: Colors.green),
      ),
    );
  }

  Widget _buildSensorInfoCards() {
    return Container(); // 이전 센서 카드 로직 위치
  }
}