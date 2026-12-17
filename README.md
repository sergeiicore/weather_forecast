# Погода на неделю

Сайт: [Погода на неделю](https://sergeiicore.github.io/weather_forecast/).

При каждом открытии сайт показывает погоду в случайном городе. Нажмите на название города, чтобы найти свой. Выберите день и час на графике, чтобы посмотреть температуру, ветер и влажность по местному времени.

Для запуска нужны [FVM](https://fvm.app/) и доступ в интернет.

```sh
fvm install
fvm flutter pub get
fvm flutter run -d chrome
```


Прогноз предоставляет [Open-Meteo](https://open-meteo.com/), названия городов — [GeoNames](https://www.geonames.org/). Температура на графике округлена до целых градусов. [Лицензия на данные](https://creativecommons.org/licenses/by/4.0/).
