import 'package:flutter/material.dart';
import 'package:weather_forecast/core/l10n/strings.dart';
import 'package:weather_forecast/features/forecast/domain/models/weather_hour.dart';
import 'package:weather_forecast/features/forecast/presentation/components/conditions.dart';

class WeatherSummary extends StatelessWidget {
  const WeatherSummary(this.hour, {required this.compact, super.key});
  final WeatherHour hour;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.strings;
    final condition = Condition.from(hour.code, isDay: hour.isDay);
    Widget metric(IconData icon, String name, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15),
            const SizedBox(width: 5),
            Text(name, style: const TextStyle(fontSize: 11)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w300),
        ),
      ],
    );
    final temp = hour.temperature;
    final temperature = temp == null
        ? Text(t.missing)
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${temp.round()}',
                key: const Key('temperature'),
                style: const TextStyle(
                  fontSize: 96,
                  height: 1.04,
                  letterSpacing: -6,
                  fontVariations: [FontVariation('wght', 200)],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 10, left: 5),
                child: Text('°C', style: TextStyle(fontSize: 27)),
              ),
            ],
          );
    final description = Text(
      condition.label(t),
      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w300),
    );
    final wind = metric(
      Icons.air,
      t.wind,
      hour.wind == null ? '—' : '${t.number(hour.wind!)} ${t.windUnit}',
    );
    final humidity = metric(
      Icons.water_drop_outlined,
      t.humidity,
      hour.humidity == null ? '—' : '${hour.humidity}%',
    );
    if (compact) {
      return Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [temperature, description],
          ),
          const SizedBox(width: 32),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [wind, const SizedBox(height: 14), humidity],
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        temperature,
        const SizedBox(height: 10),
        description,
        const SizedBox(height: 40),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [wind, const SizedBox(width: 26), humidity],
        ),
      ],
    );
  }
}
