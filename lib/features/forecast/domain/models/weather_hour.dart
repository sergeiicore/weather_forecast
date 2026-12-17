class WeatherHour {
  const WeatherHour({
    required this.time,
    this.temperature,
    this.wind,
    this.humidity,
    this.code,
    this.isDay = true,
  });

  final String time;
  int get hour => int.parse(time.substring(0, 2));
  final double? temperature, wind;
  final int? humidity, code;
  final bool isDay;
}
