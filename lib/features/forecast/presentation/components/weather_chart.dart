import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:weather_forecast/core/constants/app_colors.dart';
import 'package:weather_forecast/core/l10n/strings.dart';
import 'package:weather_forecast/core/ui_kit/app_theme.dart';
import 'package:weather_forecast/features/forecast/domain/models/weather_hour.dart';

class WeatherChart extends StatelessWidget {
  const WeatherChart({
    required this.hours,
    required this.selectedHour,
    required this.onHourSelected,
    super.key,
  });
  final List<WeatherHour> hours;
  final int selectedHour;
  final ValueChanged<int> onHourSelected;
  @override
  Widget build(BuildContext context) {
    final t = context.strings;
    Widget arrow(int delta) {
      final next = selectedHour + delta;
      return IconButton(
        tooltip: delta < 0 ? t.previous : t.next,
        onPressed: next < 0 || next >= hours.length
            ? null
            : () => onHourSelected(next),
        icon: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: context.colors.onSurface.withValues(alpha: .2),
            ),
            color: context.colors.onSurface.withValues(alpha: .05),
          ),
          child: Icon(
            delta < 0 ? Icons.chevron_left : Icons.chevron_right,
            size: 19,
          ),
        ),
      );
    }

    return SizedBox(
      height: 132,
      child: Row(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final count = math.min(
                  hours.length,
                  (box.maxWidth / 62).floor().clamp(3, 8),
                );
                final start = (selectedHour - count ~/ 2).clamp(
                  0,
                  hours.length - count,
                );
                final visible = hours.sublist(start, start + count);
                final step = box.maxWidth / count;
                final values = visible
                    .map((h) => h.temperature)
                    .whereType<double>();
                final low = values.isEmpty ? 0 : values.reduce(math.min);
                final high = values.isEmpty ? 0 : values.reduce(math.max);
                double y(double? value) => value == null || high == low
                    ? 73
                    : 90 - 34 * (value - low) / (high - low);
                final points = [
                  for (int i = 0; i < count; i++)
                    visible[i].temperature == null
                        ? null
                        : Offset(step * (i + .5), y(visible[i].temperature)),
                ];
                double distance = 0;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (details) =>
                      distance += details.delta.dx,
                  onHorizontalDragEnd: (_) {
                    if (distance.abs() > 10) {
                      onHourSelected(
                        (selectedHour - distance.sign.toInt()).clamp(
                          0,
                          hours.length - 1,
                        ),
                      );
                    }
                    distance = 0;
                  },
                  onHorizontalDragStart: (_) => distance = 0,
                  child: CustomPaint(
                    painter: _Curve(points, context.colors.onSurface),
                    child: Row(
                      children: [
                        for (final (i, hour) in visible.indexed)
                          Expanded(
                            child: _HourLabel(
                              hour: hour,
                              selected: start + i == selectedHour,
                              onTap: () => onHourSelected(start + i),
                              top: y(hour.temperature) - 48,
                              narrow: step < 70,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [arrow(-1), arrow(1)],
          ),
        ],
      ),
    );
  }
}

class _HourLabel extends StatelessWidget {
  const _HourLabel({
    required this.hour,
    required this.selected,
    required this.onTap,
    required this.top,
    required this.narrow,
  });
  final WeatherHour hour;
  final bool selected;
  final VoidCallback onTap;
  final double top;
  final bool narrow;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: InkWell(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: top,
            child: Column(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? AppColors.gold : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hour.temperature == null
                      ? '—'
                      : '${hour.temperature!.round()}°',
                  style: TextStyle(
                    fontSize: narrow ? 17 : 22,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 24,
            child: Container(
              height: 7,
              width: 1,
              color: context.colors.onSurface.withValues(alpha: .14),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: selected
                    ? context.colors.onSurface.withValues(alpha: .15)
                    : null,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              child: Text(hour.time, style: const TextStyle(fontSize: 11)),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Curve extends CustomPainter {
  const _Curve(this.points, this.color);
  final List<Offset?> points;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        colors: [
          color.withValues(alpha: 0),
          color.withValues(alpha: .55),
          color.withValues(alpha: 0),
        ],
      ).createShader(Offset.zero & size);
    final path = Path();
    Offset? previous;
    for (final point in points) {
      if (point != null) {
        if (previous == null) {
          path.moveTo(point.dx, point.dy);
        } else {
          final mid = (previous.dx + point.dx) / 2;
          path.cubicTo(mid, previous.dy, mid, point.dy, point.dx, point.dy);
        }
      }
      previous = point;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_Curve oldDelegate) =>
      oldDelegate.points != points || oldDelegate.color != color;
}
