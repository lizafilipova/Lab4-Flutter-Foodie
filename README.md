# Foodie — лабораторна 4
Flutter / Dart. Готовий вихідний код з підтримкою Chrome. Дані 8 рецептів у локальному JSON, без сторонніх пакетів. Обране та приготовлені страви зберігаються в пам'яті до закриття застосунку.

## Запуск
1. Встановити Flutter SDK та розширення Flutter у VS Code: https://docs.flutter.dev/install/with-vs-code
2. Відкрити папку lab4_foodie (з pubspec.yaml).
3. У терміналі: `flutter doctor`, `flutter pub get`, `flutter run -d chrome`.
4. Для Android за наявності Android SDK: `flutter create --platforms=android .`, `flutter devices`, `flutter run -d ID` (підставити ID Android-пристрою).

## Перевірка
Home: пошук Tomato, фільтри. Натиснути Details, позначити інгредієнт і Mark as cooked. Натиснути серце, перейти назад і в Saved. Profile показує лічильники. Повторне натискання серця видаляє рецепт. Для перевірки коду: `flutter analyze`; `flutter test`.

Код не запускався в середовищі створення архіву, оскільки Flutter SDK там відсутній.
