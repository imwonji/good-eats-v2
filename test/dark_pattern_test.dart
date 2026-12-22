import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_eats/model/group.dart';
import 'package:good_eats/ui/restaurant_detail_page.dart';
import 'package:good_eats/viewmodel/group_view_model.dart';
import 'package:good_eats/viewmodel/settings_view_model.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

void main() {
  testWidgets('다크패턴 예시: 기본 꺼짐, ⋮ 메뉴로 켜면 나쁜 예 · 정직한 버전이 함께 보임', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final groups = FakeGroupRepository();
    final vm = GroupViewModel(
      groups: groups,
      restaurants: FakeRestaurantRepository(),
      weather: FakeWeatherRepository(),
    );
    await vm.createGroup('금요일팟', ['지민', '민준']);
    await vm.candidatesFuture;
    await vm.savePreference('지민',
        const Preference(cuisines: {'일식'}, budget: 12000, maxDistanceKm: 1.0));
    final settings = SettingsViewModel();

    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: vm),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: const MaterialApp(home: RestaurantDetailPage(restaurantId: 2)),
    ));
    await tester.pumpAndSettle();

    // 기본: 안 보임
    expect(find.byKey(const Key('darkPatternDemo')), findsNothing);

    // ⋮ 메뉴 → 켜기
    await tester.tap(find.byKey(const Key('settingsMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('toggleDarkPattern')));
    await tester.pumpAndSettle();

    expect(settings.showDarkPattern, isTrue);
    expect(find.byKey(const Key('darkPatternDemo')), findsOneWidget);
    expect(find.text('❌ 다크패턴 예시'), findsOneWidget);
    expect(find.text('✅ 정직한 버전'), findsOneWidget);

    // 예시 버튼을 눌러도 투표 · 저장이 일어나지 않는다
    await tester.tap(find.textContaining('제휴 맛집'));
    await tester.pump();
    expect(groups.calls.where((c) => c.contains('votes')), isEmpty);
    expect(vm.totalVotes, 0);
  });
}
