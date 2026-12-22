import '../model/group.dart';
import '../model/restaurant.dart';

/// 점수 규칙 (화면③ 순위 = 취향 점수로만 정함, 광고·제휴 없음 — 다크패턴 점검 ⑨)
///   멤버 한 명마다: 좋아하는 음식 종류 +3, 예산 안 +1, 거리 안 +1
///   비 오는 날: 0.5km 이내 식당 +2 ("비 와서 가까운 곳 먼저")
///   조건 밖(빠짐): 취향을 넣은 멤버 누구의 예산에도 안 맞거나, 누구의 거리에도 안 맞는 식당
const int kCuisinePoint = 3;
const int kBudgetPoint = 1;
const int kDistancePoint = 1;
const int kRainBonus = 2;
const double kRainNearKm = 0.5;

class ScoredRestaurant {
  final Restaurant restaurant;
  final int score;
  final List<String> cuisineFans; // 이 음식 종류를 고른 멤버
  final int budgetOk; // 예산 안인 멤버 수
  final int distanceOk; // 거리 안인 멤버 수
  final int ratedMembers; // 취향을 넣은 멤버 수
  final bool rainBoost;

  const ScoredRestaurant({
    required this.restaurant,
    required this.score,
    required this.cuisineFans,
    required this.budgetOk,
    required this.distanceOk,
    required this.ratedMembers,
    required this.rainBoost,
  });

  int get id => restaurant.id;

  /// 화면③④에 보여 줄 "왜 이 순위인지" 한 줄.
  String get reason {
    final parts = <String>[];
    if (cuisineFans.isNotEmpty) {
      parts.add('${restaurant.cuisine} 좋아함: ${cuisineFans.join('·')}');
    }
    parts.add('예산 OK $budgetOk/$ratedMembers');
    parts.add('거리 OK $distanceOk/$ratedMembers');
    if (rainBoost) parts.add('☔ 가까움');
    return parts.join(' · ');
  }
}

/// 모든 멤버 취향을 합쳐 식당별 점수를 매기고, 조건 밖 식당을 빼고, 점수순으로 정렬한다.
/// 순수 함수: 서버도 화면도 모른다 → 테스트하기 쉽다.
List<ScoredRestaurant> rankRestaurants(
  List<Restaurant> restaurants,
  List<Member> members, {
  bool raining = false,
}) {
  final rated = members.where((m) => m.preference != null).toList();
  final result = <ScoredRestaurant>[];

  for (final r in restaurants) {
    var score = 0;
    final fans = <String>[];
    var budgetOk = 0;
    var distanceOk = 0;

    for (final m in rated) {
      final p = m.preference!;
      if (p.cuisines.contains(r.cuisine)) {
        score += kCuisinePoint;
        fans.add(m.name);
      }
      if (r.price <= p.budget) {
        score += kBudgetPoint;
        budgetOk++;
      }
      if (r.distanceKm <= p.maxDistanceKm) {
        score += kDistancePoint;
        distanceOk++;
      }
    }

    // 조건 밖: 취향을 넣은 사람이 있는데 아무의 예산/거리에도 안 맞으면 뺀다.
    if (rated.isNotEmpty && (budgetOk == 0 || distanceOk == 0)) continue;

    final boost = raining && r.distanceKm <= kRainNearKm;
    if (boost) score += kRainBonus;

    result.add(ScoredRestaurant(
      restaurant: r,
      score: score,
      cuisineFans: fans,
      budgetOk: budgetOk,
      distanceOk: distanceOk,
      ratedMembers: rated.length,
      rainBoost: boost,
    ));
  }

  result.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    final byDistance = a.restaurant.distanceKm.compareTo(b.restaurant.distanceKm);
    if (byDistance != 0) return byDistance;
    return a.id.compareTo(b.id);
  });
  return result;
}
