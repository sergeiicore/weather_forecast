import 'package:flutter/material.dart';
import 'package:weather_forecast/core/l10n/strings.dart';

enum Condition {
  sun(Icons.wb_sunny_outlined),
  moon(Icons.nightlight_outlined),
  partly(Icons.wb_cloudy_outlined),
  night(Icons.nights_stay_outlined),
  cloud(Icons.cloud_outlined),
  rain(Icons.water_drop_outlined),
  storm(Icons.thunderstorm_outlined),
  snow(Icons.ac_unit),
  fog(Icons.foggy),
  unknown(Icons.help_outline);

  const Condition(this.icon);
  final IconData icon;
  static Condition from(int? code, {bool isDay = true}) => switch (code) {
    0 => isDay ? sun : moon,
    1 || 2 => isDay ? partly : night,
    3 => cloud,
    45 || 48 => fog,
    71 || 73 || 75 || 77 || 85 || 86 => snow,
    95 || 96 || 99 => storm,
    51 ||
    53 ||
    55 ||
    56 ||
    57 ||
    61 ||
    63 ||
    65 ||
    66 ||
    67 ||
    80 ||
    81 ||
    82 => rain,
    _ => unknown,
  };
  String label(Strings t) => switch (this) {
    sun || moon => t.clearSky,
    partly || night => t.partly,
    cloud => t.cloud,
    rain => t.rain,
    storm => t.storm,
    snow => t.snow,
    fog => t.fog,
    unknown => '—',
  };
}
