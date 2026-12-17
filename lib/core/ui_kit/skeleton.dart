import 'package:flutter/material.dart';
import 'package:weather_forecast/core/constants/app_colors.dart';

class Skeleton extends StatefulWidget {
  const Skeleton({required this.label, required this.child, super.key});
  final String label;
  final Widget child;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shimmer.value = 1;
    } else if (!_shimmer.isAnimating) {
      _shimmer.repeat();
    }
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    child: MediaQuery.disableAnimationsOf(context)
        ? widget.child
        : AnimatedBuilder(
            animation: _shimmer,
            child: widget.child,
            builder: (context, child) => ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) {
                final x = _shimmer.value * 4 - 2;
                return LinearGradient(
                  begin: Alignment(x - 1, -.15),
                  end: Alignment(x + 1, .15),
                  colors: AppColors.shimmer,
                ).createShader(bounds);
              },
              child: child,
            ),
          ),
  );
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox(this.width, this.height, {super.key});
  final double width, height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .19),
      borderRadius: BorderRadius.circular(height / 2),
    ),
  );
}
