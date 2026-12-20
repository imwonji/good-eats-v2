import 'dart:convert';

import 'package:http/http.dart' as http;

/// 데모 날에 비가 안 오면: --dart-define=FORCE_RAIN=true
const bool kForceRain = bool.fromEnvironment('FORCE_RAIN');

/// Open-Meteo (키 필요 없음)로 신촌의 현재 날씨가 비인지 확인한다.
/// 실패하면 false → 날씨 없이 정상 동작 (docs/goal.md 4장).
class WeatherRepository {
  final http.Client _http;
  WeatherRepository({http.Client? client}) : _http = client ?? http.Client();

  static const double _lat = 37.5598; // 신촌역
  static const double _lon = 126.9425;

  /// WMO 날씨 코드: 61~65 비, 80~82 소나기
  static bool isRainCode(int code) =>
      (code >= 61 && code <= 65) || (code >= 80 && code <= 82);

  Future<bool> isRaining() async {
    if (kForceRain) return true;
    try {
      final uri = Uri.parse('https://api.open-meteo.com/v1/forecast'
          '?latitude=$_lat&longitude=$_lon&current=weather_code');
      final res = await _http.get(uri).timeout(const Duration(seconds: 4));
      if (res.statusCode != 200) return false;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final code = (json['current']?['weather_code'] as num?)?.toInt();
      return code != null && isRainCode(code);
    } catch (_) {
      return false; // 날씨는 보너스 기능: 실패해도 앱은 그대로
    }
  }
}
