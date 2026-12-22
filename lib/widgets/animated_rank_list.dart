import 'package:flutter/material.dart';

import '../viewmodel/scoring.dart';
import 'motion.dart';

typedef RankItemBuilder = Widget Function(
    BuildContext context, ScoredRestaurant item, int rank);

/// 취향이 바뀌면 조건 밖 식당은 AnimatedList로 빠지고 새 후보가 들어온다.
/// (순서만 바뀐 식당은 애니메이션 없이 자리만 바꿈)
/// 왜 움직이나: 취향을 바꾼 결과(어떤 식당이 빠지고 들어왔는지)를 알린다.
// Stateful: 지금 화면에 그려진 목록(_items)을 기억해야 새 목록과 비교할 수 있다.
class AnimatedRankList extends StatefulWidget {
  final List<ScoredRestaurant> items;
  final RankItemBuilder itemBuilder;
  final EdgeInsets padding;

  const AnimatedRankList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<AnimatedRankList> createState() => _AnimatedRankListState();
}

class _AnimatedRankListState extends State<AnimatedRankList> {
  final _listKey = GlobalKey<AnimatedListState>();
  late List<ScoredRestaurant> _items = List.of(widget.items);

  @override
  void didUpdateWidget(covariant AnimatedRankList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(widget.items);
  }

  void _sync(List<ScoredRestaurant> next) {
    final list = _listKey.currentState;
    if (list == null) {
      _items = List.of(next);
      return;
    }
    final duration = motionDuration(context, const Duration(milliseconds: 350));
    final nextIds = next.map((s) => s.id).toSet();

    // 1) 빠지는 식당: 뒤에서부터 지우면서 애니메이션
    for (var i = _items.length - 1; i >= 0; i--) {
      if (!nextIds.contains(_items[i].id)) {
        final removed = _items.removeAt(i);
        list.removeItem(
          i,
          // 빠지는 카드의 Hero는 끈다 (같은 tag가 잠깐 두 개 생기는 것 방지)
          (context, animation) =>
              HeroMode(enabled: false, child: _animated(removed, -1, animation)),
          duration: duration,
        );
      }
    }

    // 2) 남은 식당을 새 순서로 (개수는 그대로라 인덱스가 맞음)
    final stayIds = _items.map((s) => s.id).toSet();
    _items = next.where((s) => stayIds.contains(s.id)).toList();

    // 3) 새로 들어오는 식당: 앞에서부터 제자리에 끼워 넣기
    for (var j = 0; j < next.length; j++) {
      if (!stayIds.contains(next[j].id)) {
        _items.insert(j, next[j]);
        list.insertItem(j, duration: duration);
      }
    }
  }

  Widget _animated(ScoredRestaurant item, int rank, Animation<double> anim) {
    return SizeTransition(
      sizeFactor: anim,
      child: FadeTransition(
        opacity: anim,
        child: widget.itemBuilder(context, item, rank),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedList(
      key: _listKey,
      padding: widget.padding,
      initialItemCount: _items.length,
      itemBuilder: (context, index, animation) =>
          _animated(_items[index], index + 1, animation),
    );
  }
}
