/// 고를 수 있는 음식 종류 (db.json restaurants.cuisine 과 같은 값).
const List<String> kCuisines = ['한식', '일식', '중식', '양식', '분식', '아시안'];

/// 멤버 한 명의 취향.
class Preference {
  final Set<String> cuisines;
  final int budget; // 1인 최대 예산(원)
  final double maxDistanceKm;

  const Preference({
    required this.cuisines,
    required this.budget,
    required this.maxDistanceKm,
  });

  factory Preference.fromJson(Map<String, dynamic> json) => Preference(
        cuisines: (json['cuisines'] as List).cast<String>().toSet(),
        budget: (json['budget'] as num).toInt(),
        maxDistanceKm: (json['maxDistanceKm'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'cuisines': cuisines.toList(),
        'budget': budget,
        'maxDistanceKm': maxDistanceKm,
      };
}

class Member {
  final String name;
  final Preference? preference; // 아직 입력 안 했으면 null

  const Member({required this.name, this.preference});

  Member copyWith({Preference? preference}) =>
      Member(name: name, preference: preference ?? this.preference);

  factory Member.fromJson(Map<String, dynamic> json) => Member(
        name: json['name'] as String,
        preference: json['preference'] == null
            ? null
            : Preference.fromJson(json['preference'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'preference': preference?.toJson(),
      };
}

/// 그룹. json-server `/groups` 한 줄과 1:1.
class Group {
  final int id;
  final String name;
  final List<Member> members;

  const Group({required this.id, required this.name, required this.members});

  Group copyWith({List<Member>? members}) =>
      Group(id: id, name: name, members: members ?? this.members);

  factory Group.fromJson(Map<String, dynamic> json) => Group(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        members: (json['members'] as List)
            .map((m) => Member.fromJson(m as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'members': members.map((m) => m.toJson()).toList(),
      };
}
