/// 11000 → "11,000원"
String won(int price) {
  final s = price
      .toString()
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
  return '$s원';
}
