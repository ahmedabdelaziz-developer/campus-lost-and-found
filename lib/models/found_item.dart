class FoundItem {
  final Map<String, dynamic> raw;

  FoundItem(this.raw);

  String get id =>
      (raw['itemId'] ?? raw['ItemId'] ?? raw['id'] ?? raw['Id'] ?? '').toString();

  String get itemName =>
      (raw['itemName'] ?? raw['ItemName'] ?? 'Found Item').toString();

  String get description =>
      (raw['description'] ?? raw['Description'] ?? '').toString();

  String get animeImageUrl => (raw['animeImageUrl'] ?? '').toString().trim();
}
