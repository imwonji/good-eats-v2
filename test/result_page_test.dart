import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_eats/model/group.dart';
import 'package:good_eats/ui/result_page.dart';
import 'package:good_eats/viewmodel/group_view_model.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

/// 사용자 B 리뷰: "카드를 뒤집기 전에 AI 이유가 결과를 알려 준다" → 뒤집은 뒤에만 보이는지 확인
Future<void> _pumpResult(WidgetTester tester, {bool reduceMotion = false}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final vm = GroupViewModel(
    groups: FakeGroupRepository(),
    restaurants: FakeRestaurantRepository(),
    weather: FakeWeatherRepository(),
  );
  await vm.createGroup('금요일팟', ['지민', '민준']);
  await vm.candidatesFuture;
  await vm.savePreference('지민',
      const Preference(cuisines: {'일식'}, budget: 12000, maxDistanceKm: 1.0));
  await vm.vote('지민', 2);
  await vm.vote('민준', 2);

  await tester.pumpWidget(ChangeNotifierProvider.value(
    value: vm,
    child: MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child!,
      ),
      home: const ResultPage(),
    ),
  ));
}

void main() {
  testWidgets('뒤집기 전에는 이유 · 득표가 숨고, 뒤집으면 보인다', (tester) async {
    await _pumpResult(tester);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('resultHidden')), findsOneWidget);
    expect(find.text('reason 2'), findsNothing);
    expect(find.text('득표'), findsNothing);
    expect(find.text('라멘'), findsNothing);

    await tester.tap(find.text('?'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('resultHidden')), findsNothing);
    expect(find.text('reason 2'), findsOneWidget);
    expect(find.text('득표'), findsOneWidget);
    expect(find.text('라멘'), findsWidgets);
  });

  testWidgets('동작 줄이기가 켜져 있으면 누르지 않아도 바로 다 보인다', (tester) async {
    await _pumpResult(tester, reduceMotion: true);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('resultHidden')), findsNothing);
    expect(find.text('reason 2'), findsOneWidget);
  });
}
