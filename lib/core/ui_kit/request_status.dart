import 'package:flutter/material.dart';
import 'package:weather_forecast/core/l10n/strings.dart';
import 'package:weather_forecast/core/ui_kit/app_theme.dart';

class RequestStatus extends StatelessWidget {
  const RequestStatus(
    this.title, {
    super.key,
    this.retry,
    this.compact = false,
    this.empty = false,
  });
  final String title;
  final VoidCallback? retry;
  final bool compact, empty;
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: compact ? 12 : 26,
        horizontal: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 42 : 74,
            height: compact ? 42 : 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary.withValues(alpha: .09),
            ),
            child: Icon(
              empty ? Icons.search_off_rounded : Icons.cloud_off_outlined,
              color: colors.primary,
              size: compact ? 22 : 34,
            ),
          ),
          SizedBox(height: compact ? 10 : 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 16 : 23,
              fontWeight: FontWeight.w400,
            ),
          ),
          if (retry != null) ...[
            const SizedBox(height: 6),
            Text(
              context.strings.connection,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: colors.primary.withValues(alpha: .12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
              ),
              onPressed: retry,
              icon: const Icon(Icons.refresh_rounded, size: 19),
              label: Text(context.strings.retry),
            ),
          ],
        ],
      ),
    );
  }
}
