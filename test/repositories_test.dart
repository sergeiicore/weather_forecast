import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_forecast/core/models/city.dart';
import 'package:weather_forecast/core/network/http_client.dart';
import 'package:weather_forecast/features/city_search/data/city_repository.dart';
import 'package:weather_forecast/features/forecast/data/forecast_repository.dart';

void main() {
  test('Cyrillic input works in English and translates by place ID', () async {
    final requests = <Uri>[];
    final repository = CityRepository(
      HttpClient(
        MockClient((request) async {
          requests.add(request.url);
          const place = {'id': 524901, 'latitude': 55.75, 'longitude': 37.61};
          return http.Response.bytes(
            utf8.encode(
              jsonEncode(
                request.url.path == '/v1/search'
                    ? {
                        'results': [
                          {...place, 'name': 'Москва'},
                        ],
                      }
                    : {...place, 'name': 'Moscow'},
              ),
            ),
            200,
          );
        }),
      ),
    );
    final city = (await repository.searchCities(
      'Москва',
      language: 'en',
    )).single;
    expect(requests.single.queryParameters['language'], 'ru');
    expect(city.language, 'ru');
    expect(await repository.translatedLabel(city.id!, 'en'), 'Moscow');
    expect(requests.last.queryParameters, {'id': '524901', 'language': 'en'});
  });

  test(
    'uses current readings only for the matching local date and hour',
    () async {
      final api = HttpClient(
        MockClient(
          (_) async => http.Response(
            jsonEncode({
              'current': {
                'time': '2026-12-17T23:45',
                'temperature_2m': -2.4,
                'wind_speed_10m': 4.7,
                'relative_humidity_2m': 86,
                'is_day': 0,
                'weather_code': 3,
              },
              'hourly': {
                'time': ['2026-12-17T23:00', '2026-12-18T23:00'],
                'temperature_2m': [1, 2],
                'wind_speed_10m': [9, 12],
                'relative_humidity_2m': [73, 75],
              },
            }),
            200,
          ),
        ),
      );
      final forecast = await ForecastRepository(
        api,
      ).fetchForecast(const City(name: 'Test', latitude: 1, longitude: 2));
      expect(forecast.currentHour, 23);
      final now = forecast.days.first.hours.single;
      expect(
        [now.temperature, now.wind, now.humidity, now.isDay, now.code],
        [-2.4, 4.7, 86, false, 3],
      );
      final tomorrow = forecast.days.last.hours.single;
      expect(
        [tomorrow.temperature, tomorrow.wind, tomorrow.humidity],
        [2, 12, 75],
      );
    },
  );

  test('search uses Russian geocoding and parses locations', () async {
    late Uri requested;
    final api = HttpClient(
      MockClient((request) async {
        requested = request.url;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'results': [
                {
                  'name': 'Москва',
                  'latitude': 55.75,
                  'longitude': 37.61,
                  'admin1': 'Москва',
                  'country': 'Россия',
                },
              ],
            }),
          ),
          200,
        );
      }),
    );

    final cities = await CityRepository(api).searchCities('Москва');

    expect(requested.host, 'geocoding-api.open-meteo.com');
    expect(requested.queryParameters['language'], 'ru');
    expect(requested.queryParameters['name'], 'Москва');
    expect(cities.single.locationLabel, 'Москва, Россия');
  });

  test(
    'forecast groups local dates and preserves null separately from zero',
    () async {
      late Uri requested;
      final api = HttpClient(
        MockClient((request) async {
          requested = request.url;
          return http.Response(
            jsonEncode({
              'timezone': 'Europe/Moscow',
              'timezone_abbreviation': 'MSK',
              'current': {'time': '2026-11-30T12:00'},
              'hourly': {
                'time': ['2026-11-30T23:00', '2026-12-01T00:00'],
                'temperature_2m': [0, null],
              },
            }),
            200,
          );
        }),
      );
      const city = City(name: 'Токио', latitude: 35.6, longitude: 139.7);

      final forecast = await ForecastRepository(api).fetchForecast(city);

      expect(requested.host, 'api.open-meteo.com');
      expect(requested.queryParameters['forecast_days'], '7');
      expect(requested.queryParameters['timezone'], 'auto');
      expect(
        requested.queryParameters['current'],
        'temperature_2m,weather_code,wind_speed_10m,relative_humidity_2m,is_day',
      );
      expect(
        requested.queryParameters['hourly'],
        'temperature_2m,weather_code,wind_speed_10m,relative_humidity_2m,is_day',
      );
      expect(forecast.days.last.minimum, isNull);
      expect(forecast.timezoneLabel, 'MSK');
      expect(forecast.currentTime, '2026-11-30T12:00');
      expect(forecast.days.map((day) => day.date), [
        '2026-11-30',
        '2026-12-01',
      ]);
      expect(forecast.days.first.hours.single.temperature, 0);
      expect(forecast.days.last.hours.single.temperature, isNull);
    },
  );

  test('search returns empty list when there are no matches', () async {
    final api = HttpClient(MockClient((_) async => http.Response('{}', 200)));
    expect(
      await CityRepository(api).searchCities('Несуществующий город'),
      isEmpty,
    );
  });

  test('non-success response throws a client exception', () async {
    final api = HttpClient(
      MockClient((_) async => http.Response('unavailable', 503)),
    );
    await expectLater(
      CityRepository(api).searchCities('Москва'),
      throwsA(isA<http.ClientException>()),
    );
  });

  test('search decodes UTF-8 response bytes', () async {
    final body = utf8.encode(
      jsonEncode({
        'results': [
          {'name': 'Казань', 'latitude': 55.8, 'longitude': 49.1},
        ],
      }),
    );
    final api = HttpClient(
      MockClient((_) async => http.Response.bytes(body, 200)),
    );
    expect(
      (await CityRepository(api).searchCities('Казань')).single.name,
      'Казань',
    );
  });

  test('empty or misaligned hourly data throws a format exception', () async {
    final api = HttpClient(
      MockClient(
        (_) async => http.Response(
          jsonEncode({
            'hourly': {'time': [], 'temperature_2m': []},
          }),
          200,
        ),
      ),
    );
    await expectLater(
      ForecastRepository(
        api,
      ).fetchForecast(const City(name: 'Тест', latitude: 1, longitude: 1)),
      throwsA(isA<FormatException>()),
    );
  });
}
