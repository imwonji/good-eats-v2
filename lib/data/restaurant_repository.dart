import '../model/restaurant.dart';
import 'api_client.dart';

/// 식당 · AI 한 줄 이유를 json-server에서 가져온다.
class RestaurantRepository {
  final ApiClient api;
  RestaurantRepository(this.api);

  Future<List<Restaurant>> fetchRestaurants() async {
    // 데모에서 로딩 상태가 보이도록 짧게 기다린다 (P01 시스템 상태 보이기).
    await Future.delayed(const Duration(milliseconds: 600));
    final list = await api.get('restaurants') as List;
    return list
        .map((j) => Restaurant.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  /// "왜 이 곳인지" 한 줄. 사전 생성해서 db.json `/reasons`에 넣어 둔 AI 답.
  /// 없으면 null (화면에서 빈 상태로 보여 줌).
  Future<String?> fetchReason(int restaurantId) async {
    await Future.delayed(const Duration(seconds: 5)); // 준비한 답을 5초 로딩 뒤에 보여 준다 (가이드의 AI 기능 규칙)
    final list = await api.get('reasons?restaurantId=$restaurantId') as List;
    if (list.isEmpty) return null;
    return (list.first as Map<String, dynamic>)['text'] as String;
  }
}
