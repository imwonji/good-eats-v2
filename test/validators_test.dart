import 'package:flutter_test/flutter_test.dart';
import 'package:good_eats/model/validators.dart';

void main() {
  group('이름 1~10자', () {
    test('빈 값 · 공백만 → 오류', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('   '), isNotNull);
    });
    test('11자 → 오류, 10자 → 통과', () {
      expect(Validators.name('가나다라마바사아자차카'), isNotNull);
      expect(Validators.name('가나다라마바사아자차'), isNull);
    });
    test('멤버 이름 중복 → 오류', () {
      expect(Validators.memberName('지민', ['지민', '민준', '지민']), isNotNull);
      expect(Validators.memberName('민준', ['지민', '민준', '서연']), isNull);
    });
  });

  test('음식 종류 최소 1개', () {
    expect(Validators.cuisines({}), isNotNull);
    expect(Validators.cuisines({'한식'}), isNull);
  });

  test('예산 5,000~50,000원 (경계값 포함)', () {
    expect(Validators.budget('4999'), isNotNull);
    expect(Validators.budget('5000'), isNull);
    expect(Validators.budget('50000'), isNull);
    expect(Validators.budget('50001'), isNotNull);
    expect(Validators.budget('abc'), isNotNull);
    expect(Validators.budget(''), isNotNull);
  });

  test('거리 0.1~3km (경계값 포함)', () {
    expect(Validators.distance('0.05'), isNotNull);
    expect(Validators.distance('0.1'), isNull);
    expect(Validators.distance('3'), isNull);
    expect(Validators.distance('3.1'), isNotNull);
    expect(Validators.distance('1.2.3'), isNotNull);
  });
}
