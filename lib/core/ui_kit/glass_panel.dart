import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:weather_forecast/core/constants/app_colors.dart';
import 'package:weather_forecast/core/ui_kit/app_theme.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRRect(
      borderRadius: AppTheme.radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppTheme.radius,
            border: Border.all(color: colors.onSurface.withValues(alpha: .17)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.surface.withValues(alpha: .96),
                colors.surface.withValues(alpha: .78),
              ],
            ),
          ),
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );
  }
}

Future<void> showWeatherPanel(
  BuildContext context, {
  required Widget child,
  bool settings = false,
}) => showDialog<void>(
  context: context,
  barrierColor: AppColors.barrier,
  builder: (context) {
    final size = MediaQuery.sizeOf(context);
    final mobile = size.width < 600;
    return Dialog(
      backgroundColor: AppColors.transparent,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      alignment: settings && !mobile ? Alignment.topRight : Alignment.topCenter,
      insetPadding: EdgeInsets.only(
        top: size.height < 500
            ? 10
            : mobile
            ? 24
            : 80,
        left: 14,
        right: settings && !mobile ? size.width * .06 : 14,
        bottom: 12,
      ),
      constraints: BoxConstraints(maxWidth: settings ? 360 : 520),
      child: GlassPanel(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: child,
        ),
      ),
    );
  },
);
