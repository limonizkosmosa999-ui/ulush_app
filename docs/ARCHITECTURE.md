# Архитектура проекта Ulush и State Management

Проект спроектирован по модульному принципу, с четким разделением ответственности (Separation of Concerns).

Бизнес-состояние уведомлений, ленты и личного вклада управляется через **Cubit (BLoC)**.

---

## 1. Дерево слоев и папок

```text
lib/
├── core/                  # Дизайн-токены и тема (AppColors, AppSizes, AppTextStyles, AppImages)
├── models/                # Чистые сущности данных (DTO / Value Objects)
├── data/                  # Источники данных (mock_data.dart)
├── logic/                 # Управление состоянием (State Management)
│   ├── feed/              # Cubit для ленты и видеоотчётов
│   ├── impact/            # Cubit истории личного вклада
│   └── notifications/     # Cubit уведомлений
├── shared/widgets/        # Универсальные UI-компоненты (AppNetworkOrAssetImage, PillChip, PrimaryButton)
├── layout/                # Корневой экран приложения
├── screens/               # Экраны и их локальные виджеты
│   ├── home/              # Главный экран
│   ├── notifications/     # Экран уведомлений
│   └── placeholder/       # Заглушки для вкладок
└── main.dart              # Регистрация MultiBlocProvider и запуск
```

---

## 2. Распределение State Management

| Сфера ответственности | Менеджер состояния | Тип | Почему выбран именно он |
|---|---|---|---|
| **Состояние каталога сборов** | `HomeScreen` | **StatefulWidget** | Локально хранит выбранную категорию и отображает отфильтрованные кампании фондов. |
| **Выбор пожертвования** | `FundraiserDetailScreen` | **StatefulWidget** | Хранит выбранную разовую сумму и передаёт её экрану оформления пожертвования. |
| **Уведомления (Notifications)** | `NotificationsCubit` | **Cubit** (`flutter_bloc`) | Отлично подходит для функциональной бизнес-логики экранов: работает с неизменяемым состоянием (`NotificationsState`), вычисляет `hasUnread`, фильтрует секции `newItems` / `earlierItems` и по событию `markAllAsRead()` эмитит новое состояние через `emit()`. |

---

## 3. Как связаны части системы

1. **Регистрация в корне (`lib/main.dart`):**
   - `MultiBlocProvider` регистрирует `NotificationsCubit`, `GlobalFeedCubit` и `ImpactCubit`.

2. **Взаимодействие со сборами:**
   - `HomeScreen` фильтрует кампании по категориям из `MockData`.
   - `FundraiserCard` открывает `FundraiserDetailScreen` с данными фонда, сметой и дальнейшими шагами.
   - Экран сбора позволяет выбрать разовую сумму; обработчик оплаты пока остаётся демонстрационным.

3. **Взаимодействие с уведомлениями (Cubit):**
   - `HomeHeader`: через `BlocBuilder<NotificationsCubit, NotificationsState>` скрывает синюю точку на колокольчике, если `state.hasUnread == false`.
   - `NotificationsScreen`: отображает списки секций через `BlocBuilder` и по клику на «Mark all read» вызывает `context.read<NotificationsCubit>().markAllAsRead()`.
