/// Form 입력 검증 규칙 (docs/goal.md 3장 "Form · 입력 검증").
/// 화면은 이 함수만 부르고, 규칙은 여기 한 곳에만 둔다 → 테스트도 여기만 본다.
class Validators {
  static const int nameMax = 10;
  static const int budgetMin = 5000;
  static const int budgetMax = 50000;
  static const double distanceMin = 0.1;
  static const double distanceMax = 3.0;
  static const int membersMin = 2;
  static const int membersMax = 6;

  /// 그룹 이름 · 멤버 이름: 공백 제외 1~10자.
  static String? name(String? value, {String label = '이름'}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$label을(를) 입력하세요';
    if (v.length > nameMax) return '$label은(는) $nameMax자 이하로 입력하세요';
    return null;
  }

  /// 멤버 이름: 이름 규칙 + 같은 그룹 안에서 중복 금지.
  static String? memberName(String? value, List<String> allNames) {
    final basic = name(value, label: '멤버 이름');
    if (basic != null) return basic;
    final v = value!.trim();
    final same = allNames.where((n) => n.trim() == v).length;
    if (same > 1) return '같은 이름이 이미 있어요';
    return null;
  }

  /// 음식 종류: 최소 1개.
  static String? cuisines(Set<String>? value) {
    if (value == null || value.isEmpty) return '음식 종류를 1개 이상 고르세요';
    return null;
  }

  /// 예산: 숫자, 5,000~50,000원.
  static String? budget(String? value) {
    final v = (value ?? '').replaceAll(',', '').trim();
    if (v.isEmpty) return '예산을 입력하세요';
    final n = int.tryParse(v);
    if (n == null) return '숫자만 입력하세요';
    if (n < budgetMin || n > budgetMax) {
      return '예산은 5,000~50,000원 사이로 입력하세요';
    }
    return null;
  }

  /// 거리: 숫자, 0.1~3km.
  static String? distance(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return '거리를 입력하세요';
    final n = double.tryParse(v);
    if (n == null) return '숫자만 입력하세요 (예: 0.8)';
    if (n < distanceMin || n > distanceMax) {
      return '거리는 0.1~3km 사이로 입력하세요';
    }
    return null;
  }
}
