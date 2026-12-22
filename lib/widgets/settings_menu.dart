import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/settings_view_model.dart';

/// AppBar 오른쪽 ⋮ 메뉴: "다크패턴 예시 보기 (학습용)" 켜고 끄기.
// Stateless: 켜짐/꺼짐 값은 SettingsViewModel이 갖고, 이 위젯은 보여 주기만 한다.
class SettingsMenuButton extends StatelessWidget {
  const SettingsMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    return PopupMenuButton<String>(
      key: const Key('settingsMenu'),
      tooltip: '설정',
      onSelected: (_) =>
          settings.setShowDarkPattern(!settings.showDarkPattern),
      itemBuilder: (context) => [
        CheckedPopupMenuItem<String>(
          key: const Key('toggleDarkPattern'),
          value: 'dark',
          checked: settings.showDarkPattern,
          child: const Text('다크패턴 예시 보기 (학습용)'),
        ),
      ],
    );
  }
}
