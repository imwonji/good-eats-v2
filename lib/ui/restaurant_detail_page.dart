import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/group_view_model.dart';
import '../viewmodel/settings_view_model.dart';
import '../widgets/dark_pattern_demo.dart';
import '../widgets/format.dart';
import '../widgets/restaurant_avatar.dart';
import '../widgets/settings_menu.dart';
import '../widgets/states.dart';
import 'result_page.dart';

/// 화면④ 식당 상세 · 투표 — 누구의 어떤 취향과 맞는지 + POST/PATCH /votes
// Stateful: 직접 고른 사람(_picked)과 "저장 중" 표시가 이 화면 안에서 바뀐다.
// 고르지 않으면 GroupViewModel이 정한 다음 차례(nextVoter)가 투표한다.
class RestaurantDetailPage extends StatefulWidget {
  final int restaurantId;
  const RestaurantDetailPage({super.key, required this.restaurantId});

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  String? _picked;
  bool _saving = false;

  Future<void> _vote(GroupViewModel vm) async {
    final voter = _picked ?? vm.nextVoter;
    if (voter == null) {
      showInfo(context, '모두 투표했어요. 바꿀 사람을 골라 주세요');
      return;
    }
    setState(() => _saving = true);
    try {
      await vm.vote(voter, widget.restaurantId);
      if (!mounted) return;
      if (vm.allVoted) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const ResultPage()));
      } else {
        showInfo(context, '$voter님 투표 완료 (${vm.totalVotes}/${vm.members.length})');
        setState(() => _picked = null); // 다음 차례로 넘어간다
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupViewModel>();
    final item = vm.scoredById(widget.restaurantId);
    if (item == null) {
      // 취향이 바뀌어 조건 밖으로 빠진 식당
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyView(
          icon: Icons.filter_alt_off,
          title: '지금 조건에 맞지 않는 식당이에요',
          hint: '뒤로 가서 다른 후보를 골라 주세요.',
        ),
      );
    }
    final r = item.restaurant;
    final voter = _picked ?? vm.nextVoter;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(r.name),
        actions: const [SettingsMenuButton()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(child: RestaurantAvatar(restaurant: r, size: 120)),
                const SizedBox(height: 12),
                Center(child: Text(r.name, style: text.headlineSmall)),
                Center(
                  child: Text(
                      '${r.cuisine} · ${won(r.price)} · ${r.distanceKm}km · ${r.area}',
                      style: text.bodyMedium),
                ),
                const SizedBox(height: 4),
                Center(
                    child: Text('취향 점수 ${item.score}점',
                        style: text.titleSmall?.copyWith(color: scheme.primary))),
                if (item.rainBoost)
                  const Center(child: Text('☔ 비 와서 가까운 곳 +2점')),
                const Divider(height: 32),
                Text('누구의 어떤 취향과 맞나요?', style: text.titleMedium),
                const SizedBox(height: 8),
                for (final m in vm.members)
                  if (m.preference != null)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(m.name),
                      subtitle: Wrap(
                        spacing: 12,
                        children: [
                          _check(m.preference!.cuisines.contains(r.cuisine),
                              r.cuisine),
                          _check(r.price <= m.preference!.budget, '예산'),
                          _check(r.distanceKm <= m.preference!.maxDistanceKm,
                              '거리'),
                        ],
                      ),
                    ),
                const Divider(height: 32),
                Text(
                  voter == null ? '모두 투표했어요' : '$voter님 차례예요',
                  key: const Key('turnTitle'),
                  style: text.titleMedium,
                ),
                Text('순서는 무작위예요. 이름을 눌러 바꿀 수 있어요.',
                    style: text.bodySmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final m in vm.members)
                      ChoiceChip(
                        label: Text(vm.voteOf(m.name) == null
                            ? m.name
                            : '${m.name} ✓'),
                        selected: voter == m.name,
                        onSelected: (_) => setState(() => _picked = m.name),
                      ),
                  ],
                ),
                if (voter != null && vm.voteOf(voter) != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('이미 투표했어요. 다시 누르면 이 식당으로 바뀌어요.',
                        style: text.bodySmall),
                  ),
                const SizedBox(height: 16),
                // 투표 버튼은 모든 식당에서 같은 크기 · 같은 색 (다크패턴 점검 ⑨)
                FilledButton.icon(
                  key: const Key('voteButton'),
                  onPressed: _saving ? null : () => _vote(vm),
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.how_to_vote_outlined),
                  label: const Text('여기에 투표'),
                ),
                const SizedBox(height: 12),
                Text(
                  '이 식당 ${vm.votesFor(r.id)}표'
                  '${vm.votersFor(r.id).isEmpty ? '' : ' (${vm.votersFor(r.id).join(', ')})'}'
                  ' · 전체 ${vm.totalVotes}/${vm.members.length}명 투표',
                  textAlign: TextAlign.center,
                  style: text.bodyMedium,
                ),
                // 다크패턴 예시: ⋮ 메뉴에서 켰을 때만 (기본 꺼짐, 가이드 단계 8)
                if (context.watch<SettingsViewModel>().showDarkPattern) ...[
                  const Divider(height: 40),
                  DarkPatternDemo(restaurantName: r.name),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _check(bool ok, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ok ? Icons.check_circle : Icons.cancel_outlined,
              size: 16,
              color: ok
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline),
          const SizedBox(width: 2),
          Text(label),
        ],
      );
}
