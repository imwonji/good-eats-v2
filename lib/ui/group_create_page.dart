import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/validators.dart';
import '../viewmodel/group_view_model.dart';
import '../widgets/settings_menu.dart';
import '../widgets/states.dart';
import 'preference_page.dart';

/// 화면① 그룹 만들기 — Form 검증 + POST /groups
// Stateful: 입력칸 컨트롤러 · 멤버 칸 개수 · "만드는 중" 표시가 이 화면 안에서 바뀐다.
class GroupCreatePage extends StatefulWidget {
  const GroupCreatePage({super.key});

  @override
  State<GroupCreatePage> createState() => _GroupCreatePageState();
}

class _GroupCreatePageState extends State<GroupCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _groupName = TextEditingController();
  final List<TextEditingController> _members =
      List.generate(3, (_) => TextEditingController());
  bool _saving = false;

  @override
  void dispose() {
    _groupName.dispose();
    for (final c in _members) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> get _memberNames => _members.map((c) => c.text).toList();

  void _addMember() {
    if (_members.length >= Validators.membersMax) return;
    setState(() => _members.add(TextEditingController()));
  }

  void _removeMember(int i) {
    if (_members.length <= Validators.membersMin) return;
    setState(() => _members.removeAt(i).dispose());
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<GroupViewModel>().createGroup(
            _groupName.text.trim(),
            _memberNames.map((n) => n.trim()).toList(),
          );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PreferencePage()),
      );
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showTerms() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('이용 약관 요약'),
        content: const Text(
          '• Good Eats는 위치 정보와 연락처를 받지 않아요.\n'
          '• 저장하는 것은 그룹 이름, 멤버 이름(별명 가능), 음식 취향, 투표뿐이에요.\n'
          '• 식당 순위는 취향 점수로만 정해요. 광고·제휴 식당은 없어요.\n'
          '• 전체 약관: docs/store.md',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Good Eats · 그룹 만들기'),
        actions: const [SettingsMenuButton()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text('"아무거나" 대신 3분 안에 한 곳.', style: text.headlineSmall),
                  const SizedBox(height: 6),
                  Text('같이 밥 먹을 친구들을 넣으면, 모두의 취향을 합쳐 후보를 골라 드려요.',
                      style: text.bodyMedium),
                  const SizedBox(height: 24),
                  TextFormField(
                    key: const Key('groupNameField'),
                    controller: _groupName,
                    maxLength: Validators.nameMax,
                    decoration: const InputDecoration(
                      labelText: '그룹 이름',
                      hintText: '예: 금요일 저녁팟',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => Validators.name(v, label: '그룹 이름'),
                  ),
                  const SizedBox(height: 8),
                  Text('멤버 (${Validators.membersMin}~${Validators.membersMax}명)',
                      style: text.titleSmall),
                  const SizedBox(height: 8),
                  for (var i = 0; i < _members.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              key: Key('memberField$i'),
                              controller: _members[i],
                              maxLength: Validators.nameMax,
                              decoration: InputDecoration(
                                labelText: '멤버 ${i + 1}',
                                border: const OutlineInputBorder(),
                              ),
                              validator: (v) =>
                                  Validators.memberName(v, _memberNames),
                            ),
                          ),
                          IconButton(
                            tooltip: '멤버 빼기',
                            onPressed: _members.length > Validators.membersMin
                                ? () => _removeMember(i)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                        ],
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _members.length < Validators.membersMax
                          ? _addMember
                          : null,
                      icon: const Icon(Icons.person_add_alt),
                      label: const Text('멤버 추가'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    key: const Key('createGroup'),
                    onPressed: _saving ? null : _submit,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.arrow_forward),
                    label: Text(_saving ? '만드는 중...' : '그룹 만들고 취향 입력하기'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _showTerms,
                    child: const Text('위치·연락처를 받지 않아요 · 약관 보기'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
