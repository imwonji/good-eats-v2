import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/group_view_model.dart';
import '../viewmodel/scoring.dart';
import '../widgets/animated_rank_list.dart';
import '../widgets/format.dart';
import '../widgets/preference_form.dart';
import '../widgets/restaurant_avatar.dart';
import '../widgets/settings_menu.dart';
import '../widgets/states.dart';
import 'restaurant_detail_page.dart';
import 'result_page.dart';

/// 화면③ 추천 후보 목록 — FutureBuilder 4상태 + 취향 점수순 AnimatedList
// Stateless: 목록 · 순위 · 투표 수는 모두 GroupViewModel에서 읽기만 한다.
class CandidateListPage extends StatelessWidget {
  const CandidateListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('추천 후보'),
        actions: [
          TextButton.icon(
            key: const Key('editPreferences'),
            onPressed: () => _openPreferenceSheet(context),
            icon: const Icon(Icons.tune),
            label: const Text('취향 수정'),
          ),
          const SettingsMenuButton(),
        ],
      ),
      body: FutureBuilder<void>(
        future: vm.candidatesFuture,
        builder: (context, snapshot) {
          // ① 로딩
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView(message: '신촌 식당을 불러오는 중...');
          }
          // ② 오류 + 다시 시도
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error.toString(),
              onRetry: vm.reloadCandidates,
            );
          }
          final ranked = vm.ranked;
          // ③ 빈 상태
          if (ranked.isEmpty) {
            return EmptyView(
              icon: Icons.no_food_outlined,
              title: '조건에 맞는 식당 없음',
              hint: '예산을 올리거나 거리를 늘려 보세요.',
              action: FilledButton.tonal(
                onPressed: () => _openPreferenceSheet(context),
                child: const Text('취향 수정'),
              ),
            );
          }
          // ④ 데이터
          return Column(
            children: [
              if (vm.raining)
                const MaterialBanner(
                  leading: Icon(Icons.umbrella),
                  content: Text('비 와서 가까운 곳 먼저 보여 드려요'),
                  actions: [SizedBox.shrink()],
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  '순위는 취향 점수로만 정해요 (광고 없음) · '
                  '투표 ${vm.totalVotes}/${vm.members.length}'
                  '${vm.nextVoter == null ? '' : ' · 다음 차례 ${vm.nextVoter}'}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Expanded(
                child: AnimatedRankList(
                  items: ranked,
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                  itemBuilder: (context, item, rank) =>
                      _CandidateCard(item: item, rank: rank),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: vm.totalVotes == 0
          ? null
          : FloatingActionButton.extended(
              key: const Key('goResult'),
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ResultPage())),
              icon: const Icon(Icons.emoji_events_outlined),
              label: Text(vm.allVoted ? '결과 보기' : '지금까지 결과 보기'),
            ),
    );
  }

  /// 화면③을 보면서 바로 취향을 바꾼다 → 닫으면 순위가 바뀌는 게 보임 (데모 핵심 장면)
  static void _openPreferenceSheet(BuildContext context) {
    final vm = context.read<GroupViewModel>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _PreferenceSheet(initial: vm.members.first.name),
    );
  }
}

// Stateful: 바텀시트에서 고른 멤버 이름이 바뀐다.
class _PreferenceSheet extends StatefulWidget {
  final String initial;
  const _PreferenceSheet({required this.initial});

  @override
  State<_PreferenceSheet> createState() => _PreferenceSheetState();
}

class _PreferenceSheetState extends State<_PreferenceSheet> {
  late String _name = widget.initial;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupViewModel>();
    final member = vm.members.firstWhere((m) => m.name == _name);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final m in vm.members)
                  ChoiceChip(
                    label: Text(m.name),
                    selected: m.name == _name,
                    onSelected: (_) => setState(() => _name = m.name),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            PreferenceForm(
              key: ValueKey(member.name),
              member: member,
              onSaved: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// 모든 후보 카드는 같은 크기 · 같은 색 (특정 식당 밀어주기 없음 — 다크패턴 점검 ⑨)
// Stateless: 받은 식당 · 점수를 보여 주기만 한다.
class _CandidateCard extends StatelessWidget {
  final ScoredRestaurant item;
  final int rank;
  const _CandidateCard({required this.item, required this.rank});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupViewModel>();
    final r = item.restaurant;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final votes = vm.votesFor(r.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => RestaurantDetailPage(restaurantId: r.id))),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  RestaurantAvatar(restaurant: r, size: 56),
                  if (rank > 0)
                    Positioned(
                      left: -4,
                      top: -4,
                      child: Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Text('$rank',
                            style: text.labelSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(r.name,
                              style: text.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                        _Pill(
                          label: '${item.score}점',
                          background: scheme.primary,
                          foreground: scheme.onPrimary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _Pill(label: r.cuisine),
                        _Pill(label: won(r.price)),
                        _Pill(label: '${r.distanceKm}km'),
                        if (item.rainBoost) const _Pill(label: '☔ 가까움'),
                        if (votes > 0) _Pill(label: '🗳 $votes표'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.cuisineFans.isEmpty
                          ? '예산 OK ${item.budgetOk}/${item.ratedMembers} · 거리 OK ${item.distanceOk}/${item.ratedMembers}'
                          : '${item.cuisineFans.join('·')}의 ${r.cuisine} 취향 · 예산 OK ${item.budgetOk}/${item.ratedMembers}',
                      style: text.bodySmall?.copyWith(color: scheme.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Stateless: 글자 · 색만 받아 그린다.
class _Pill extends StatelessWidget {
  final String label;
  final Color? background;
  final Color? foreground;
  const _Pill({required this.label, this.background, this.foreground});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background ?? scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground ?? scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
