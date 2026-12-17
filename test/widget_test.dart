import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_forecast/core/network/http_client.dart';
import 'package:weather_forecast/features/forecast/presentation/components/forecast_skeleton.dart';
import 'package:weather_forecast/features/forecast/presentation/components/weather_chart.dart';
import 'package:weather_forecast/weather_app.dart';

void main() {
  testWidgets('forecast placeholders shimmer without showing loading text', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ForecastSkeleton(availableHeight: 600),
          ),
        ),
      ),
    );
    final mask = find.descendant(
      of: find.byType(ForecastSkeleton),
      matching: find.byType(ShaderMask),
    );
    final initial = tester.widget<ShaderMask>(mask);
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.widget<ShaderMask>(mask), isNot(same(initial)));
    expect(find.text('Загружаем прогноз'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('skeleton stays still with reduced motion at different widths', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final width in [320.0, 768.0, 1440.0]) {
      await tester.binding.setSurfaceSize(Size(width, 700));
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: width * .06),
                  child: const ForecastSkeleton(availableHeight: 640),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 1),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(ForecastSkeleton), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    }
  });

  testWidgets(
    'changing language translates the same city without resetting the forecast',
    (tester) async {
      final requests = <Uri>[];
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        WeatherApp(
          api: HttpClient(
            MockClient((request) async {
              requests.add(request.url);
              const city = {
                'id': 524901,
                'latitude': 55.75,
                'longitude': 37.61,
              };
              return switch (request.url.path) {
                '/v1/search' => _json({
                  'results': [
                    {...city, 'name': 'Москва', 'country': 'Россия'},
                  ],
                }),
                '/v1/get' => _json({
                  ...city,
                  'name': 'Moscow',
                  'country': 'Russia',
                }),
                _ => _forecast(),
              };
            }),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Москва, Россия'), findsOneWidget);
      expect(tester.getCenter(find.byType(Image)).dx, closeTo(691, 1));
      await tester.tap(find.byTooltip('Следующий час'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Настройки'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Moscow, Russia'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);
      expect(requests.last.queryParameters, {'id': '524901', 'language': 'en'});
      expect(requests.where((uri) => uri.path == '/v1/forecast'), hasLength(1));
      await tester.tap(find.text('Русский'));
      await tester.pumpAndSettle();
      expect(find.text('Москва, Россия'), findsOneWidget);
    },
  );

  testWidgets('saved dark theme overrides light system during loading', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'theme': 'dark'});
    final dispatcher = tester.binding.platformDispatcher;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);
    dispatcher.platformBrightnessTestValue = Brightness.light;
    final response = Completer<http.Response>();
    await tester.pumpWidget(
      WeatherApp(
        preferences: await SharedPreferences.getInstance(),
        api: HttpClient(MockClient((_) => response.future)),
      ),
    );
    final skeleton = tester.element(find.byType(ForecastSkeleton));
    expect(Theme.of(skeleton).brightness, Brightness.dark);
    response.complete(http.Response('', 503));
    await tester.pumpAndSettle();
  });

  testWidgets('uses system brightness while waiting for the first forecast', (
    tester,
  ) async {
    final response = Completer<http.Response>();
    final dispatcher = tester.binding.platformDispatcher;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);
    dispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpWidget(
      WeatherApp(api: HttpClient(MockClient((_) => response.future))),
    );
    await tester.pump();
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(ForecastSkeleton))).brightness;
    expect(brightness(), Brightness.light);
    dispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(brightness(), Brightness.dark);
    response.complete(http.Response('', 503));
    await tester.pumpAndSettle();
    expect(find.text('Повторить'), findsOneWidget);
  });
  testWidgets(
    'missing forecast readings show retry instead of invented values',
    (tester) async {
      await _open(
        tester,
        (_) async => _json({
          'current': {'time': '2026-12-17T10:15'},
          'hourly': {
            'time': ['2026-12-17T10:00'],
            'temperature_2m': [null],
          },
        }),
      );
      expect(find.byType(WeatherChart), findsNothing);
      expect(find.text('Не удалось загрузить прогноз'), findsOneWidget);
      expect(find.text('Повторить'), findsOneWidget);
    },
  );

  testWidgets('uses the full window and adapts without losing the city', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(1800, 1000));
    await tester.pumpWidget(_app((_) async => _forecast()));
    await tester.pumpAndSettle();
    final chart = find.byType(WeatherChart);
    expect(tester.getSize(chart).width, greaterThan(1500));
    expect(tester.getBottomLeft(chart).dy, greaterThan(850));
    for (final size in [
      const Size(768, 1024),
      const Size(320, 568),
      const Size(900, 410),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpAndSettle();
      expect(find.text('Осло'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets(
    'retries failed search and clears results with keyboard visible',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var attempts = 0;
      await tester.pumpWidget(
        _app(
          (_) async => ++attempts == 1 ? http.Response('', 503) : _starter(),
        ),
      );
      await tester.pumpAndSettle();
      await _search(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 750);
      addTearDown(tester.view.resetViewInsets);
      await tester.enterText(find.byType(TextField), 'Осло');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Повторить'));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsOneWidget);
      await tester.tap(find.byTooltip('Очистить'));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      expect(attempts, 2);
    },
  );
  testWidgets('refreshes current weather and preserves a manual choice', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      WeatherApp(
        api: HttpClient(
          MockClient((request) async {
            if (request.url.path == '/v1/search') return _starter();
            calls++;
            return _forecast(currentHour: calls == 1 ? 10 : 11);
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('70%'), findsOneWidget);
    await tester.pump(const Duration(minutes: 16));
    await tester.pumpAndSettle();
    expect(find.text('80%'), findsOneWidget);
    await tester.tap(find.byTooltip('Предыдущий час'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 16));
    await tester.pumpAndSettle();
    expect(calls, greaterThanOrEqualTo(3));
    expect(find.text('70%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('2026-11-30')));
    await tester.pumpAndSettle();
    expect(find.text('80%'), findsOneWidget);
  });

  testWidgets('failed refresh keeps the forecast and retries automatically', (
    tester,
  ) async {
    var offline = false;
    var currentHour = 10;
    await _open(tester, (_) async {
      if (offline) return http.Response('', 503);
      return _forecast(currentHour: currentHour);
    });
    offline = true;
    await tester.pump(const Duration(minutes: 16));
    await tester.pumpAndSettle();
    expect(find.text('70%'), findsOneWidget);
    expect(find.textContaining('Не удалось обновить данные'), findsOneWidget);
    offline = false;
    currentHour = 11;
    await tester.pump(const Duration(minutes: 16));
    await tester.pumpAndSettle();
    expect(find.text('80%'), findsOneWidget);
    expect(find.textContaining('Не удалось обновить данные'), findsNothing);
  });

  testWidgets('starts with API requests and keeps settings available', (
    tester,
  ) async {
    final paths = <String>[];
    await tester.pumpWidget(
      WeatherApp(
        api: HttpClient(
          MockClient((request) async {
            paths.add(request.url.path);
            if (request.url.path == '/v1/search') return _starter();
            return _forecast();
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(paths, ['/v1/search', '/v1/forecast']);
    expect(find.byType(WeatherChart), findsOneWidget);
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await _search(tester);
    await tester.pumpAndSettle();
    expect(find.text('Enter a city'), findsOneWidget);
    expect(paths, hasLength(2));
  });
  testWidgets(
    'debounces typing, rejects late responses and avoids duplicate submit',
    (tester) async {
      final requests = <String>[];
      final lateResponse = Completer<http.Response>();
      await tester.pumpWidget(
        _app((request) async {
          final query = request.url.queryParameters['name']!;
          requests.add(query);
          if (query == 'Рост') return lateResponse.future;
          return _json({
            'results': [
              {'name': 'Ростов', 'latitude': 47, 'longitude': 39},
            ],
          });
        }),
      );
      await tester.pumpAndSettle();
      await _search(tester);
      final input = find.byType(TextField);
      await tester.enterText(input, 'Ро');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(input, 'Рост');
      await tester.pump(const Duration(milliseconds: 349));
      expect(requests, isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      expect(requests, ['Рост']);
      await tester.enterText(input, 'Ростов');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      lateResponse.complete(_json({}));
      await tester.pump(const Duration(milliseconds: 500));
      expect(requests, ['Рост', 'Ростов']);
      expect(find.text('Ростов'), findsNWidgets(2));
      await tester.binding.setSurfaceSize(const Size(1240, 880));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpAndSettle();
      expect(find.text('Ростов'), findsNWidgets(2));
    },
  );

  for (final width in [320.0, 390.0, 1440.0]) {
    testWidgets('shows the forecast and selects an hour at width $width', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 920));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _open(tester, (_) async => _forecast());
      await tester.pumpAndSettle();

      expect(find.text('Ростов-на-Дону'), findsOneWidget);
      expect(find.text('Местное время · GMT+3'), findsOneWidget);
      expect(find.text('10:00'), findsOneWidget);
      expect(find.text('70%'), findsOneWidget);

      expect(find.text('Гроза'), findsOneWidget);
      expect(find.text('12,5 км/ч'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(find.text('09:00'), findsOneWidget);
      expect(
        find.image(const AssetImage('assets/weather/moon.png')),
        findsOneWidget,
      );
      expect(find.text('Осадки'), findsNothing);
      final chart = find.byType(WeatherChart);
      await tester.ensureVisible(chart);
      await tester.pumpAndSettle();
      final bounds = tester.getRect(chart);

      await tester.tapAt(bounds.centerRight - const Offset(70, 0));
      await tester.pump();
      expect(find.text('11:00'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const ValueKey('2026-12-01')));
      await tester.tap(find.byKey(const ValueKey('2026-12-01')));
      await tester.pump();
      expect(find.text('11:00'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('2026-12-02')));
      await tester.pump();
      expect(find.text('12:00'), findsOneWidget);
      expect(find.text('Нет данных'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('2026-12-01')));
      await tester.tap(find.byKey(const ValueKey('2026-12-01')));
      await tester.pumpAndSettle();
      expect(find.text('11:00'), findsOneWidget);
      await tester.ensureVisible(chart);
      await tester.drag(chart, const Offset(120, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<WeatherChart>(chart).selectedHour, 0);
      await tester.drag(chart, const Offset(-120, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<WeatherChart>(chart).selectedHour, 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('selects a city and displays its forecast timezone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final requests = <Uri>[];
    await tester.pumpWidget(
      _app((request) async {
        requests.add(request.url);
        if (request.url.path == '/v1/search') {
          if (request.url.queryParameters['name'] == 'xx') return _json({});
          return _json({
            'results': [
              {
                'name': 'Берлин',
                'country': 'Германия',
                'latitude': 52.52,
                'longitude': 13.41,
              },
              {
                'name': 'Берлин',
                'country': 'США',
                'admin1': 'Нью-Гэмпшир',
                'latitude': 44.47,
                'longitude': -71.19,
              },
            ],
          });
        }
        return _forecast(
          zone: request.url.queryParameters['latitude'] == '52.52'
              ? 'GMT+1'
              : 'GMT+3',
        );
      }),
    );
    await tester.pumpAndSettle();

    expect(requests, isEmpty);
    await tester.pumpAndSettle();
    await _search(tester);
    await tester.enterText(find.byType(TextField), 'xx');
    await tester.pump();
    await tester.tap(find.byTooltip('Найти'));
    await tester.pumpAndSettle();
    expect(find.text('Город не найден'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Берлин');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Нью-Гэмпшир, США'), findsOneWidget);
    await tester.tap(find.text('Германия'));
    await tester.pumpAndSettle();

    expect(find.text('Берлин, Германия'), findsOneWidget);
    expect(find.text('Местное время · GMT+1'), findsOneWidget);
    expect(requests.last.queryParameters['longitude'], '13.41');
    await _search(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Берлин');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Нью-Гэмпшир, США'));
    await tester.pumpAndSettle();
    expect(requests.last.queryParameters['longitude'], '-71.19');
    expect(tester.takeException(), isNull);
  });

  testWidgets('invalid stored preferences fall back to usable defaults', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'theme': 'unavailable',
      'language': 42,
    });
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      WeatherApp(
        api: HttpClient(
          MockClient(
            (request) async =>
                request.url.path == '/v1/search' ? _starter() : _forecast(),
          ),
        ),
        preferences: preferences,
      ),
    );
    await tester.pumpAndSettle();
    await _search(tester);
    expect(find.text('Введите город'), findsOneWidget);
    expect(find.byType(WeatherChart), findsOneWidget);
  });
  testWidgets('closing search ignores pending results', (tester) async {
    final response = Completer<http.Response>();
    var started = false;
    await tester.pumpWidget(
      _app((_) async {
        started = true;
        return response.future;
      }),
    );
    await _search(tester);
    await tester.enterText(find.byType(TextField), 'Рим');
    await tester.pump(const Duration(milliseconds: 400));
    expect(started, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    response.complete(_json({}));
    await tester.pumpAndSettle();
  });
  testWidgets('a late response cannot replace the newly selected city', (
    tester,
  ) async {
    final first = Completer<http.Response>();
    var requests = 0;
    await tester.pumpWidget(
      _app((request) async {
        if (request.url.path == '/v1/search') {
          return _json({
            'results': [
              {
                'name': request.url.queryParameters['name'],
                'latitude': requests == 0 ? 47 : 52,
                'longitude': 39,
              },
            ],
          });
        }
        requests++;
        return requests == 1 ? first.future : _forecast(zone: 'GMT+1');
      }),
    );
    Future<void> choose(String city) async {
      await _search(tester);
      await tester.enterText(find.byType(TextField), city);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byType(ListTile));
      await tester.pump();
    }

    await choose('Ростов');
    await tester.pump();
    expect(find.byType(ForecastSkeleton), findsOneWidget);
    expect(find.byType(WeatherChart), findsNothing);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await choose('Берлин');
    await tester.pumpAndSettle();
    expect(find.text('Местное время · GMT+1'), findsOneWidget);
    first.complete(_forecast(zone: 'GMT+3'));
    await tester.pumpAndSettle();
    expect(find.text('Берлин'), findsOneWidget);
    expect(find.text('Местное время · GMT+1'), findsOneWidget);
    expect(requests, 2);
  });

  testWidgets('retries a failed forecast', (tester) async {
    var requests = 0;
    await _open(tester, (_) async {
      requests++;
      return requests == 1 ? http.Response('', 503) : _forecast();
    });
    await tester.pumpAndSettle();

    expect(find.text('Не удалось загрузить прогноз'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();

    expect(requests, 2);
    expect(find.byType(WeatherChart), findsOneWidget);
  });
}

Future<void> _open(
  WidgetTester tester,
  Future<http.Response> Function(http.Request) forecast,
) async {
  await tester.pumpWidget(
    _app((request) async {
      if (request.url.path == '/v1/search') {
        return _json({
          'results': [
            {'name': 'Ростов-на-Дону', 'latitude': 47, 'longitude': 39},
          ],
        });
      }
      return forecast(request);
    }),
  );
  await _search(tester);
  await tester.enterText(find.byType(TextField), 'Ростов');
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Ростов-на-Дону'));
  await tester.pumpAndSettle();
}

WeatherApp _app(
  Future<http.Response> Function(http.Request) handler,
) => WeatherApp(
  api: HttpClient(
    MockClient((request) async {
      if (request.url.path == '/v1/search' &&
          request.url.queryParameters['name']!.contains(RegExp('[A-Za-z]')) &&
          request.url.queryParameters['name'] != 'xx') {
        return _starter();
      }
      if (request.url.queryParameters['latitude'] == '10.0') return _forecast();
      return handler(request);
    }),
  ),
);
http.Response _starter() => _json({
  'results': [
    {'name': 'Осло', 'latitude': 10, 'longitude': 20},
  ],
});

http.Response _forecast({String zone = 'GMT+3', int currentHour = 10}) =>
    _json({
      'timezone_abbreviation': zone,
      'current': {'time': '2026-11-30T$currentHour:45'},
      'daily': {
        'time': ['2026-11-30', '2026-12-01', '2026-12-02'],
        'temperature_2m_min': [1, -12, 5],
        'temperature_2m_max': [3, 4, 6],
      },
      'hourly': {
        'time': [
          '2026-11-30T09:00',
          '2026-11-30T10:00',
          '2026-11-30T11:00',
          '2026-12-01T00:00',
          '2026-12-01T11:00',
          '2026-12-02T00:00',
          '2026-12-02T12:00',
        ],
        'wind_speed_10m': [1, 12.5, 0, 1, 1, 1, 1],
        'is_day': [0, 1, 1, 0, 1, 0, 1],
        'weather_code': [0, 95, 3, 2, 2, 3, 3],
        'relative_humidity_2m': [60, 70, 80, 40, 50, 45, 55],
        'temperature_2m': [1, 2.5, 3, -12, 4, 5, null],
      },
    });

http.Response _json(Object value) => http.Response.bytes(
  utf8.encode(jsonEncode(value)),
  200,
  headers: {'content-type': 'application/json'},
);

Future<void> _search(WidgetTester tester) async {
  await tester.pump();
  await tester.tap(find.byKey(const Key('location')));
  await tester.pump(const Duration(milliseconds: 30));
  await tester.pump(const Duration(milliseconds: 350));
}
