import 'package:weather_forecast/core/models/city.dart';

sealed class ForecastEvent {}

final class ForecastRequested extends ForecastEvent {
  ForecastRequested(City this.city) : language = null, refresh = false;
  ForecastRequested.random(String this.language) : city = null, refresh = false;
  ForecastRequested.refresh(City this.city) : language = null, refresh = true;
  final City? city;
  final String? language;
  final bool refresh;
}

final class DaySelected extends ForecastEvent {
  DaySelected(this.index);
  final int index;
}

final class HourSelected extends ForecastEvent {
  HourSelected(this.index);
  final int index;
}
