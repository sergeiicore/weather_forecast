import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weather_forecast/core/l10n/strings.dart';
import 'package:weather_forecast/core/ui_kit/app_theme.dart';
import 'package:weather_forecast/features/settings/domain/state/settings_bloc.dart';
import 'package:weather_forecast/features/settings/domain/state/settings_event.dart';

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key});
  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<SettingsBloc>();
    final t = context.strings;
    Widget option(
      String name,
      IconData icon,
      bool selected,
      VoidCallback onTap,
    ) => ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      selected: selected,
      selectedTileColor: context.colors.primary.withValues(alpha: .11),
      leading: Icon(icon, size: 20),
      title: Text(name),
      trailing: selected ? const Icon(Icons.check_rounded, size: 20) : null,
      onTap: onTap,
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 8),
      child: Text(
        text,
        style: TextStyle(fontSize: 13, color: context.colors.onSurfaceVariant),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                t.settings,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, size: 20),
            ),
          ],
        ),
        heading(t.theme),
        for (final entry in {
          ThemeMode.system: (t.system, Icons.brightness_auto_outlined),
          ThemeMode.light: (t.light, Icons.light_mode_outlined),
          ThemeMode.dark: (t.dark, Icons.dark_mode_outlined),
        }.entries)
          option(
            entry.value.$1,
            entry.value.$2,
            bloc.state.mode == entry.key,
            () => bloc.add(ThemeSelected(entry.key)),
          ),
        heading(t.language),
        for (final language in Strings.languages.entries)
          option(
            language.value,
            Icons.language,
            bloc.state.language == language.key,
            () => bloc.add(LanguageSelected(language.key)),
          ),
        Center(
          child: TextButton(
            onPressed: () => launchUrl(Uri.parse('https://www.geonames.org/')),
            child: Text(
              t.cityCredits,
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
