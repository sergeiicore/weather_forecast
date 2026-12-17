import 'package:weather_forecast/features/forecast/domain/models/weather_hour.dart';

class ForecastDay {
  const ForecastDay({
    required this.date,
    required this.hours,
    this.minimum,
    this.maximum,
    this.code,
  });

  final String date;
  final int? code;
  final List<WeatherHour> hours;

  final double? minimum, maximum;

  int nearestHour(int hour) {
    int distance(WeatherHour h) => (h.hour - hour).abs();
    return hours.indexOf(
      hours.reduce((a, b) => distance(a) <= distance(b) ? a : b),
    );
  }
}
