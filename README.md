# Ulush — Мобильное приложение благотворительной платформы

## Обзор проекта

Ulush — это мобильное приложение для поддержки благотворительных сборов фондов в Бишкеке. Пользователи могут находить кампании по категориям, видеть смету расходов и видеоотчёты, а также выбирать сумму разового пожертвования. Интерфейс использует теплые пастельные тона, мягкие скругления и ясную иерархию информации.

Приложение разработано на **Flutter** (Dart 3, null safety) и использует **Cubit** для управления уведомлениями, лентой и историей личного вклада.

## Технологии

- Flutter
- Dart
- flutter_bloc
- Material 3 + кастомная тема
- Supabase Auth и база данных; часть экранов пока использует демо-данные

## Требования

- Flutter SDK 3.22+
- Dart SDK compatible with the project
- Android Studio / VS Code with Flutter extension
- iOS Simulator or Android emulator

## Установка и запуск

```bash
cd /path/to/Ulush
flutter pub get
flutter run
```

При первом запуске показываются три приветственных экрана; кнопки «Далее»,
«Пропустить» и «Начать» ведут к приложению. После завершения знакомство не
показывается повторно на том же устройстве.

Чтобы пересоздать иконки и нативную заставку после изменения логотипа:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Сценарии навигации

- Главная страница с кампаниями фондов, фильтрами категорий, срочным сбором и видеоотчётами.
- Экран сбора с информацией о фонде, сметой и выбором суммы пожертвования.
- Раздел «Сборы» и страницы профиля доступны из меню профиля.
- Экран уведомлений открывается из шапки главной страницы и поддерживает пометку “Mark all read”.

## Дополнительная документация

- [Настройка Supabase и проверка перед запуском](docs/SUPABASE_SETUP.md)
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- [docs/SCREENS.md](docs/SCREENS.md)
- [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md)

---

---

## Структура проекта

```text
ulush/
├── README.md                  — документация по запуску и структуре
├── pubspec.yaml               — зависимости и регистрация assets/fonts
├── docs/
│   ├── ARCHITECTURE.md        — архитектурные слои и связь компонентов
│   ├── DESIGN_SYSTEM.md       — цвета, шрифты, отступы, радиусы
│   ├── SCREENS.md             — детальное описание экранов и виджетов
│   └── ASSETS.md              — таблица всех графических ресурсов
├── assets/
│   └── images/                — папка для изображений
│       └── README.md          — требования к файлам изображений
└── lib/
    ├── main.dart              — точка входа, инициализация темы
    ├── core/
    │   ├── constants/
    │   │   ├── app_colors.dart        — цветовая палитра
    │   │   ├── app_sizes.dart         — сетка отступов и радиусы
    │   │   ├── app_text_styles.dart   — стили шрифта Plus Jakarta Sans
    │   │   └── app_images.dart        — константы путей к ассетам
    │   └── theme/
    │       └── app_theme.dart         — глобальная ThemeData
    ├── layout/
    │   └── main_layout.dart           — основной экран приложения
    ├── models/                        — модели данных (Fundraiser, CategoryItem, NotificationItem)
    ├── data/
    │   └── mock_data.dart             — тестовые данные без бэкенда
    ├── screens/
    │   ├── home/
    │   │   ├── home_screen.dart       — главный экран
    │   │   └── widgets/               — header, fundraiser_card, category_filter
    │   ├── fundraisers/               — каталог сборов и детали кампании
    │   ├── notifications/
    │   │   ├── notifications_screen.dart  — экран уведомлений (открывается снизу вверх)
    │   │   └── widgets/               — notification_card, section_title
    │   └── placeholder/
    │       └── placeholder_screen.dart    — экраны-заглушки для вкладок
    └── shared/
        └── widgets/                   — app_network_or_asset_image, pill_chip, primary_button
```

---

## Быстрый старт

### 1. Установка зависимостей
Выполните в терминале в корне проекта:
```bash
flutter pub get
```

### 2. Запуск приложения
```bash
flutter run
```

### 3. Добавление картинок
Все картинки должны быть помещены в папку `assets/images/`.
Список файлов и рекомендуемые разрешения приведены в [docs/ASSETS.md](docs/ASSETS.md).
Если файлов картинок пока нет, приложение безопасно отображает фирменную подложку с иконкой.
