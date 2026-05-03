# Pizza Delivery — клиент (Flutter)

Мобильное приложение для сервиса доставки пиццы: каталог, корзина, оформление заказа, профиль, адреса доставки, избранное, отзывы. Работает поверх REST API с JWT-аутентификацией.

**Стек:** Flutter, Dio, SharedPreferences.

**Бэкенд (отдельный репозиторий):** [api-pizza-delivery](https://github.com/wwordyy/api-pizza-delivery) (Go, GORM, PostgreSQL).

---

## Требования

- [Flutter](https://docs.flutter.dev/get-started/install) (SDK **^3.6.0**, см. `pubspec.yaml`)
- Запущенный API — см. репозиторий бэкенда

---

## Запуск бэкенда

1. Клонируйте и настройте API по [README бэкенда](https://github.com/wwordyy/api-pizza-delivery/blob/master/README.md): PostgreSQL, переменные окружения (`.env`), по умолчанию порт **8085**.
2. Убедитесь, что после `go run ./cmd/api` сервер доступен (например, `http://localhost:8085`).

---

## Запуск клиента

Из этой папки (`flutter_application_1`):

```bash
flutter pub get
flutter run
```


## Сборка

```bash
flutter build apk    # Android
```

---

## Структура проекта

- `lib/core` — сеть (Dio), конфигурация
- `lib/feature/*` — фичи: auth, products, cart, checkout, orders, profile, delivery, favorites и др.
