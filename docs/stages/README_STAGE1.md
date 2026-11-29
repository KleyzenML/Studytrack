# StudyTrack — Этап 1: фундамент

Что внутри: структура папок по архитектуре, схема базы данных (15 таблиц),
миграции-каркас, начальные трекеры, RU/EN локализация, линтер, тест базы.

## Установка (из папки C:\bat2\StudyTrack, в PowerShell)

1. Распаковать архив в C:\bat2\StudyTrack с заменой файлов.
2. Удалить файл test\widget_test.dart (демо-тест от шаблона Flutter).
3. Пакеты:
   flutter pub add flutter_riverpod drift drift_flutter uuid intl:any
   flutter pub add flutter_localizations --sdk=flutter
   flutter pub add dev:drift_dev dev:build_runner
4. В pubspec.yaml в блок `flutter:` добавить строку `generate: true`.
5. Android: minSdk = 24, allowBackup="false" (см. сообщение в чате).
6. flutter pub get
7. flutter gen-l10n
8. dart run build_runner build --delete-conflicting-outputs
9. flutter analyze
10. flutter test
11. flutter run -d R5CY24CT22X
