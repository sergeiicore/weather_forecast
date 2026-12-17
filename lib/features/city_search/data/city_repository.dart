import 'package:weather_forecast/core/models/city.dart';
import 'package:weather_forecast/core/network/http_client.dart';

class CityRepository {
  CityRepository(this.api);
  final HttpClient api;
  Future<List<City>> searchCities(
    String query, {
    String language = 'ru',
  }) async {
    final queryLanguage = RegExp('[А-Яа-яЁё]').hasMatch(query)
        ? 'ru'
        : language;
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '8',
      'language': queryLanguage,
      'format': 'json',
    });
    final json = await api.getJson(uri);
    final results = json['results'];
    if (results == null) return [];
    return (results as List)
        .cast<Map<String, dynamic>>()
        .map((result) => _city(result, queryLanguage))
        .toList();
  }

  Future<String> translatedLabel(int id, String language) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/get', {
      'id': '$id',
      'language': language,
    });
    final result = await api.getJson(uri);
    return _city(result, language).locationLabel;
  }

  City _city(Map<String, dynamic> result, String language) => City(
    id: result['id'] as int?,
    language: language,
    name: result['name'] as String,
    latitude: (result['latitude'] as num).toDouble(),
    longitude: (result['longitude'] as num).toDouble(),
    region: result['admin1'] as String?,
    country: result['country'] as String?,
  );
}
