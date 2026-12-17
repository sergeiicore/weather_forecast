import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_forecast/core/l10n/strings.dart';
import 'package:weather_forecast/core/models/city.dart';
import 'package:weather_forecast/core/ui_kit/glass_panel.dart';
import 'package:weather_forecast/core/ui_kit/skeleton.dart';
import 'package:weather_forecast/features/city_search/data/city_repository.dart';
import 'package:weather_forecast/features/city_search/presentation/city_search.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_bloc.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_event.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_state.dart';
import 'package:weather_forecast/features/settings/presentation/settings_panel.dart';

class WeatherHeader extends StatelessWidget {
  const WeatherHeader(this.state, {super.key});
  final ForecastState state;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.strings;
      final current = state;
      final mobile = box.maxWidth < 720;
      final date = current is ForecastLoaded
          ? MaterialLocalizations.of(
              context,
            ).formatFullDate(DateTime.parse(current.day.date))
          : '';
      final location = TextButton(
        key: const Key('location'),
        style: TextButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.onSurface,
        ),
        onPressed: () => showWeatherPanel(
          context,
          child: Builder(
            builder: (dialog) => CitySearch(
              onSelected: (city) {
                Navigator.pop(dialog);
                context.read<ForecastBloc>().add(ForecastRequested(city));
              },
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_on_outlined, size: 20),
            const SizedBox(width: 5),
            Flexible(
              child: state.city == null && state is! ForecastFailed
                  ? Semantics(
                      label: t.search,
                      child: const SkeletonBox(148, 14),
                    )
                  : _LocationLabel(
                      key: ValueKey((state.city, t.code)),
                      city: state.city,
                      language: t.code,
                    ),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 21),
          ],
        ),
      );
      final label = Text(
        date,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w300),
      );
      return Column(
        children: [
          Row(
            children: [
              if (!mobile) const SizedBox(width: 48),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(child: location),
                    if (!mobile) ...[
                      const SizedBox(width: 14),
                      Flexible(
                        child: FittedBox(fit: BoxFit.scaleDown, child: label),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: t.settings,
                icon: const Icon(Icons.tune_rounded, size: 21),
                onPressed: () => showWeatherPanel(
                  context,
                  settings: true,
                  child: const SettingsPanel(),
                ),
              ),
            ],
          ),
          if (mobile) label,
        ],
      );
    },
  );
}

class _LocationLabel extends StatefulWidget {
  const _LocationLabel({required this.city, required this.language, super.key});
  final City? city;
  final String language;
  @override
  State<_LocationLabel> createState() => _LocationLabelState();
}

class _LocationLabelState extends State<_LocationLabel> {
  Future<String>? translation;
  @override
  void initState() {
    super.initState();
    final city = widget.city;
    if (city != null && city.id != null && city.language != widget.language) {
      translation = context.read<CityRepository>().translatedLabel(
        city.id!,
        widget.language,
      );
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
    future: translation,
    builder: (context, snapshot) => Text(
      snapshot.data ?? widget.city?.locationLabel ?? context.strings.hint,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 16),
    ),
  );
}
