import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/solar_data.dart';
import '../screens/alerts_logs_view.dart';

class WebSocketService extends ChangeNotifier {
  // ESP32의 SoftAP 기본 IP 및 WebSocket 엔드포인트
  final String _wsUrl = 'ws://192.168.4.1/ws';
  WebSocketChannel? _channel;

  bool _isConnected = false;
  bool get isConnected => _isConnected;

  // 1. 현재 실시간 데이터 (대시보드 표시용)
  SolarData? _currentData;
  SolarData? get currentData => _currentData;

  // 2. 누적 데이터 리스트 (Statistics 차트 표시용)
  final List<SolarData> _dataHistory = [];
  List<SolarData> get dataHistory => _dataHistory;

  // 총 누적 생산 전력량 (간단한 적산 로직 예시)
  double _totalEnergyWh = 0.0;
  double get totalEnergyWh => _totalEnergyWh;

  final List<SystemLog> _logs = [];
  final List<SystemLog> _alerts = [];

  List<SystemLog> get logs => _logs.reversed.toList();     // 최신순 정렬
  List<SystemLog> get alerts => _alerts.reversed.toList(); // 최신순 정렬

  int _lastErrCode = 0; // 에러 중복 기록 방지용

  // 💡 로그/알림 추가 헬퍼 함수
  void addLog(String title, String desc) {
    _logs.add(SystemLog(timestamp: DateTime.now(), title: title, description: desc));
    if (_logs.length > 100) _logs.removeAt(0); // 메모리 관리 (최대 100개)
    notifyListeners();
  }

  void addAlert(String title, String desc, {bool isError = true}) {
    _alerts.add(SystemLog(timestamp: DateTime.now(), title: title, description: desc, isError: isError));
    if (_alerts.length > 50) _alerts.removeAt(0); // 메모리 관리 (최대 50개)
    notifyListeners();
  }

  // 웹소켓 연결 시작
  void connect() {
    if (_isConnected) return;

    try {
      _channel = WebSocketChannel.connect(Uri.parse(_wsUrl));
      _isConnected = true;
      notifyListeners();

      // ... _channel!.stream.listen 내부 수정 ...
      _channel!.stream.listen(
            (message) {
          final jsonData = jsonDecode(message);
          final newData = SolarData.fromJson(jsonData);

          _currentData = newData;
          _dataHistory.add(newData);
          _totalEnergyWh += (newData.totalPower / 3600);

          // 💡 에러 코드 감지 로직 추가
          if (newData.errCode != 0 && newData.errCode != _lastErrCode) {
            addAlert('System Error Detected', 'Error Code: ${newData.errCode}', isError: true);
          } else if (newData.errCode == 0 && _lastErrCode != 0) {
            addLog('System Recovered', '에러 상태가 해제되었습니다.');
          }
          _lastErrCode = newData.errCode;

          if (_dataHistory.length > 10000) _dataHistory.removeAt(0);
          notifyListeners();
        },

        onDone: () => _handleDisconnect(),
        onError: (error) => _handleDisconnect(),
      );
    } catch (e) {
      _handleDisconnect();
    }
  }

  // 연결 해제 처리
  void _handleDisconnect() {
    _isConnected = false;
    _channel?.sink.close();
    notifyListeners();

    // 필요하다면 여기서 Future.delayed를 사용해 재연결 로직을 넣을 수 있습니다.
  }

  // Device 페이지에서 제어 명령을 보낼 때 사용할 메서드
  void sendCommand(String command, {Map<String, dynamic>? params}) {
    if (_isConnected && _channel != null) {
      final request = {
        'action': command,
        if (params != null) 'params': params,
      };
      _channel!.sink.add(jsonEncode(request));
    } else {
      print("웹소켓이 연결되어 있지 않아 명령을 보낼 수 없습니다.");
    }
  }

  @override
  void dispose() {
    _channel?.sink.close();
    super.dispose();
  }
}