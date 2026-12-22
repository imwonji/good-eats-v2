import 'package:flutter/material.dart';

import '../model/restaurant.dart';
import 'motion.dart';

/// 화면③ 카드 ↔ 화면④ 상세에서 같은 tag로 날아가는 Hero.
/// 왜 움직이나: 목록에서 누른 그 식당이 이 상세 화면이 됐다는 맥락을 잇는다.
// Stateless: 식당 이모지 · 크기만 받아 그린다.
class RestaurantAvatar extends StatelessWidget {
  final Restaurant restaurant;
  final double size;
  const RestaurantAvatar({super.key, required this.restaurant, this.size = 52});

  static String heroTag(int id) => 'restaurant-$id';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return HeroMode(
      enabled: !reduceMotion(context),
      child: Hero(
        tag: heroTag(restaurant.id),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            shape: BoxShape.circle,
          ),
          child: Text(restaurant.emoji,
              style: TextStyle(fontSize: size * 0.5)),
        ),
      ),
    );
  }
}
