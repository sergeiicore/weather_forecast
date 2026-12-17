class City {
  const City({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.id,
    this.language,
    this.region,
    this.country,
  });

  final int? id;
  final String? language;
  final String name;
  final double latitude;
  final double longitude;
  final String? region;
  final String? country;

  String get locationLabel =>
      [name, if (details.isNotEmpty) details].join(', ');
  String get details {
    final parts = <String>[name];
    for (final value in [region, country]) {
      final clean = value?.trim();
      if (clean != null &&
          clean.isNotEmpty &&
          !parts.any((part) => part.toLowerCase() == clean.toLowerCase())) {
        parts.add(clean);
      }
    }
    return parts.skip(1).join(', ');
  }
}
