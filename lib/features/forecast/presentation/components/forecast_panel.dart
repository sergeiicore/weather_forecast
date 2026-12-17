import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weather_forecast/core/l10n/strings.dart';
import 'package:weather_forecast/core/ui_kit/app_theme.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_bloc.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_event.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_state.dart';
import 'package:weather_forecast/features/forecast/presentation/components/conditions.dart';
import 'package:weather_forecast/features/forecast/presentation/components/day_picker.dart';
import 'package:weather_forecast/features/forecast/presentation/components/weather_chart.dart';

import 'package:weather_forecast/features/forecast/presentation/components/weather_summary.dart';

class ForecastPanel extends StatelessWidget {
  const ForecastPanel(this.state, {required this.availableHeight, super.key});
  final ForecastLoaded state;
  final double availableHeight;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.strings;
      final hours = state.day.hours;
      final index = state.selected;
      final hour = hours[index];
      final condition = Condition.from(hour.code, isDay: hour.isDay);
      final mobile = box.maxWidth < 720;
      void select(int i) => context.read<ForecastBloc>().add(HourSelected(i));
      final picture = Center(
        child: Transform.scale(
          scale: 1.08,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 510, maxHeight: 445),
            child: SizedBox.expand(
              child: condition == Condition.unknown
                  ? const SizedBox.shrink()
                  : Image.asset(
                      'assets/weather/${condition.name}.png',
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
            ),
          ),
        ),
      );
      final summary = WeatherSummary(hour, compact: box.maxWidth < 500);
      return CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              select(index - 1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              select(index + 1),
        },
        child: Focus(
          autofocus: true,
          child: Column(
            children: [
              SizedBox(
                height: mobile
                    ? (availableHeight - 388).clamp(300, double.infinity)
                    : (availableHeight - 254).clamp(325, double.infinity),
                child: mobile && box.maxWidth < 500
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(flex: 5, child: picture),
                          Expanded(
                            flex: 4,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: summary,
                            ),
                          ),
                        ],
                      )
                    : mobile
                    ? Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: summary,
                            ),
                          ),
                          Expanded(child: picture),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            flex: 29,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: (box.maxWidth * .25).clamp(210, 390),
                                child: FittedBox(child: summary),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 42,
                            child: FractionalTranslation(
                              translation: const Offset(-.055, 0),
                              child: picture,
                            ),
                          ),
                          Expanded(
                            flex: 29,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: DayPicker(state),
                            ),
                          ),
                        ],
                      ),
              ),
              if (mobile) ...[
                const SizedBox(height: 12),
                DayPicker(state, horizontal: true),
              ],
              SizedBox(height: mobile ? 14 : 20),
              WeatherChart(
                hours: hours,
                selectedHour: index,
                onHourSelected: select,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        [
                          t.local,
                          state.forecast.timezoneLabel,
                          if (state.refreshFailed) t.refreshFailed,
                        ].join(' · '),
                        style: TextStyle(
                          fontSize: 12,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Open-Meteo',
                    onPressed: () =>
                        launchUrl(Uri.parse('https://open-meteo.com/')),
                    icon: Icon(
                      Icons.info_outline,
                      size: 15,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
