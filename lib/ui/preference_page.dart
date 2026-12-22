import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/group_view_model.dart';
import '../widgets/preference_form.dart';
import 'candidate_list_page.dart';

/// 화면② 취향 입력 — 멤버마다 Form 검증 + PATCH /groups/:id
// Stateful: 지금 고른 멤버(_selected)가 이 화면 안에서 바뀐다. 취향 자체는 ViewModel에 있다.
class PreferencePage extends StatefulWidget {
  const PreferencePage({super.key});

  @override
  State<PreferencePage> createState() => _PreferencePageState();
}

class _PreferencePageState extends State<PreferencePage> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupViewModel>();
    final group = vm.group;
    if (group == null) {
      return const Scaffold(body: Center(child: Text('그룹이 없어요')));
    }
    final members = group.members;
    final selected = _selected.clamp(0, members.length - 1);

    return Scaffold(
      appBar: AppBar(title: Text('${group.name} · 취향 입력')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('누구의 취향을 넣을까요?',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (var i = 0; i < members.length; i++)
                      ChoiceChip(
                        avatar: Icon(
                          members[i].preference != null
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          size: 18,
                        ),
                        label: Text(members[i].name),
                        selected: i == selected,
                        onSelected: (_) => setState(() => _selected = i),
                      ),
                  ],
                ),
                const Divider(height: 32),
                PreferenceForm(
                  // 멤버를 바꾸면 Form을 새로 만든다 (입력값이 섞이지 않게)
                  key: ValueKey(members[selected].name),
                  member: members[selected],
                  onSaved: () {
                    // 다음으로 아직 안 넣은 멤버로 자동 이동
                    final next = vm.members
                        .indexWhere((m) => m.preference == null);
                    if (next != -1) setState(() => _selected = next);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: FilledButton.tonalIcon(
            key: const Key('goCandidates'),
            onPressed: vm.ratedCount == 0
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const CandidateListPage())),
            icon: const Icon(Icons.restaurant_menu),
            label: Text(
                '후보 보기 (${vm.ratedCount}/${members.length}명 입력)'),
          ),
        ),
      ),
    );
  }
}
