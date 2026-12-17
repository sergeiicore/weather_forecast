import 'package:flutter/material.dart';

sealed class SettingsEvent {}

final class LanguageSelected extends SettingsEvent {
  LanguageSelected(this.language);
  final String language;
}

final class ThemeSelected extends SettingsEvent {
  ThemeSelected(this.mode);
  final ThemeMode mode;
}
