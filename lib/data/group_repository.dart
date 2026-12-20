import '../model/group.dart';
import '../model/vote.dart';
import 'api_client.dart';

/// 그룹 · 멤버 취향 · 투표를 json-server에 저장한다.
class GroupRepository {
  final ApiClient api;
  GroupRepository(this.api);

  /// 화면① 그룹 만들기 → POST /groups
  Future<Group> createGroup(String name, List<String> memberNames) async {
    final json = await api.post('groups', {
      'name': name,
      'members': memberNames.map((n) => {'name': n, 'preference': null}).toList(),
    });
    return Group.fromJson(json as Map<String, dynamic>);
  }

  /// 화면② 취향 저장 → PATCH /groups/:id (members 전체를 바꿈)
  Future<Group> updateMembers(Group group) async {
    final json = await api.patch('groups/${group.id}', {
      'members': group.members.map((m) => m.toJson()).toList(),
    });
    return Group.fromJson(json as Map<String, dynamic>);
  }

  /// 화면④ 첫 투표 → POST /votes
  Future<Vote> createVote(int groupId, String member, int restaurantId) async {
    final json = await api.post('votes', {
      'groupId': groupId,
      'member': member,
      'restaurantId': restaurantId,
    });
    return Vote.fromJson(json as Map<String, dynamic>);
  }

  /// 화면④ 마음 바꾸기 (같은 멤버의 재투표) → PATCH /votes/:id
  Future<Vote> changeVote(int voteId, int restaurantId) async {
    final json =
        await api.patch('votes/$voteId', {'restaurantId': restaurantId});
    return Vote.fromJson(json as Map<String, dynamic>);
  }

  /// 화면⑤ 다시 투표 → DELETE /votes/:id
  Future<void> deleteVote(int voteId) async {
    await api.delete('votes/$voteId');
  }
}
