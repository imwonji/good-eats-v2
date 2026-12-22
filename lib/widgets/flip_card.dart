import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'motion.dart';

/// 화면⑤ 결과 카드 3D 뒤집기 공개 (더 놀랍게).
/// 뒷면("?")을 누르면 Y축으로 돌아 앞면(결과)이 보인다.
/// Reduce Motion이 켜져 있으면 처음부터 앞면을 보여 준다.
/// 왜 움직이나: 30분 걸리던 결정이 끝났다는 결과를 알린다.
// Stateful: AnimationController(뒤집힌 정도)가 이 위젯 안에서 바뀐다.
class FlipCard extends StatefulWidget {
  final Widget front;
  final Widget back;

  /// 앞면(결과)이 다 보인 순간 알린다. 화면⑤가 이때 이유 · 득표를 연다.
  final VoidCallback? onRevealed;
  const FlipCard(
      {super.key, required this.front, required this.back, this.onRevealed});

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed) _notifyRevealed();
    });
  late final Animation<double> _angle =
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) _controller.value = 1; // 즉시 표시
  }

  // Reduce Motion에서는 build 도중에 완료되므로, 화면을 다 그린 뒤에 알린다.
  void _notifyRevealed() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onRevealed?.call();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void _flip() {
    if (_controller.isAnimating) return;
    _controller.isCompleted ? _controller.reverse() : _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '결과 카드 뒤집기',
      child: GestureDetector(
        onTap: _flip,
        child: AnimatedBuilder(
          animation: _angle,
          builder: (context, _) {
            final t = _angle.value.clamp(0.0, 1.0);
            final angle = t * math.pi;
            final showFront = t >= 0.5;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012) // 원근감
                ..rotateY(angle),
              child: showFront
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi), // 글자가 거울처럼 안 보이게
                      child: widget.front,
                    )
                  : widget.back,
            );
          },
        ),
      ),
    );
  }
}
