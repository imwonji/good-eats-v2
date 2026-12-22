import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/api_client.dart';
import 'data/group_repository.dart';
import 'data/restaurant_repository.dart';
import 'data/weather_repository.dart';
import 'theme.dart';
import 'ui/group_create_page.dart';
import 'viewmodel/group_view_model.dart';
import 'viewmodel/settings_view_model.dart';

void main() {
  final api = ApiClient(); // --dart-define=API_BASE=... 로 주소 변경
  runApp(
    // 화면①~⑤가 같은 GroupViewModel 하나를 본다 (SSOT)
    // SettingsViewModel: 다크패턴 예시 켜기/끄기 (학습용, 기본 꺼짐)
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => GroupViewModel(
            groups: GroupRepository(api),
            restaurants: RestaurantRepository(api),
            weather: WeatherRepository(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
      ],
      child: const GoodEatsApp(),
    ),
  );
}

// Stateless: 앱 전체 테마 · 첫 화면만 정한다. 바뀌는 값은 ViewModel에 있다.
class GoodEatsApp extends StatelessWidget {
  const GoodEatsApp({super.key});

  @override
  Widget build(BuildContext context) {
    // P04 일관성: 색·모양은 lib/theme.dart 한 곳에서
    return MaterialApp(
      title: 'Good Eats',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const GroupCreatePage(),
    );
  }
}
