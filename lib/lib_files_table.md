# Перечень файлов в `lib` (Flutter-клиент)

Колонка **Папка** — путь относительно каталога `lib`.

| № | Файл | Папка | Описание | Размер | Строки |
|---|------|-------|----------|--------|--------|
| 1 | main.dart | *(корень lib)* | Точка входа: `MaterialApp`, маршруты, тема | 2 КБ | 39 |
| 2 | app_config.dart | core/config | Базовый URL API и параметры окружения | 375 Б | 10 |
| 3 | input_limits.dart | core/config | Ограничения длины полей форм | 934 Б | 20 |
| 4 | stock_constants.dart | core/constants | Константа «неизвестный остаток» для лимита склада | 189 Б | 2 |
| 5 | dio_client.dart | core/network | Настройка Dio: baseUrl, interceptors, JWT | 1 КБ | 46 |
| 6 | dio_error_message.dart | core/network | Разбор текста ошибки из ответа/исключения Dio | 390 Б | 12 |
| 7 | review_purchase_storage.dart | core/storage | Локально: id товаров из заказов (доступ к отзывам) | 1 КБ | 28 |
| 8 | session_storage.dart | core/storage | Сохранение сессии и токена | 574 Б | 16 |
| 9 | card_validators.dart | core/utils | Проверка номера карты (Luhn и формат) | 1 КБ | 38 |
| 10 | product_image_url.dart | core/utils | Нормализация URL картинок товаров | 793 Б | 22 |
| 11 | validators.dart | core/utils | Общие валидаторы (email, пароль и т.д.) | 3 КБ | 62 |
| 12 | app_drawer.dart | core/widgets | Боковое меню (навигация) | 2 КБ | 59 |
| 13 | pizzeria_logo.dart | core/widgets | Виджет логотипа | 1008 Б | 34 |
| 14 | authService.dart | feature/auth/api | API: регистрация, вход, сброс пароля | 3 КБ | 82 |
| 15 | authResponse.dart | feature/auth/data/models | Модель ответа авторизации | 455 Б | 15 |
| 16 | userModel.dart | feature/auth/data/models | Модель пользователя | 409 Б | 17 |
| 17 | forgot_password_screen.dart | feature/auth/presentation | Экран «Забыли пароль» | 13 КБ | 307 |
| 18 | loginScreen.dart | feature/auth/presentation | Экран входа | 9 КБ | 219 |
| 19 | registerScreen.dart | feature/auth/presentation | Экран регистрации | 11 КБ | 249 |
| 20 | cart_service.dart | feature/cart/api | API корзины (GET/POST/PATCH/DELETE) | 2 КБ | 69 |
| 21 | cart_store.dart | feature/cart | Состояние корзины (`ChangeNotifier`) | 3 КБ | 82 |
| 22 | cart_item.dart | feature/cart/data | Модель строки корзины для UI | 1 КБ | 36 |
| 23 | cart_line_response.dart | feature/cart/data | Парсинг строки корзины с бэкенда | 3 КБ | 86 |
| 24 | cart_screen.dart | feature/cart/presentation | Экран корзины | 14 КБ | 377 |
| 25 | add_card_screen.dart | feature/checkout/presentation | Экран привязки карты | 6 КБ | 156 |
| 26 | checkout_screen.dart | feature/checkout/presentation | Оформление заказа (адрес, дата, оплата) | 12 КБ | 297 |
| 27 | delivery_addresses_service.dart | feature/delivery/api | API адресов доставки | 2 КБ | 78 |
| 28 | delivery_address_response.dart | feature/delivery/data/models | Модель адреса доставки | 1 КБ | 35 |
| 29 | delivery_addresses_screen.dart | feature/delivery/presentation | Список адресов | 9 КБ | 203 |
| 30 | edit_delivery_address_screen.dart | feature/delivery/presentation | Создание/редактирование адреса | 6 КБ | 157 |
| 31 | favorites_service.dart | feature/favorites/api | API избранного | 2 КБ | 47 |
| 32 | favorite_response.dart | feature/favorites/data/models | Модель записи избранного | 689 Б | 23 |
| 33 | favorites_screen.dart | feature/favorites/presentation | Экран избранного | 8 КБ | 198 |
| 34 | homeScreen.dart | feature/home/presentation | Главный экран после входа | 5 КБ | 130 |
| 35 | orders_service.dart | feature/orders/api | API создания и списка заказов | 2 КБ | 74 |
| 36 | order_response.dart | feature/orders/data/models | Модели заказа и позиций | 2 КБ | 72 |
| 37 | order_detail_screen.dart | feature/orders/presentation | Детали заказа | 4 КБ | 108 |
| 38 | orders_list_screen.dart | feature/orders/presentation | История заказов | 7 КБ | 167 |
| 39 | productsService.dart | feature/products/api | API каталога товаров | 2 КБ | 47 |
| 40 | reviewsService.dart | feature/products/api | API отзывов к товарам | 3 КБ | 79 |
| 41 | productResponse.dart | feature/products/data/models | Модель товара из API | 2 КБ | 49 |
| 42 | reviewResponse.dart | feature/products/data/models | Модель отзыва | 841 Б | 27 |
| 43 | menu_grouping.dart | feature/products/logic | Группировка вариантов пиццы для меню | 3 КБ | 88 |
| 44 | review_eligibility.dart | feature/products/logic | Проверка: можно ли оставить отзыв | 3 КБ | 86 |
| 45 | menuScreen.dart | feature/products/presentation | Меню / каталог | 14 КБ | 354 |
| 46 | productDetailsScreen.dart | feature/products/presentation | Карточка товара, добавление в корзину | 16 КБ | 407 |
| 47 | reviewsScreen.dart | feature/products/presentation | Список отзывов и форма отзыва | 9 КБ | 216 |
| 48 | profile_service.dart | feature/profile/api | API профиля | 2 КБ | 51 |
| 49 | profile_response.dart | feature/profile/data/models | Модель профиля | 643 Б | 23 |
| 50 | change_password_screen.dart | feature/profile/presentation | Смена пароля | 6 КБ | 156 |
| 51 | edit_profile_screen.dart | feature/profile/presentation | Редактирование профиля | 5 КБ | 136 |
| 52 | profile_screen.dart | feature/profile/presentation | Экран профиля | 14 КБ | 385 |

*Размер — фактический размер файла; строки — подсчёт в PowerShell (`Measure-Object -Line`), в редакторе число может отличаться на 1–2 строки.*
