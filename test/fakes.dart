import 'package:good_eats/data/group_repository.dart';
import 'package:good_eats/data/restaurant_repository.dart';
import 'package:good_eats/data/weather_repository.dart';
import 'package:good_eats/model/group.dart';
import 'package:good_eats/model/restaurant.dart';
import 'package:good_eats/model/vote.dart';

/// 테스트용 가짜 Repository: json-server 없이 ViewModel만 검사한다.
/// (Dart에서는 모든 클래스가 인터페이스라 `implements`로 바꿔 끼울 수 있음)

const testRestaurants = [
  Restaurant(id: 1, name: '순두부', cuisine: '한식', price: 9000, distanceKm: 0.3, emoji: '🍲', area: ''),
  Restaurant(id: 2, name: '라멘', cuisine: '일식', price: 11000, distanceKm: 0.6, emoji: '🍜', area: ''),
  Restaurant(id: 3, name: '파스타', cuisine: '양식', price: 15000, distanceKm: 0.9, emoji: '🍝', area: ''),
  Restaurant(id: 4, name: '스시', cuisine: '일식', price: 25000, distanceKm: 1.6, emoji: '🍣', area: ''),
];

class FakeRestaurantRepository implements RestaurantRepository {
  bool fail = false;

  @override
  Future<List<Restaurant>> fetchRestaurants() async {
    if (fail) throw Exception('server down');
    return testRestaurants;
  }

  @override
  Future<String?> fetchReason(int restaurantId) async => 'reason $restaurantId';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeGroupRepository implements GroupRepository {
  final List<String> calls = []; // 어떤 HTTP 동작을 했는지 기록
  int _nextVoteId = 1;
  Group? saved;

  @override
  Future<Group> createGroup(String name, List<String> memberNames) async {
    calls.add('POST /groups');
    saved = Group(
        id: 1, name: name, members: [for (final n in memberNames) Member(name: n)]);
    return saved!;
  }

  @override
  Future<Group> updateMembers(Group group) async {
    calls.add('PATCH /groups/${group.id}');
    saved = group;
    return group;
  }

  @override
  Future<Vote> createVote(int groupId, String member, int restaurantId) async {
    calls.add('POST /votes');
    return Vote(
        id: _nextVoteId++, groupId: groupId, member: member, restaurantId: restaurantId);
  }

  @override
  Future<Vote> changeVote(int voteId, int restaurantId) async {
    calls.add('PATCH /votes/$voteId');
    return Vote(id: voteId, groupId: 1, member: '?', restaurantId: restaurantId);
  }

  @override
  Future<void> deleteVote(int voteId) async => calls.add('DELETE /votes/$voteId');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeWeatherRepository implements WeatherRepository {
  bool raining = false;

  @override
  Future<bool> isRaining() async => raining;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
