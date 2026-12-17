import 'package:flutter/material.dart';

extension LocalizedContext on BuildContext {
  Strings get strings => Strings(Localizations.localeOf(this).languageCode);
}

class Strings {
  const Strings(this.code);
  final String code;
  bool get ru => code == 'ru';
  List<String> get weekdays => ru
      ? const [
          'Понедельник',
          'Вторник',
          'Среда',
          'Четверг',
          'Пятница',
          'Суббота',
          'Воскресенье',
        ]
      : const [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday',
        ];
  String get clearSky => ru ? 'Ясно' : 'Clear';
  String get partly => ru ? 'Малооблачно' : 'Partly cloudy';
  String get cloud => ru ? 'Пасмурно' : 'Overcast';
  String get rain => ru ? 'Дождь' : 'Rain';
  String get storm => ru ? 'Гроза' : 'Thunderstorm';
  String get snow => ru ? 'Снег' : 'Snow';
  String get fog => ru ? 'Туман' : 'Fog';
  String get wind => ru ? 'Ветер' : 'Wind';
  String get windUnit => ru ? 'км/ч' : 'km/h';
  String get humidity => ru ? 'Влажность' : 'Humidity';
  String get cityCredits =>
      ru ? 'Названия городов · GeoNames' : 'City names · GeoNames';
  String shortWeekday(int index) => ru
      ? const ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'][index]
      : weekdays[index].substring(0, 3);

  String number(num value) => value == value.truncate()
      ? value.toInt().toString()
      : ru
      ? value.toString().replaceAll('.', ',')
      : value.toString();
  static const languages = {'ru': 'Русский', 'en': 'English'};
  String get title => ru ? 'Погода на неделю' : 'Weekly Weather';
  String get clear => ru ? 'Очистить' : 'Clear';
  String get hint => ru ? 'Введите город' : 'Enter a city';
  String get search => ru ? 'Найти' : 'Search';
  String get connection => ru
      ? 'Проверьте соединение или попробуйте позже.'
      : 'Check your connection or try again later.';
  String get searching => ru ? 'Поиск города' : 'Searching';
  String get failed => ru ? 'Поиск недоступен' : 'Search unavailable';
  String get empty => ru ? 'Город не найден' : 'City not found';
  String get error =>
      ru ? 'Не удалось загрузить прогноз' : 'Could not load forecast';
  String get retry => ru ? 'Повторить' : 'Retry';
  String get local => ru ? 'Местное время' : 'Local time';
  String get refreshFailed =>
      ru ? 'Не удалось обновить данные' : 'Update failed';
  String get previous => ru ? 'Предыдущий час' : 'Previous hour';
  String get next => ru ? 'Следующий час' : 'Next hour';
  String get missing => ru ? 'Нет данных' : 'No data';
  String get settings => ru ? 'Настройки' : 'Settings';
  String get system => ru ? 'Как в системе' : 'System';
  String get light => ru ? 'Светлая' : 'Light';
  String get dark => ru ? 'Тёмная' : 'Dark';
  String get language => ru ? 'Язык' : 'Language';
  String get theme => ru ? 'Тема' : 'Theme';
}
