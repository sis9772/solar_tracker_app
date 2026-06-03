class PanelData {
  final double voltage; // V
  final double current; // mA
  final double power;   // W

  PanelData({required this.voltage, required this.current, required this.power});
}

class SolarData {
  final int status;       // 상태 코드 (0: 정상 등)
  final int errCode;      // 에러 코드 (0: 정상)
  final double panAngle;
  final double tiltAngle;
  final double temperature;
  final double humidity;
  final List<int> light;  // 4방향 조도 센서 값
  final List<PanelData> panels; // 3개 패널 데이터
  final DateTime timestamp;

  SolarData({
    required this.status,
    required this.errCode,
    required this.panAngle,
    required this.tiltAngle,
    required this.temperature,
    required this.humidity,
    required this.light,
    required this.panels,
    required this.timestamp,
  });

  // 총 생산 전력 (3개 패널의 합)
  double get totalPower {
    return panels.fold(0.0, (sum, panel) => sum + panel.power);
  }

  // 💡 상태 코드(int)를 UI에 띄울 문자열로 변환하는 Getter
  String get statusText {
    if (errCode != 0) return '시스템 오류 ($errCode)';
    switch (status) {
      case 0: return '정상 동작';
      case 1: return '태양 추적 중';
      case 2: return '대기 모드';
    // (C++ 팀원과 합의한 숫자에 맞춰 텍스트를 추가하면 돼)
      default: return '알 수 없음 ($status)';
    }
  }

  factory SolarData.fromJson(Map<String, dynamic> json) {
    // 1. 병렬 배열(v, c, p) 데이터 추출
    List<dynamic> vList = json['v'] ?? [0.0, 0.0, 0.0];
    List<dynamic> cList = json['c'] ?? [0.0, 0.0, 0.0];
    List<dynamic> pList = json['p'] ?? [0.0, 0.0, 0.0];

    // 2. 세 배열의 값을 조합하여 PanelData 리스트로 변환 (UI와 호환성 유지)
    List<PanelData> parsedPanels = [];
    int panelCount = vList.length;
    for (int i = 0; i < panelCount; i++) {
      parsedPanels.add(PanelData(
        voltage: (vList.length > i ? vList[i] : 0).toDouble(),
        current: (cList.length > i ? cList[i] : 0).toDouble(),
        power: (pList.length > i ? pList[i] : 0).toDouble(),
      ));
    }

    // 3. 조도 센서 데이터 파싱
    List<dynamic> lightList = json['light'] ?? [0, 0, 0, 0];

    return SolarData(
      status: json['status'] ?? 0,
      errCode: json['err_code'] ?? 0,
      panAngle: (json['pan'] ?? 0.0).toDouble(),
      tiltAngle: (json['tilt'] ?? 0.0).toDouble(),
      temperature: (json['temp'] ?? 0.0).toDouble(),   // 키 매핑: temp
      humidity: (json['humid'] ?? 0.0).toDouble(),     // 키 매핑: humid
      light: lightList.map((e) => e as int).toList(),
      panels: parsedPanels,
      timestamp: DateTime.now(),
    );
  }
}