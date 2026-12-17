import 'package:flutter/material.dart';
import 'package:weather_forecast/core/l10n/strings.dart';
import 'package:weather_forecast/core/ui_kit/glass_panel.dart';
import 'package:weather_forecast/core/ui_kit/skeleton.dart';

class ForecastSkeleton extends StatelessWidget {
  const ForecastSkeleton({required this.availableHeight, super.key});
  final double availableHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final mobile = box.maxWidth < 720;
      final phone = box.maxWidth < 500;
      final height = mobile
          ? (availableHeight - 388).clamp(300.0, double.infinity)
          : (availableHeight - 254).clamp(325.0, double.infinity);
      const temperature = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SkeletonBox(136, 66),
          SizedBox(height: 22),
          SkeletonBox(178, 23),
        ],
      );
      const metric = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SkeletonBox(46, 9),
          SizedBox(height: 9),
          SkeletonBox(70, 16),
        ],
      );
      final summary = FittedBox(
        fit: mobile ? BoxFit.scaleDown : BoxFit.contain,
        child: phone
            ? const Row(
                children: [
                  temperature,
                  SizedBox(width: 32),
                  Column(children: [metric, SizedBox(height: 22), metric]),
                ],
              )
            : const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  temperature,
                  SizedBox(height: 44),
                  Row(children: [metric, SizedBox(width: 30), metric]),
                ],
              ),
      );
      const picture = Center(
        child: FractionallySizedBox(
          heightFactor: .75,
          widthFactor: .8,
          child: FittedBox(fit: BoxFit.scaleDown, child: SkeletonBox(330, 330)),
        ),
      );
      final days = GlassPanel(
        child: SizedBox(
          width: mobile ? null : 196 * (height / 390).clamp(1.0, 1.5),
          height: mobile ? 96 : 8 + 308 * (height / 390).clamp(1.0, 1.5),
          child: Flex(
            direction: mobile ? Axis.horizontal : Axis.vertical,
            children: List.generate(
              7,
              (_) => Expanded(
                child: mobile
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          SkeletonBox(19, 9),
                          SkeletonBox(21, 21),
                          SkeletonBox(23, 11),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          SkeletonBox(23, 23),
                          SkeletonBox(90, 13),
                          SkeletonBox(24, 13),
                        ],
                      ),
              ),
            ),
          ),
        ),
      );
      return Skeleton(
        label: context.strings.title,
        child: Column(
          children: [
            SizedBox(
              height: height,
              child: phone
                  ? Column(
                      children: [
                        const Expanded(flex: 5, child: picture),
                        Expanded(flex: 4, child: summary),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          flex: mobile ? 1 : 29,
                          child: mobile
                              ? summary
                              : Align(
                                  alignment: Alignment.centerLeft,
                                  child: SizedBox(
                                    width: (box.maxWidth * .25).clamp(210, 390),
                                    child: summary,
                                  ),
                                ),
                        ),
                        Expanded(
                          flex: mobile ? 1 : 42,
                          child: mobile
                              ? picture
                              : const FractionalTranslation(
                                  translation: Offset(-.055, 0),
                                  child: picture,
                                ),
                        ),
                        if (!mobile)
                          Expanded(
                            flex: 29,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: days,
                            ),
                          ),
                      ],
                    ),
            ),
            if (mobile) ...[const SizedBox(height: 12), days],
            SizedBox(height: mobile ? 14 : 20),
            SizedBox(
              height: 132,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final line in [0, 1, 2])
                    if (line == 1)
                      const SkeletonBox(double.infinity, 2)
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(
                          ((box.maxWidth - 40) / 62).floor().clamp(3, 8),
                          (_) => line == 0
                              ? const SkeletonBox(38, 18)
                              : const SkeletonBox(32, 9),
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(
              height: 48,
              child: Center(child: SkeletonBox(150, 10)),
            ),
          ],
        ),
      );
    },
  );
}
