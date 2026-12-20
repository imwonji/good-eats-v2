/// 식당 한 곳. json-server `/restaurants` 한 줄과 1:1.
class Restaurant {
  final int id;
  final String name;
  final String cuisine;
  final int price; // 1인 가격(원)
  final double distanceKm; // 신촌역 기준 거리 (지도 API 대신 db.json에 미리 넣음)
  final String emoji;
  final String area;

  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.price,
    required this.distanceKm,
    required this.emoji,
    required this.area,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        cuisine: json['cuisine'] as String,
        price: (json['price'] as num).toInt(),
        distanceKm: (json['distanceKm'] as num).toDouble(),
        emoji: json['emoji'] as String? ?? '🍽️',
        area: json['area'] as String? ?? '',
      );
}
