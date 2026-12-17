import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_forecast/core/network/http_client.dart';
import 'package:weather_forecast/weather_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences? preferences;
  try {
    preferences = await SharedPreferences.getInstance();
  } catch (error) {
    debugPrint('Settings storage unavailable: ${error.runtimeType}');
  }
  runApp(
    RepositoryProvider<HttpClient>(
      create: (_) => HttpClient(http.Client()),
      dispose: (api) => api.close(),
      child: Builder(
        builder: (context) => WeatherApp(
          api: context.read<HttpClient>(),
          preferences: preferences,
        ),
      ),
    ),
  );
}
