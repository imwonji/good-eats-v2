import 'package:flutter/foundation.dart';

/// 앱 설정 (학습용 스위치). 그룹 상태와 섞지 않으려고 GroupViewModel과 나눴다.
class SettingsViewModel extends ChangeNotifier {
  /// 다크패턴 예시는 기본 꺼짐. ⋮ 메뉴에서 켤 때만 화면④에 보인다 (가이드 단계 8).
  bool _showDarkPattern = false;
  bool get showDarkPattern => _showDarkPattern;

  void setShowDarkPattern(bool value) {
    if (_showDarkPattern == value) return;
    _showDarkPattern = value;
    notifyListeners();
  }
}
