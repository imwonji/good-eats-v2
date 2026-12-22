import 'package:flutter_test/flutter_test.dart';
import 'package:good_eats/model/group.dart';
import 'package:good_eats/viewmodel/group_view_model.dart';

import 'fakes.dart';

void main() {
  late FakeGroupRepository groups;
  late FakeRestaurantRepository restaurants;
  late FakeWeatherRepository weather;
  late GroupViewModel vm;

  setUp(() async {
    groups = FakeGroupRepository();
    restaurants = FakeRestaurantRepository();
    weather = FakeWeatherRepository();
    vm = GroupViewModel(groups: groups, restaurants: restaurants, weather: weather);
    await vm.createGroup('금요일팟', ['원호', '민준', '서연']);
    await vm.candidatesFuture;
  });

  test('ViewModel 테스트 1: 취향을 넣으면 순위가 바뀌고, 조건 밖 식당은 빠진다', () async {
    // 취향 없음 → 모든 식당 0점, 가까운 순
    expect(vm.ranked.map((s) => s.id), [1, 2, 3, 4]);

    var notified = 0;
    vm.addListener(() => notified++);

    // 원호 · 민준: 일식, 예산 12,000원, 1km
    const japanese = Preference(cuisines: {'일식'}, budget: 12000, maxDistanceKm: 1.0);
    await vm.savePreference('원호', japanese);
    await vm.savePreference('민준', japanese);

    expect(notified, 2, reason: '저장할 때마다 화면에 알림');
    expect(groups.calls.where((c) => c.startsWith('PATCH /groups')).length, 2);

    final ranked = vm.ranked;
    expect(ranked.first.restaurant.name, '라멘', reason: '일식 + 예산 + 거리 모두 맞음');
    expect(ranked.first.score, 10); // 2명 × (3 + 1 + 1)
    expect(ranked.first.cuisineFans, ['원호', '민준']);
    expect(ranked.map((s) => s.id), isNot(contains(4)),
        reason: '스시는 25,000원 · 1.6km → 누구의 예산/거리에도 안 맞아 빠짐');
    expect(ranked.map((s) => s.id), isNot(contains(3)),
        reason: '파스타는 15,000원 → 누구의 예산에도 안 맞아 빠짐');
  });

  test('ViewModel 테스트 2: 최다 득표가 결과, 동점이면 취향 점수가 높은 곳, 재투표는 PATCH', () async {
    await vm.savePreference('원호',
        const Preference(cuisines: {'일식'}, budget: 12000, maxDistanceKm: 1.0));
    await vm.savePreference('민준',
        const Preference(cuisines: {'한식'}, budget: 12000, maxDistanceKm: 1.0));
    await vm.savePreference('서연',
        const Preference(cuisines: {'일식'}, budget: 12000, maxDistanceKm: 1.0));
    expect(vm.winner, isNull, reason: '투표 전에는 결과 없음');

    // 1:1 동점 → 라멘(일식 2명, 12점)이 순두부(한식 1명, 9점)보다 점수 높음
    await vm.vote('원호', 1); // 순두부
    await vm.vote('민준', 2); // 라멘
    expect(vm.votesFor(1), 1);
    expect(vm.votesFor(2), 1);
    expect(vm.winner!.restaurant.name, '라멘');

    // 원호가 마음을 바꿈 → 새 표가 아니라 PATCH, 표 수는 그대로 2
    await vm.vote('원호', 2);
    expect(groups.calls, contains('PATCH /votes/1'));
    expect(vm.totalVotes, 2);
    expect(vm.votesFor(2), 2);
    expect(vm.allVoted, isFalse);

    await vm.vote('서연', 1);
    expect(vm.allVoted, isTrue);
    expect(vm.winner!.restaurant.name, '라멘'); // 2표 vs 1표

    await vm.resetVotes();
    expect(vm.totalVotes, 0);
    expect(groups.calls.where((c) => c.startsWith('DELETE')).length, 3);
  });

  test('비 오는 날: 0.5km 이내 식당이 +2점 올라온다', () async {
    weather.raining = true;
    vm.reloadCandidates();
    await vm.candidatesFuture;
    await vm.savePreference('원호',
        const Preference(cuisines: {'일식'}, budget: 12000, maxDistanceKm: 1.0));
    // 라멘(일식 3+1+1=5, 0.6km) vs 순두부(0+1+1+비2=4, 0.3km)
    final ramen = vm.scoredById(2)!;
    final tofu = vm.scoredById(1)!;
    expect(tofu.rainBoost, isTrue);
    expect(ramen.rainBoost, isFalse);
    expect(tofu.score, 4);
  });

  test('서버가 꺼져 있으면 후보 Future가 오류로 끝난다 (FutureBuilder 오류 상태)', () async {
    restaurants.fail = true;
    vm.reloadCandidates();
    await expectLater(vm.candidatesFuture, throwsException);
  });
}
