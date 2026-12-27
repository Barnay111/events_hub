# Tolqyn — мобильное приложение

Афиша мероприятий Кызылорды и Казахстана: лента, календарь, избранное (хранится на устройстве), профили организаторов.
Входа в приложении нет — события публикуют организаторы через веб-кабинет.

| Часть | Где |
|---|---|
| Мобильное приложение (Flutter) | этот репозиторий, папка [`mobile/`](mobile) |
| API (Go) и деплой сервера | [tolqyn-backend](https://github.com/Barnay111/tolqyn-backend) |
| Сайт и веб-кабинет организатора (React) | [tolqyn-web](https://github.com/Barnay111/tolqyn-web) — https://tolqynapp.kz |

## Запуск

```bash
cd mobile
flutter pub get
flutter run --dart-define=SERVER_URL=http://localhost:8080   # бэкенд локально: docker compose up в tolqyn-backend
```

## Релиз

```bash
cd mobile
flutter build ipa       --release   # сервер по умолчанию — https://api.tolqynapp.kz
flutter build appbundle --release   # сервер по умолчанию — https://api.tolqynapp.kz
```

- Подпись Android: [docs/release-signing.md](docs/release-signing.md)
- Публикация в App Store и Google Play: [docs/store-publishing.md](docs/store-publishing.md)
