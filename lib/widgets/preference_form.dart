import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../model/group.dart';
import '../model/validators.dart';
import '../viewmodel/group_view_model.dart';
import 'states.dart';

/// 멤버 한 명의 취향 입력 Form.
/// 화면② 와 화면③ "취향 수정" 바텀시트가 함께 쓴다.
// Stateful: 고른 음식 칩 · 입력칸 · "저장 중" 표시가 이 Form 안에서 바뀐다.
class PreferenceForm extends StatefulWidget {
  final Member member;
  final VoidCallback? onSaved;
  const PreferenceForm({super.key, required this.member, this.onSaved});

  @override
  State<PreferenceForm> createState() => _PreferenceFormState();
}

class _PreferenceFormState extends State<PreferenceForm> {
  final _formKey = GlobalKey<FormState>();
  late Set<String> _cuisines;
  late final TextEditingController _budget;
  late final TextEditingController _distance;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.member.preference;
    _cuisines = {...?p?.cuisines};
    _budget = TextEditingController(text: p?.budget.toString() ?? '');
    _distance =
        TextEditingController(text: p?.maxDistanceKm.toString() ?? '');
  }

  @override
  void dispose() {
    _budget.dispose();
    _distance.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final vm = context.read<GroupViewModel>();
    try {
      await vm.savePreference(
        widget.member.name,
        Preference(
          cuisines: _cuisines,
          budget: int.parse(_budget.text.replaceAll(',', '').trim()),
          maxDistanceKm: double.parse(_distance.text.trim()),
        ),
      );
      if (!mounted) return;
      showInfo(context, '${widget.member.name}님 취향을 저장했어요');
      widget.onSaved?.call();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${widget.member.name}님은 뭐가 먹고 싶나요?', style: text.titleMedium),
          const SizedBox(height: 12),
          // 음식 종류: 최소 1개 (FormField로 칩 묶음도 검증)
          FormField<Set<String>>(
            initialValue: _cuisines,
            validator: (_) => Validators.cuisines(_cuisines),
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('음식 종류 (여러 개 가능)', style: text.labelLarge),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final c in kCuisines)
                      FilterChip(
                        label: Text(c),
                        selected: _cuisines.contains(c),
                        onSelected: (on) {
                          setState(() => on ? _cuisines.add(c) : _cuisines.remove(c));
                          field.didChange(_cuisines);
                        },
                      ),
                  ],
                ),
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(field.errorText!,
                        style: text.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.error)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('budgetField'),
            controller: _budget,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: '1인 최대 예산 (원)',
              hintText: '5,000 ~ 50,000',
              suffixText: '원',
              border: OutlineInputBorder(),
            ),
            validator: Validators.budget,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('distanceField'),
            controller: _distance,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              labelText: '걸어갈 수 있는 거리 (km)',
              hintText: '0.1 ~ 3',
              suffixText: 'km',
              border: OutlineInputBorder(),
            ),
            validator: Validators.distance,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('savePreference'),
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.check),
            label: Text(_saving ? '저장 중...' : '취향 저장'),
          ),
        ],
      ),
    );
  }
}
