import 'package:weather_forecast/core/models/city.dart';
import 'package:weather_forecast/core/network/http_client.dart';
import 'package:weather_forecast/features/forecast/domain/models/forecast.dart';
import 'package:weather_forecast/features/forecast/domain/models/forecast_day.dart';
import 'package:weather_forecast/features/forecast/domain/models/weather_hour.dart';

class ForecastRepository {
  ForecastRepository(this.api);
  final HttpClient api;
  bool _validTime(String time) =>
      time.length >= 16 && DateTime.tryParse('${time}Z') != null;
  Future<Forecast> fetchForecast(City city) async {
    const fields =
        'temperature_2m,weather_code,wind_speed_10m,relative_humidity_2m,is_day';
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '${city.latitude}',
      'longitude': '${city.longitude}',
      'current': fields,
      'daily': 'temperature_2m_min,temperature_2m_max,weather_code',
      'hourly': fields,
      'forecast_days': '7',
      'timezone': 'auto',
    });
    final json = await api.getJson(uri);
    final current = json['current'] as Map<String, dynamic>?;
    final currentTime = current?['time'] as String?;
    final hourly = json['hourly'] as Map<String, dynamic>;
    final times = (hourly['time'] as List).cast<String>();
    final temperatures = hourly['temperature_2m'] as List;
    if (times.isEmpty || temperatures.length != times.length) {
      throw const FormatException(
        'Forecast contains no aligned hourly measurements',
      );
    }
    if (currentTime == null ||
        !_validTime(currentTime) ||
        times.any((time) => !_validTime(time))) {
      throw const FormatException('Missing or invalid local time');
    }
    final grouped = <String, List<WeatherHour>>{};
    for (var i = 0; i < times.length; i++) {
      final time = times[i];
      final now = currentTime.startsWith(time.substring(0, 13));
      num? value(String key) {
        if (now && current?[key] != null) return current![key] as num;
        final list = hourly[key] as List?;
        return list != null && i < list.length ? list[i] as num? : null;
      }

      final date = time.substring(0, 10);
      grouped
          .putIfAbsent(date, () => [])
          .add(
            WeatherHour(
              wind: value('wind_speed_10m')?.toDouble(),
              humidity: value('relative_humidity_2m')?.toInt(),
              code: value('weather_code')?.toInt(),
              isDay: value('is_day') != 0,
              time: time.substring(11, 16),
              temperature: value('temperature_2m')?.toDouble(),
            ),
          );
    }
    if (grouped.values
        .expand((hours) => hours)
        .every((hour) => hour.temperature == null)) {
      throw const FormatException('No temperature readings');
    }
    final daily = json['daily'] as Map?;
    ForecastDay buildDay(String date, List<WeatherHour> hours) {
      final index = (daily?['time'] as List?)?.indexOf(date) ?? -1;
      Object? field(String key) {
        final values = daily?[key] as List?;
        return values != null && index >= 0 && index < values.length
            ? values[index]
            : null;
      }

      return ForecastDay(
        date: date,
        code: (field('weather_code') as num?)?.toInt(),
        hours: hours,
        minimum: (field('temperature_2m_min') as num?)?.toDouble(),
        maximum: (field('temperature_2m_max') as num?)?.toDouble(),
      );
    }

    final abbreviation = json['timezone_abbreviation'] as String?;
    final timezone = json['timezone'] as String? ?? '';
    return Forecast(
      days: grouped.entries
          .map((entry) => buildDay(entry.key, entry.value))
          .toList(),
      timezoneLabel: abbreviation == null || abbreviation.isEmpty
          ? timezone
          : abbreviation,
      currentTime: currentTime,
    );
  }
}
