import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_forecast/core/l10n/strings.dart';
import 'package:weather_forecast/core/network/http_client.dart';
import 'package:weather_forecast/core/ui_kit/app_theme.dart';
import 'package:weather_forecast/features/city_search/data/city_repository.dart';
import 'package:weather_forecast/features/forecast/data/forecast_repository.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_bloc.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_event.dart';
import 'package:weather_forecast/features/forecast/presentation/weather_page.dart';
import 'package:weather_forecast/features/settings/domain/state/settings_bloc.dart';
import 'package:weather_forecast/features/settings/domain/state/settings_state.dart';

class WeatherApp extends StatelessWidget {
  const WeatherApp({required this.api, super.key, this.preferences});
  final HttpClient api;
  final SharedPreferences? preferences;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider(create: (_) => CityRepository(api)),
      RepositoryProvider(create: (_) => ForecastRepository(api)),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SettingsBloc(preferences)),
        BlocProvider(
          create: (context) =>
              ForecastBloc(
                context.read<CityRepository>(),
                context.read<ForecastRepository>(),
                preferences,
              )..add(
                ForecastRequested.random(
                  context.read<SettingsBloc>().state.language,
                ),
              ),
        ),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settings) => MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => context.strings.title,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('ru'), Locale('en')],
          locale: Locale(settings.language),
          theme: AppTheme.build(Brightness.light),
          darkTheme: AppTheme.build(Brightness.dark),
          themeMode: settings.mode,
          home: const WeatherPage(),
        ),
      ),
    ),
  );
}
