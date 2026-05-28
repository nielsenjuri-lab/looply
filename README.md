# Looply

P2P маркетплейс аренды вещей между людьми. Пилот — Санкт-Петербург.

## Структура репозитория

```
looply/
  app/          Flutter-приложение (iOS + Android)
  docs/         Документация, переписка, план продукта, UX-макеты
```

## Стек

- **Frontend:** Flutter (Dart) — iOS + Android
- **State:** Riverpod
- **Navigation:** GoRouter
- **Backend (план):** Supabase (PostgreSQL + Auth + Storage + Realtime)
- **Платежи:** ЮKassa

## Запуск

```bash
cd app
flutter pub get
flutter run
```

## Документация

- [`docs/контекст.md`](docs/контекст.md) — решения и параметры проекта
- [`docs/план-продукта.md`](docs/план-продукта.md) — план, сценарии, архитектура
- [`docs/переписка.md`](docs/переписка.md) — история диалогов с агентом
- [`docs/ux-design/`](docs/ux-design/) — UX-макеты приложения
