import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/group_repository.dart';
import '../data/restaurant_repository.dart';
import '../data/weather_repository.dart';
import '../model/group.dart';
import '../model/restaurant.dart';
import '../model/vote.dart';
import 'scoring.dart';

/// 화면①~⑤가 함께 보는 상태 한 곳 (SSOT).
/// 알고 있는 것: 그룹 · 멤버 취향 · 식당 목록 · 날씨 · 투표 · 순위 · 결과.
/// 모르는 것: 데이터가 json-server에서 오는지 (Repository에게 맡김), 화면이 어떻게 생겼는지.
class GroupViewModel extends ChangeNotifier {
  final GroupRepository _groups;
  final RestaurantRepository _restaurants;
  final WeatherRepository _weather;
  final Random _random; // 투표 순서 섞기 (테스트에서는 고정값을 넣는다)

  GroupViewModel({
    required GroupRepository groups,
    required RestaurantRepository restaurants,
    required WeatherRepository weather,
    Random? random,
  })  : _groups = groups,
        _restaurants = restaurants,
        _weather = weather,
        _random = random ?? Random();

  // ---------- 상태 ----------
  Group? _group;
  List<Restaurant> _restaurantList = [];
  bool _raining = false;
  final Map<String, Vote> _votesByMember = {}; // 멤버 한 명당 한 표
  List<String> _voteOrder = []; // 무작위 투표 순서
  Future<void>? _candidatesFuture;

  Group? get group => _group;
  List<Member> get members => _group?.members ?? const [];
  bool get raining => _raining;
  int get ratedCount => members.where((m) => m.preference != null).length;

  // ---------- 화면① 그룹 만들기 ----------
  Future<void> createGroup(String name, List<String> memberNames) async {
    _group = await _groups.createGroup(name, memberNames);
    _votesByMember.clear();
    _shuffleOrder();
    notifyListeners();
  }

  // ---------- 화면② 취향 입력 ----------
  /// 서버 저장(PATCH)이 성공한 뒤에만 상태를 바꾼다 → 화면과 db.json이 어긋나지 않음.
  Future<void> savePreference(String memberName, Preference preference) async {
    final g = _group;
    if (g == null) throw StateError('그룹이 없어요');
    final updated = g.copyWith(
      members: [
        for (final m in g.members)
          m.name == memberName ? m.copyWith(preference: preference) : m,
      ],
    );
    _group = await _groups.updateMembers(updated);
    notifyListeners(); // → 화면③ 순위가 바로 다시 계산됨
  }

  // ---------- 화면③ 후보 목록 ----------
  /// FutureBuilder가 볼 Future. 한 번 만들고 재사용한다 (build마다 새로 부르지 않음).
  Future<void> get candidatesFuture => _candidatesFuture ??= _loadCandidates();

  void reloadCandidates() {
    _candidatesFuture = _loadCandidates();
    notifyListeners();
  }

  Future<void> _loadCandidates() async {
    final results = await Future.wait([
      _restaurants.fetchRestaurants(),
      _weather.isRaining(), // 실패해도 false를 돌려줌
    ]);
    _restaurantList = results[0] as List<Restaurant>;
    _raining = results[1] as bool;
    notifyListeners();
  }

  /// 취향 점수순 후보. 멤버 취향 · 날씨가 바뀌면 다시 계산.
  List<ScoredRestaurant> get ranked =>
      rankRestaurants(_restaurantList, members, raining: _raining);

  ScoredRestaurant? scoredById(int id) {
    for (final s in ranked) {
      if (s.id == id) return s;
    }
    return null;
  }

  // ---------- 화면④ 투표 ----------
  Vote? voteOf(String member) => _votesByMember[member];

  /// 다음 차례: 섞은 순서에서 아직 투표하지 않은 첫 사람. 모두 했으면 null.
  /// (사용자 A 리뷰: 누가 투표할지 매번 직접 고르는 것이 불편함)
  String? get nextVoter {
    for (final name in _voteOrder) {
      if (!_votesByMember.containsKey(name)) return name;
    }
    return null;
  }

  void _shuffleOrder() =>
      _voteOrder = [for (final m in members) m.name]..shuffle(_random);

  int votesFor(int restaurantId) =>
      _votesByMember.values.where((v) => v.restaurantId == restaurantId).length;

  List<String> votersFor(int restaurantId) => [
        for (final e in _votesByMember.entries)
          if (e.value.restaurantId == restaurantId) e.key
      ];

  int get totalVotes => _votesByMember.length;
  bool get allVoted => members.isNotEmpty && totalVotes == members.length;

  /// 첫 투표는 POST, 같은 멤버가 마음을 바꾸면 PATCH.
  Future<void> vote(String member, int restaurantId) async {
    final g = _group;
    if (g == null) throw StateError('그룹이 없어요');
    final existing = _votesByMember[member];
    if (existing != null && existing.restaurantId == restaurantId) return;
    final saved = existing == null
        ? await _groups.createVote(g.id, member, restaurantId)
        : await _groups.changeVote(existing.id, restaurantId);
    _votesByMember[member] = saved;
    notifyListeners();
  }

  // ---------- 화면⑤ 결과 ----------
  /// 최다 득표. 동점이면 취향 점수가 높은 곳 (그다음은 ranked 순서).
  ScoredRestaurant? get winner {
    if (_votesByMember.isEmpty) return null;
    ScoredRestaurant? best;
    var bestVotes = -1;
    for (final s in ranked) {
      final v = votesFor(s.id);
      if (v > bestVotes) {
        best = s;
        bestVotes = v;
      }
    }
    return bestVotes > 0 ? best : null;
  }

  /// 결과 아래에 보여 줄 백업 후보 2곳 (중간고사 D-6 유지).
  List<ScoredRestaurant> get backups {
    final w = winner;
    return ranked.where((s) => s.id != w?.id).take(2).toList();
  }

  Future<String?> fetchReason(int restaurantId) =>
      _restaurants.fetchReason(restaurantId);

  Future<void> resetVotes() async {
    final ids = _votesByMember.values.map((v) => v.id).toList();
    await Future.wait(ids.map(_groups.deleteVote));
    _votesByMember.clear();
    _shuffleOrder();
    notifyListeners();
  }

  /// 새 그룹으로 처음부터.
  void startOver() {
    _group = null;
    _votesByMember.clear();
    notifyListeners();
  }
}
