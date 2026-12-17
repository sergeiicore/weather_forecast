import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_forecast/core/constants/app_colors.dart';
import 'package:weather_forecast/core/l10n/strings.dart';
import 'package:weather_forecast/core/ui_kit/glass_panel.dart';
import 'package:weather_forecast/core/ui_kit/request_status.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_bloc.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_event.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_state.dart';
import 'package:weather_forecast/features/forecast/presentation/components/forecast_panel.dart';
import 'package:weather_forecast/features/forecast/presentation/components/forecast_skeleton.dart';
import 'package:weather_forecast/features/forecast/presentation/components/weather_header.dart';

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-.08, -.14),
            radius: .94,
            colors: dark ? AppColors.night : AppColors.day,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, viewport) {
              final inset = (viewport.maxWidth * .06).clamp(16.0, 140.0);
              final vertical = (viewport.maxHeight * .035).clamp(10.0, 48.0);
              return SingleChildScrollView(
                child: Container(
                  width: viewport.maxWidth,
                  constraints: BoxConstraints(minHeight: viewport.maxHeight),
                  padding: EdgeInsets.symmetric(
                    horizontal: inset,
                    vertical: vertical,
                  ),
                  child: BlocBuilder<ForecastBloc, ForecastState>(
                    builder: (context, state) {
                      return Column(
                        children: [
                          WeatherHeader(state),
                          if (state is ForecastLoaded)
                            ForecastPanel(
                              state,
                              availableHeight:
                                  viewport.maxHeight - vertical * 2,
                            )
                          else if (state is ForecastFailed)
                            Container(
                              alignment: Alignment.center,
                              constraints: BoxConstraints(
                                minHeight: viewport.maxHeight * .7,
                              ),
                              child: _ForecastError(state),
                            )
                          else
                            ForecastSkeleton(
                              availableHeight:
                                  viewport.maxHeight - vertical * 2,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ForecastError extends StatelessWidget {
  const _ForecastError(this.state);
  final ForecastFailed state;
  @override
  Widget build(BuildContext context) {
    final t = context.strings;

    void retry() {
      final city = state.city;
      context.read<ForecastBloc>().add(
        city == null
            ? ForecastRequested.random(t.code)
            : ForecastRequested(city),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: GlassPanel(child: RequestStatus(t.error, retry: retry)),
    );
  }
}
