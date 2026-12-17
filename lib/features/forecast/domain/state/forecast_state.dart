import 'package:weather_forecast/core/models/city.dart';
import 'package:weather_forecast/features/forecast/domain/models/forecast.dart';
import 'package:weather_forecast/features/forecast/domain/models/forecast_day.dart';

sealed class ForecastState {
  const ForecastState(this.city);
  final City? city;
}

final class ForecastInitial extends ForecastState {
  const ForecastInitial() : super(null);
}

final class ForecastLoading extends ForecastState {
  const ForecastLoading(super.city);
}

final class ForecastFailed extends ForecastState {
  const ForecastFailed(super.city);
}

final class ForecastLoaded extends ForecastState {
  const ForecastLoaded({
    required City city,
    required this.forecast,
    required this.hour,
    this.dayIndex = 0,
    this.followClock = true,
    this.refreshFailed = false,
  }) : super(city);
  final Forecast forecast;
  final int dayIndex;
  final int hour;
  final bool followClock;
  final bool refreshFailed;

  ForecastDay get day => forecast.days[dayIndex];
  int get selected => day.nearestHour(hour);

  ForecastLoaded copyWith({
    int? dayIndex,
    int? hour,
    bool? followClock,
    bool? refreshFailed,
  }) => ForecastLoaded(
    refreshFailed: refreshFailed ?? this.refreshFailed,
    city: city!,
    followClock: followClock ?? this.followClock,
    forecast: forecast,
    dayIndex: dayIndex ?? this.dayIndex,
    hour: hour ?? this.hour,
  );
}
