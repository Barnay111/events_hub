# Публикация Tolqyn в App Store и Google Play

## 1. Заполнить плейсхолдеры в документах

Владелец и оператор данных — физлицо **Нурмухаммед Бостан** (уже вписан). Аккаунты Apple Developer и Google Play регистрируйте как *Individual / Personal* на это же имя: Google требует, чтобы политика называла того же разработчика, что указан в карточке приложения.

Файлы: `static/legal/*.html` в репозитории [tolqyn-backend](https://github.com/Barnay111/tolqyn-backend). Найти оставшиеся `[...]`:

```bash
grep -n "\[[^]]*\]" static/legal/*.html
```

| Плейсхолдер | Что подставить |
|---|---|
| `[privacy@домен]`, `[support@домен]` | рабочие ящики, которые реально читают (жалобы — в течение 24 ч) |
| `[наименование провайдера]` | хостинг. **Серверы с БД должны быть в Казахстане** (ст. 12 Закона № 94-V) |
| `[90]`, `[30]` | реальные сроки хранения логов и бэкапов — проверьте, что инфраструктура их соблюдает |

## 2. Ссылки для консолей магазинов

API и правовые страницы — на `tolqyn.lunarteam.kz` (Caddy + Cloudflare). Сайт — на Vercel, он проксирует `/api` и `/legal` на тот же сервер:

| Поле | URL |
|---|---|
| Privacy Policy URL (Apple и Google) | `https://tolqyn.lunarteam.kz/legal/privacy.html` |
| Terms of Use / EULA (Apple, поле «License Agreement» или описание) | `https://tolqyn.lunarteam.kz/legal/terms.html` |
| Support URL (Apple, обязательно) | `https://tolqyn-nine.vercel.app/support` |
| Marketing URL (Apple) / сайт (Google) | `https://tolqyn-nine.vercel.app` |

Боевой адрес зашит по умолчанию (`https://tolqyn.lunarteam.kz`), `--dart-define=SERVER_URL=...` нужен только для локального сервера:

```bash
flutter build appbundle --release
flutter build ipa       --release
```

### Контакты поддержки (везде одинаковые)

| Канал | Значение |
|---|---|
| Email | `tolqynsupport@gmail.com` |
| Телефон и WhatsApp | `+7 708 397 44 56` |

Указаны: сайт (подвал, `/support`), политика, соглашение, страница удаления аккаунта, приложение (Настройки → «Связаться с нами», жалобы). В App Store Connect — App Review Information → Contact; в Play Console — Store settings → Contact details.

## 3. Apple — App Privacy (App Store Connect → App Privacy)

В мобильном приложении нет регистрации и входа: город, язык и избранное хранятся только на устройстве и на сервер не уходят. Аккаунты есть только у организаторов в веб-кабинете — это отдельный продукт, к анкете приложения он не относится.

- **Do you collect data?** **No** → «Data Not Collected».
- **Tracking:** No (нет рекламы, нет IDFA).

Город выбирается вручную — это **не** Location. Если подключите аналитику/крэш-репорты (Firebase, Sentry) — анкету и политику придётся обновить.

**Export Compliance:** в `Info.plist` добавлен `ITSAppUsesNonExemptEncryption = false` (используется только стандартный HTTPS).

**Age Rating:** все пункты «None»; «User-Generated Content» — Yes (ивенты публикуют организаторы, с премодерацией). Ожидаемый итог — 13+.

**Sign in / удаление аккаунта (5.1.1(v)):** не требуется — создать аккаунт в приложении нельзя.

## 4. Google Play — Data safety

- Does your app collect or share user data? **No**.
- Данные шифруются при передаче: **Yes** (HTTPS).
- Delete account URL: не нужен — в приложении нельзя создать аккаунт.

Также в Play Console: Content rating (анкета IARC), Target audience (13+, не «для детей»), Ads — No, App access — **«All functionality is available without special access»** (тестовый логин не нужен).

## 5. Что уже сделано

- Приложение без входа: лента и календарь по городу, избранное локально (`shared_preferences`). «Настройки»: язык, город, тема, «Связаться с нами» (WhatsApp, звонок, почта), политика и соглашение на языке интерфейса (RU/KK/EN).
- Жалобы (Guideline 1.2): кнопка «Пожаловаться» на карточке события — письмо модератору, без почтового приложения — WhatsApp. Разбирать в течение 24 ч.
- Шрифты Inter и Outfit вшиты в `assets/fonts` (OFL, лицензии в экране лицензий), из сети ничего не грузится.
- Адрес сервера по умолчанию — `https://tolqyn.lunarteam.kz`.
- Подпись Android: ключ загрузки `~/keys/tolqyn-upload.jks`, `android/key.properties` (не в git). Пароль — в `~/keys/tolqyn-upload-ПАРОЛЬ.txt`: перенесите его в менеджер паролей, а `.jks` — в облако.
- Правовые страницы в tolqyn-backend: политика и соглашение на RU/KK/EN, удаление аккаунта организатора, единый стиль и контакты.
- Сайт (tolqyn-web): главная, `/support`, кабинет на `/cabinet`.
- Тексты карточек и заметка для ревьюера — [store-listing.md](store-listing.md).

## 6. Что ещё блокирует публикацию

1. **Сервер и деплой.** Купить сервер (2 vCPU / 2–4 ГБ / 40+ ГБ, РК), направить домен, развернуть бэкенд, базу и сайт. До этого новые политика, сайт и контакты есть только локально. После переезда обновить ссылки здесь и в `store-listing.md`.
2. **Контент.** Опубликованных событий **ноль** — с пустой лентой ревью не пройти. Опубликовать 10–20 реальных мероприятий через кабинет, затем снять скриншоты.
3. **Аккаунты разработчика** (Apple $99/год, Google $25) на имя Нурмухаммеда Бостана. Google, личный аккаунт: закрытый тест — 12 тестировщиков 14 дней, начинать как можно раньше.
4. **Скриншоты** iPhone 6.9" и Android, баннер Play 1024×500 — после появления событий.
5. **Android-инструменты:** установить cmdline-tools в Android Studio и принять лицензии (`flutter doctor --android-licenses`) — иначе в AAB остаются отладочные символы (сборка рабочая, но ~53 МБ).
6. **Если в приложении появится регистрация:** вернуть анкеты разделов 3–4 к «собираем email/имя», галочку согласия и кнопку «Удалить аккаунт» прямо в приложении.
