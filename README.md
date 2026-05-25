# Расписание ФА (furshed)

Flutter-приложение для просмотра расписания Финансового университета на базе [ruz.fa.ru](https://ruz.fa.ru).

## Требования

- Flutter SDK >= 3.0
- Dart SDK >= 3.0

Установка Flutter: https://docs.flutter.dev/get-started/install

---

## Быстрый старт — запуск релизного приложения (`furshed`)

```bash
cd furshed
flutter pub get
flutter run
```

Выберите целевую платформу:
- **macOS** → `flutter run -d macos`
- **Windows** → `flutter run -d windows`
- **iOS-симулятор** → `flutter run -d ios`
- **Android-эмулятор** → `flutter run -d android`
- **Chrome** → `flutter run -d chrome`

> Рекомендуется запускать под родную ОС: на macOS — macOS или iOS, на Windows — Windows.

---

## CORS-прокси для ruz.fa.ru

Если приложение не может получить данные (CORS-ошибка в Chrome или эмуляторе Android), запустите локальный прокси:

```bash
cd first/flutter_application_1
dart pub get
dart run server.dart
```

Прокси поднимается на `http://localhost:3000` и перенаправляет запросы на `https://ruz.fa.ru/api/`.

После запуска прокси в коде приложения замените хост с `ruz.fa.ru` на `localhost:3000`.

---

## Структура репозитория

| Папка | Описание |
|-------|----------|
| `furshed/` | **Релизное приложение** — расписание с поиском и календарём |
| `first/flutter_application_1/` | CORS-прокси для ruz.fa.ru (`server.dart`) |
| `statefull/` | Знакомство с StatefulWidget |
| `flutter_calendar_view/` | Пример виджета календаря с pub.dev |
| `provider/` | Передача данных между виджетами через Provider |
| `news_list/` | Загрузка данных через HTTP API |
| `netbloc/netbloc/` | Запросы к ruz.fa.ru через BLoC |
| `time_scheduler_table/` | Виджет расписания с pub.dev |
| `flbloc/flbloc/` | Архитектура BLoC |
| `seacher/` | Поиск преподавателя с debounce (`debounced_search_bar.dart`) |
| `go_router_example/` | Навигация через go_router |

---

## Roadmap

1. `first/flutter_application_1` — проверка доступа к ruz.fa.ru, запуск прокси при необходимости
2. `statefull/` — основы Flutter
3. `flutter_calendar_view/` — изучение виджета календаря
4. `provider/` — передача состояния между экранами
5. `news_list/` — работа с HTTP API
6. `netbloc/netbloc/` — интеграция с ruz.fa.ru через BLoC
7. `time_scheduler_table/` — кастомный виджет расписания
8. `flbloc/flbloc/` — рефакторинг под BLoC
9. `seacher/` — поиск преподавателя/группы
10. `go_router_example/` — навигация между экранами
11. `furshed/` — итоговый релиз
