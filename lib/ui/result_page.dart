import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/group_view_model.dart';
import '../viewmodel/scoring.dart';
import '../widgets/flip_card.dart';
import '../widgets/format.dart';
import '../widgets/states.dart';

/// 화면⑤ 결과 — 최다 득표(동점이면 취향 점수) + 3D 뒤집기 + AI 한 줄 이유(FutureBuilder 4상태)
/// 카드를 뒤집기 전에는 이유 · 득표 · 백업을 숨긴다 (사용자 B 리뷰: 뒤집기 전에 결과가 새어 나감).
// Stateful: 어느 식당까지 공개했는지는 이 화면만 쓰는 상태다. 결과 · 득표는 GroupViewModel에서 읽는다.
class ResultPage extends StatefulWidget {
  const ResultPage({super.key});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  int? _revealedId; // 이긴 식당이 바뀌면 id가 달라져 다시 숨는다

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GroupViewModel>();
    final winner = vm.winner;
    final text = Theme.of(context).textTheme;

    if (winner == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('결과')),
        body: const EmptyView(
          icon: Icons.how_to_vote_outlined,
          title: '아직 투표가 없어요',
          hint: '후보 목록에서 식당을 눌러 투표해 주세요.',
        ),
      );
    }

    final revealed = _revealedId == winner.id;

    return Scaffold(
      appBar: AppBar(title: Text('${vm.group?.name ?? ''} 결과')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  vm.allVoted
                      ? '모두 투표했어요! 카드를 눌러 확인하세요'
                      : '${vm.totalVotes}/${vm.members.length}명 투표 · 카드를 눌러 확인하세요',
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 300,
                  child: FlipCard(
                    // 이긴 식당이 바뀌면 카드를 새로 (다시 뒷면부터)
                    key: ValueKey(winner.id),
                    back: const _CardFace(child: _BackFace()),
                    front: _CardFace(child: _WinnerFace(item: winner)),
                    onRevealed: () => setState(() => _revealedId = winner.id),
                  ),
                ),
                const SizedBox(height: 20),
                if (!revealed)
                  Text(
                    '카드를 뒤집으면 이유와 득표가 보여요',
                    key: const Key('resultHidden'),
                    textAlign: TextAlign.center,
                    style: text.bodyMedium,
                  )
                else ...[
                  _ReasonBox(restaurantId: winner.id),
                  const SizedBox(height: 20),
                  Text('득표', style: text.titleMedium),
                  for (final s in vm.ranked)
                    if (vm.votesFor(s.id) > 0)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Text(s.restaurant.emoji,
                            style: const TextStyle(fontSize: 22)),
                        title: Text(s.restaurant.name),
                        subtitle: Text(vm.votersFor(s.id).join(', ')),
                        trailing: Text('${vm.votesFor(s.id)}표 · ${s.score}점'),
                      ),
                  if (vm.backups.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text('혹시 자리가 없으면 (백업 후보)', style: text.titleMedium),
                    for (final s in vm.backups)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Text(s.restaurant.emoji,
                            style: const TextStyle(fontSize: 22)),
                        title: Text(s.restaurant.name),
                        subtitle: Text(s.reason),
                      ),
                  ],
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            await vm.resetVotes();
                            if (context.mounted) Navigator.of(context).pop();
                          } catch (e) {
                            if (context.mounted) showError(context, e);
                          }
                        },
                        icon: const Icon(Icons.replay),
                        label: const Text('다시 투표'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          vm.startOver();
                          Navigator.of(context).popUntil((r) => r.isFirst);
                        },
                        icon: const Icon(Icons.group_add_outlined),
                        label: const Text('새 그룹'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Stateless: 카드 겉모양만 그린다.
class _CardFace extends StatelessWidget {
  final Widget child;
  const _CardFace({required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, Color.lerp(scheme.primary, Colors.black, 0.25)!],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            blurRadius: 24,
            offset: const Offset(0, 10),
            color: scheme.primary.withValues(alpha: 0.35),
          ),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: scheme.onPrimary),
        child: child,
      ),
    );
  }
}

// Stateless: 고정된 "?" 면.
class _BackFace extends StatelessWidget {
  const _BackFace();

  @override
  Widget build(BuildContext context) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('?',
            style: TextStyle(
                fontSize: 96, fontWeight: FontWeight.w800, color: onPrimary)),
        Text('눌러서 오늘의 식당 확인',
            style: TextStyle(fontSize: 15, color: onPrimary.withValues(alpha: 0.85))),
      ],
    );
  }
}

// Stateless: 받은 결과 식당을 보여 주기만 한다.
class _WinnerFace extends StatelessWidget {
  final ScoredRestaurant item;
  const _WinnerFace({required this.item});

  @override
  Widget build(BuildContext context) {
    final r = item.restaurant;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 96,
          height: 96,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: scheme.onPrimary, shape: BoxShape.circle),
          child: Text(r.emoji, style: const TextStyle(fontSize: 48)),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: scheme.onPrimary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text('오늘은 여기!',
              style: text.labelLarge?.copyWith(color: scheme.onPrimary)),
        ),
        const SizedBox(height: 8),
        Text(r.name,
            textAlign: TextAlign.center,
            style: text.headlineMedium?.copyWith(
                color: scheme.onPrimary, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('${r.cuisine} · ${won(r.price)} · ${r.distanceKm}km · 취향 ${item.score}점',
            style: text.bodyMedium?.copyWith(color: scheme.onPrimary.withValues(alpha: 0.9))),
      ],
    );
  }
}

/// AI 한 줄 이유 — FutureBuilder 4상태. 실패해도 결과 카드는 그대로 보인다.
// Stateful: AI 이유 Future를 보관해야 build마다 다시 요청하지 않는다 ("다시 시도" 때만 새로).
class _ReasonBox extends StatefulWidget {
  final int restaurantId;
  const _ReasonBox({required this.restaurantId});

  @override
  State<_ReasonBox> createState() => _ReasonBoxState();
}

class _ReasonBoxState extends State<_ReasonBox> {
  late Future<String?> _future = _load();

  Future<String?> _load() =>
      context.read<GroupViewModel>().fetchReason(widget.restaurantId);

  @override
  void didUpdateWidget(covariant _ReasonBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.restaurantId != widget.restaurantId) _future = _load();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<String?>(
          future: _future,
          builder: (context, snapshot) {
            Widget body;
            if (snapshot.connectionState != ConnectionState.done) {
              body = const Row(children: [
                SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2)),
                SizedBox(width: 12),
                Text('AI가 이유를 정리하는 중...'),
              ]);
            } else if (snapshot.hasError) {
              body = Row(children: [
                const Expanded(child: Text('이유를 불러오지 못했어요 (결과는 그대로예요)')),
                TextButton(
                  onPressed: () => setState(() => _future = _load()),
                  child: const Text('다시 시도'),
                ),
              ]);
            } else if (snapshot.data == null) {
              body = const Text('이 식당에 대한 AI 이유가 아직 없어요');
            } else {
              body = Text(snapshot.data!, style: text.bodyLarge);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('✨ 왜 여기일까요? · AI 생성 예시 (미리 준비한 답)',
                    style: text.labelLarge),
                const SizedBox(height: 8),
                body,
              ],
            );
          },
        ),
      ),
    );
  }
}
