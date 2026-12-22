import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_eats/ui/restaurant_detail_page.dart';
import 'package:good_eats/viewmodel/group_view_model.dart';
import 'package:good_eats/viewmodel/settings_view_model.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

/// 사용자 A 리뷰: "누가 투표할지 골라야 해서 막힌다" → 무작위 순서로 다음 차례를 자동으로 고른다
const names = ['지민', '민준', '서연', '도윤'];

Future<GroupViewModel> _vm({int seed = 1}) async {
  final vm = GroupViewModel(
    groups: FakeGroupRepository(),
    restaurants: FakeRestaurantRepository(),
    weather: FakeWeatherRepository(),
    random: Random(seed),
  );
  await vm.createGroup('금요일팟', names);
  await vm.candidatesFuture;
  return vm;
}

void main() {
  test('차례는 한 사람에 한 번씩 돌고, 모두 투표하면 끝난다', () async {
    final vm = await _vm();
    final order = <String>[];
    while (vm.nextVoter != null) {
      order.add(vm.nextVoter!);
      await vm.vote(vm.nextVoter!, 1);
    }
    expect(order.toSet(), names.toSet());
    expect(order.length, names.length, reason: '두 번 나오는 사람 없음');
    expect(vm.allVoted, isTrue);
  });

  test('순서는 무작위로 섞인다 (시작값이 다르면 순서가 달라짐)', () async {
    final orders = <String>{};
    for (var seed = 0; seed < 10; seed++) {
      final vm = await _vm(seed: seed);
      final order = <String>[];
      while (vm.nextVoter != null) {
        order.add(vm.nextVoter!);
        await vm.vote(vm.nextVoter!, 1);
      }
      orders.add(order.join(','));
    }
    expect(orders.length, greaterThan(1));
  });

  testWidgets('이름을 고르지 않아도 차례인 사람이 투표하고, 다음 사람으로 넘어간다', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final vm = await _vm();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: vm),
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
      ],
      child: const MaterialApp(home: RestaurantDetailPage(restaurantId: 1)),
    ));
    await tester.pumpAndSettle();

    final first = vm.nextVoter!;
    expect(find.text('$first님 차례예요'), findsOneWidget);

    await tester.tap(find.byKey(const Key('voteButton')));
    await tester.pumpAndSettle();

    expect(vm.voteOf(first), isNotNull);
    expect(vm.nextVoter, isNot(first));
    expect(find.text('${vm.nextVoter}님 차례예요'), findsOneWidget);
  });
}
