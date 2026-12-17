import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_forecast/core/constants/app_colors.dart';
import 'package:weather_forecast/core/l10n/strings.dart';
import 'package:weather_forecast/core/ui_kit/app_theme.dart';
import 'package:weather_forecast/core/ui_kit/glass_panel.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_bloc.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_event.dart';
import 'package:weather_forecast/features/forecast/domain/state/forecast_state.dart';
import 'package:weather_forecast/features/forecast/presentation/components/conditions.dart';

class DayPicker extends StatelessWidget {
  const DayPicker(this.state, {this.horizontal = false, super.key});
  final ForecastLoaded state;
  final bool horizontal;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.strings;
      final mobile = horizontal;
      final scale = mobile ? 1.0 : (box.maxHeight / 390).clamp(1.0, 1.5);
      final days = state.forecast.days;
      Widget item(int i) {
        final day = days[i];
        final active = i == state.dayIndex;
        final condition = Condition.from(day.code);
        final weekday = DateTime.parse(day.date).weekday - 1;
        final name = t.weekdays[weekday];
        final high = day.maximum;
        final icon = Icon(condition.icon, size: 21 * scale);
        final label = Text(
          mobile ? t.shortWeekday(weekday) : name,
          style: TextStyle(fontSize: 13 * scale, fontWeight: FontWeight.w500),
        );
        final temp = Text(
          high == null ? '—' : '${high.round()}°',
          style: TextStyle(fontSize: 14 * scale),
        );
        final bar = Container(
          width: mobile ? 23 : 3,
          height: mobile ? 3 : 25,
          decoration: BoxDecoration(
            color: active ? AppColors.gold : null,
            borderRadius: BorderRadius.circular(4),
          ),
        );
        return Semantics(
          selected: active,
          child: InkWell(
            key: ValueKey(day.date),
            onTap: () => context.read<ForecastBloc>().add(DaySelected(i)),
            child: mobile
                ? SizedBox(
                    width: ((box.maxWidth - 10) / days.length).clamp(36, 110),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        bar,
                        label,
                        icon,
                        FittedBox(child: temp),
                      ],
                    ),
                  )
                : SizedBox(
                    height: 44 * scale,
                    child: Row(
                      children: [
                        bar,
                        const SizedBox(width: 10),
                        icon,
                        const SizedBox(width: 12),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                label,
                                Text(
                                  condition.label(t),
                                  style: TextStyle(
                                    fontSize: 11 * scale,
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        temp,
                        const SizedBox(width: 12),
                      ],
                    ),
                  ),
          ),
        );
      }

      return SizedBox(
        width: mobile ? null : 196 * scale,
        child: GlassPanel(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: mobile
                ? SizedBox(
                    height: 88,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: List.generate(days.length, item),
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(days.length, item),
                  ),
          ),
        ),
      );
    },
  );
}
