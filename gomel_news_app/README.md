# Сильные Новости - Мобильное приложение для gomel.media

## Описание
Мобильное приложение для чтения новостей с сайта https://gomel.media с поддержкой поиска, фильтрации, тёмной темы, уведомлений и оффлайн-режима.

## Требования к окружению
- Flutter SDK: >=3.0.0 <4.0.0
- Android: API 23+ (Android 6.0+)
- iOS: 13.0+

## Установка и запуск

### 1. Клонирование проекта
```bash
cd /workspace/gomel_news_app
```

### 2. Установка зависимостей
```bash
flutter pub get
```

### 3. Запуск приложения
```bash
# Для Android
flutter run

# Для iOS
flutter run -d ios

# Для конкретного устройства
flutter devices
flutter run -d <device_id>
```

## Архитектура приложения

Приложение построено по принципам **Clean Architecture** с разделением на три слоя:

### Data Layer (Слой данных)
- `NewsRemoteDataSource` - парсинг HTML с gomel.media
- `NewsLocalDataSource` - локальное кэширование в SharedPreferences
- `NewsRepositoryImpl` - реализация репозитория

### Domain Layer (Бизнес-логика)
- `Article` - доменная сущность новости
- `NewsRepository` - интерфейс репозитория
- Use Cases (в разработке)

### Presentation Layer (UI)
- `NewsFeedBloc` - управление состоянием ленты новостей
- Экраны: NewsFeed, Search, Favorites, Settings, ArticleDetail
- Виджеты: NewsCard, AppRouter
- Темы: светлая и тёмная

## Функциональность

### ✅ Реализовано
1. **Лента новостей** - отображение новостей с gomel.media
2. **Поиск** - полнотекстовый поиск по заголовкам и содержанию
3. **Избранное** - сохранение новостей в закладки
4. **Тёмная тема** - переключение между светлой и тёмной темой
5. **Оффлайн-режим** - кэширование новостей для чтения без интернета
6. **Настройки** - настройка размера шрифта, интервала обновления, уведомлений

### 🔄 В разработке
1. **Push-уведомления** - требуется настройка Firebase
2. **Фоновые задачи** - периодическая проверка новых новостей
3. **Детальный просмотр статьи** - экран с полным содержимым
4. **Маршрутизация** - полная настройка go_router

## Структура проекта

```
lib/
├── data/
│   ├── datasources/
│   │   ├── news_remote_data_source.dart
│   │   └── news_local_data_source.dart
│   ├── models/
│   │   └── article_dto.dart
│   └── repositories/
│       └── news_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── article.dart
│   └── repositories/
│       └── news_repository.dart
├── presentation/
│   ├── bloc/
│   │   ├── news_feed_bloc.dart
│   │   ├── news_feed_state.dart
│   │   └── news_feed_event.dart
│   ├── screens/
│   │   ├── news_feed_screen.dart
│   │   ├── search_screen.dart
│   │   ├── favorites_screen.dart
│   │   ├── settings_screen.dart
│   │   └── article_detail_screen.dart
│   ├── widgets/
│   │   ├── news_card.dart
│   │   └── app_router.dart
│   └── theme/
│       └── app_theme.dart
└── main.dart
```

## Зависимости

### Основные
- `flutter_bloc` - управление состоянием
- `get_it` - dependency injection
- `dio` - HTTP клиент
- `html` - парсинг HTML
- `shared_preferences` - локальное хранилище
- `go_router` - маршрутизация
- `cached_network_image` - кэширование изображений
- `pull_to_refresh` - обновление по свайпу

### Для уведомлений (требует настройки)
- `flutter_local_notifications` - локальные уведомления
- `firebase_messaging` - push-уведомления
- `workmanager` - фоновые задачи

## Настройка уведомлений

### Firebase (для push-уведомлений)

1. Создайте проект в [Firebase Console](https://console.firebase.google.com)
2. Добавьте Android и iOS приложения
3. Скачайте конфигурационные файлы:
   - `google-services.json` для Android (поместить в `android/app/`)
   - `GoogleService-Info.plist` для iOS (поместить в `ios/Runner/`)

4. Обновите файлы конфигурации:

**android/app/build.gradle**:
```gradle
apply plugin: 'com.google.gms.google-services'
```

**ios/Runner/Info.plist**:
```xml
<key>FirebaseAppDelegateProxyEnabled</key>
<false/>
```

## Парсинг новостей

Приложение использует парсинг HTML сайта gomel.media. Селекторы могут потребовать корректировки при изменении структуры сайта.

Основные селекторы (настраиваются в `news_remote_data_source.dart`):
- Статьи: `article, .news-item, .post`
- Заголовки: `h1, h2, h3, [class*="title"]`
- Изображения: `img`
- Даты: `time, [class*="date"]`

## Тестирование

```bash
# Запуск тестов
flutter test

# Запуск с покрытием
flutter test --coverage

# Интеграционные тесты
flutter test integration_test/
```

## Сборка релиза

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## План дальнейшей разработки

1. ✅ Базовая архитектура и структура проекта
2. ✅ Парсинг новостей с gomel.media
3. ✅ Локальное кэширование
4. ✅ Поиск и фильтрация
5. ✅ Тёмная тема
6. 🔄 Push-уведомления (требует Firebase)
7. 🔄 Фоновые задачи для автообновления
8. 🔄 Детальная настройка парсера под структуру gomel.media
9. 🔄 UI/UX улучшения
10. 🔄 Публикация в магазины приложений

## Лицензия

Проект создан для образовательных целей.

## Контакты

Источник новостей: https://gomel.media
