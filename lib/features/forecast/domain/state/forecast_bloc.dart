import 'dart:async';
import 'dart:math';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_forecast/features/city_search/data/city_repository.dart';
import 'package:weather_forecast/features/forecast/data/forecast_repository.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_event.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_state.dart';

class ForecastBloc extends Bloc<ForecastEvent, ForecastState> {
  ForecastBloc(this._cities, this._repository, this._preferences)
    : super(const ForecastInitial()) {
    on<ForecastRequested>(_onRequested, transformer: restartable());
    on<DaySelected>((event, emit) {
      final current = state;
      if (current is ForecastLoaded &&
          event.index >= 0 &&
          event.index < current.forecast.days.length) {
        emit(
          current.copyWith(
            dayIndex: event.index,
            hour: current.forecast.currentHour,
            followClock: true,
          ),
        );
      }
    });
    on<HourSelected>((event, emit) {
      final current = state;
      if (current is! ForecastLoaded) return;
      final hours = current.day.hours;
      if (event.index < 0 || event.index >= hours.length) return;
      emit(current.copyWith(hour: hours[event.index].hour, followClock: false));
    });
  }
  Timer? _timer;
  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  final CityRepository _cities;
  final ForecastRepository _repository;
  final SharedPreferences? _preferences;

  String _randomCityName() {
    const cities = [
      'Tokyo',
      'Paris',
      'Lisbon',
      'Oslo',
      'Helsinki',
      'Madrid',
      'Vienna',
      'London',
      'Rome',
      'Berlin',
      'Sydney',
      'Seoul',
    ];
    final choices = cities
        .where((name) => name != _preferences?.get('lastStart'))
        .toList();
    return choices[Random().nextInt(choices.length)];
  }

  Future<void> _onRequested(
    ForecastRequested event,
    Emitter<ForecastState> emit,
  ) async {
    var city = event.city;
    _timer?.cancel();
    if (!event.refresh) emit(ForecastLoading(city));
    try {
      if (city == null) {
        final name = _randomCityName();
        final matches = await _cities.searchCities(
          name,
          language: event.language!,
        );
        if (emit.isDone) return;
        city = matches.first;
        try {
          await _preferences?.setString('lastStart', name);
        } catch (error) {
          debugPrint('Cannot remember start city: ${error.runtimeType}');
        }
        if (emit.isDone) return;
        emit(ForecastLoading(city));
      }
      final forecast = await _repository.fetchForecast(city);
      if (emit.isDone) return;
      final previous = state;
      if (event.refresh && previous is ForecastLoaded) {
        final day = forecast.days.indexWhere(
          (d) => d.date == previous.day.date,
        );
        final follow = previous.followClock || day < 0;
        emit(
          ForecastLoaded(
            city: city,
            forecast: forecast,
            dayIndex: day < 0 ? 0 : day,
            hour: follow ? forecast.currentHour : previous.hour,
            followClock: follow,
          ),
        );
      } else {
        emit(
          ForecastLoaded(
            city: city,
            forecast: forecast,
            hour: forecast.currentHour,
          ),
        );
      }
    } catch (error) {
      debugPrint('Forecast unavailable: ${error.runtimeType}');
      if (emit.isDone) return;
      final previous = state;
      if (event.refresh && previous is ForecastLoaded) {
        emit(previous.copyWith(refreshFailed: true));
      } else {
        emit(ForecastFailed(city));
      }
    } finally {
      if (!emit.isDone && !isClosed && state is ForecastLoaded) {
        _scheduleRefresh();
      }
    }
  }

  void _scheduleRefresh() {
    final now = DateTime.now().toUtc();
    final next = DateTime.utc(
      now.year,
      now.month,
      now.day,
      now.hour,
      (now.minute ~/ 15 + 1) * 15,
      2,
    );
    _timer = Timer(next.difference(now), () {
      final city = state.city;
      if (!isClosed && city != null) add(ForecastRequested.refresh(city));
    });
  }
}
