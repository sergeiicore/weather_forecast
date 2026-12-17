import 'package:weather_forecast/features/forecast/domain/models/forecast_day.dart';

class Forecast {
  const Forecast({
    required this.days,
    required this.timezoneLabel,
    required this.currentTime,
  });

  final List<ForecastDay> days;
  final String timezoneLabel;
  final String currentTime;
  int get currentHour => int.parse(currentTime.substring(11, 13));
}
