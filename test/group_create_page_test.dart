import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:good_eats/ui/group_create_page.dart';
import 'package:good_eats/viewmodel/group_view_model.dart';
import 'package:good_eats/viewmodel/settings_view_model.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

void main() {
  testWidgets('화면①: 빈 이름 · 중복 멤버는 막히고, 고치면 POST /groups 후 화면②로', (tester) async {
    // ListView가 버튼까지 한 번에 그리도록 세로로 긴 화면
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final groups = FakeGroupRepository();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => GroupViewModel(
            groups: groups,
            restaurants: FakeRestaurantRepository(),
            weather: FakeWeatherRepository(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
      ],
      child: const MaterialApp(home: GroupCreatePage()),
    ));

    // 아무것도 안 넣고 제출 → 오류 문구, 서버 호출 없음
    await tester.tap(find.byKey(const Key('createGroup')));
    await tester.pump();
    expect(find.text('그룹 이름을(를) 입력하세요'), findsOneWidget);
    expect(groups.calls, isEmpty);

    // 중복 멤버
    await tester.enterText(find.byKey(const Key('groupNameField')), '금요일팟');
    await tester.enterText(find.byKey(const Key('memberField0')), '지민');
    await tester.enterText(find.byKey(const Key('memberField1')), '지민');
    await tester.enterText(find.byKey(const Key('memberField2')), '서연');
    await tester.tap(find.byKey(const Key('createGroup')));
    await tester.pump();
    expect(find.text('같은 이름이 이미 있어요'), findsWidgets);
    expect(groups.calls, isEmpty);

    // 고치면 통과
    await tester.enterText(find.byKey(const Key('memberField1')), '민준');
    await tester.tap(find.byKey(const Key('createGroup')));
    await tester.pumpAndSettle();
    expect(groups.calls, ['POST /groups']);
    expect(find.text('금요일팟 · 취향 입력'), findsOneWidget);
  });
}
