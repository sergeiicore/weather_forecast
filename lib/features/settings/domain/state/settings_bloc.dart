import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:weather_forecast/features/settings/domain/state/settings_event.dart';
import 'package:weather_forecast/features/settings/domain/state/settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(SharedPreferences? preferences)
    : super(
        SettingsState(
          preferences?.get(_language) == 'en' ? 'en' : 'ru',
          ThemeMode.values.firstWhere(
            (mode) => mode.name == preferences?.get(_theme),
            orElse: () => ThemeMode.system,
          ),
        ),
      ) {
    Future<void> save(String key, String value) async {
      try {
        await preferences?.setString(key, value);
      } catch (error) {
        debugPrint('Settings storage unavailable: ${error.runtimeType}');
      }
    }

    on<LanguageSelected>((event, emit) async {
      emit(SettingsState(event.language, state.mode));
      await save(_language, event.language);
    });
    on<ThemeSelected>((event, emit) async {
      emit(SettingsState(state.language, event.mode));
      await save(_theme, event.mode.name);
    });
  }
  static const _language = 'language';
  static const _theme = 'theme';
}
