/// 투표 한 표. json-server `/votes` 한 줄과 1:1. 멤버 한 명당 한 표.
class Vote {
  final int id;
  final int groupId;
  final String member;
  final int restaurantId;

  const Vote({
    required this.id,
    required this.groupId,
    required this.member,
    required this.restaurantId,
  });

  factory Vote.fromJson(Map<String, dynamic> json) => Vote(
        id: (json['id'] as num).toInt(),
        groupId: (json['groupId'] as num).toInt(),
        member: json['member'] as String,
        restaurantId: (json['restaurantId'] as num).toInt(),
      );
}
