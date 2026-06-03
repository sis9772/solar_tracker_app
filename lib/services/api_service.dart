import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // ESP32 SoftAP 기본 주소 및 제어용 엔드포인트
  static const String _baseUrl = 'http://192.168.4.1/api/control';

  // 제어 명령 전송 함수
  static Future<bool> sendCommand(String command) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        // C++ 팀원과 합의한 JSON 규격: {"command": "명령어"}
        body: jsonEncode({'command': command}),
      ).timeout(const Duration(seconds: 3)); // 3초 타임아웃 방어 로직

      if (response.statusCode == 200) {
        return true; // 명령 성공
      } else {
        print('명령 실패: 상태 코드 ${response.statusCode}');
        return false; // 명령 실패
      }
    } catch (e) {
      print('네트워크 에러 (ESP32 연결 확인 필요): $e');
      return false; // 와이파이 미연결 또는 타임아웃
    }
  }
}