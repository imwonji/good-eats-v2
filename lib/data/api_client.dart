import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// json-server 주소.
/// - 같은 PC의 Chrome / Windows: http://localhost:3000 (기본값)
/// - 실기기(아이폰 Safari, 안드로이드 폰): 노트북의 와이파이 IP
///   flutter run --dart-define=API_BASE=http://192.168.0.12:3000
/// - 안드로이드 에뮬레이터: http://10.0.2.2:3000
const String apiBase =
    String.fromEnvironment('API_BASE', defaultValue: 'http://localhost:3000');

/// 서버 오류를 화면에서 읽기 쉬운 문장으로 바꾸기 위한 예외.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

/// HTTP 한 곳. Repository만 이 클래스를 안다 (화면은 모름).
class ApiClient {
  final String baseUrl;
  final http.Client _http;
  final Duration timeout;

  ApiClient({
    this.baseUrl = apiBase,
    http.Client? client,
    this.timeout = const Duration(seconds: 5),
  }) : _http = client ?? http.Client();

  Uri _uri(String path) => Uri.parse('$baseUrl/$path');

  static const _jsonHeaders = {'Content-Type': 'application/json'};

  Future<dynamic> get(String path) =>
      _send(() => _http.get(_uri(path)), 'GET $path');

  Future<dynamic> post(String path, Map<String, dynamic> body) => _send(
      () => _http.post(_uri(path),
          headers: _jsonHeaders, body: jsonEncode(body)),
      'POST $path');

  Future<dynamic> patch(String path, Map<String, dynamic> body) => _send(
      () => _http.patch(_uri(path),
          headers: _jsonHeaders, body: jsonEncode(body)),
      'PATCH $path');

  Future<dynamic> delete(String path) =>
      _send(() => _http.delete(_uri(path)), 'DELETE $path');

  Future<dynamic> _send(
      Future<http.Response> Function() request, String what) async {
    try {
      final res = await request().timeout(timeout);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw ApiException('서버 응답 오류 ${res.statusCode} ($what)');
      }
      if (res.bodyBytes.isEmpty) return null;
      return jsonDecode(utf8.decode(res.bodyBytes));
    } on TimeoutException {
      throw ApiException('서버가 ${timeout.inSeconds}초 안에 답하지 않았어요. '
          'json-server가 켜져 있는지 확인하세요.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('서버에 연결할 수 없어요 ($baseUrl). '
          'json-server 실행과 와이파이를 확인하세요.');
    }
  }
}
