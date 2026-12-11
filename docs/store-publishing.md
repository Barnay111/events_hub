# Публикация Tolqyn в App Store и Google Play

## 1. Заполнить плейсхолдеры в документах

Владелец и оператор данных — физлицо **Нурмухаммед Бостан** (уже вписан). Аккаунты Apple Developer и Google Play регистрируйте как *Individual / Personal* на это же имя: Google требует, чтобы политика называла того же разработчика, что указан в карточке приложения.

Файлы: `backend/src/main/resources/static/legal/*.html`. Найти оставшиеся `[...]`:

```bash
grep -n "\[[^]]*\]" backend/src/main/resources/static/legal/*.html
```

| Плейсхолдер | Что подставить |
|---|---|
| `[privacy@домен]`, `[support@домен]` | рабочие ящики, которые реально читают (жалобы — в течение 24 ч) |
| `[наименование провайдера]` | хостинг. **Серверы с БД должны быть в Казахстане** (ст. 12 Закона № 94-V) |
| `[90]`, `[30]` | реальные сроки хранения логов и бэкапов — проверьте, что инфраструктура их соблюдает |

## 2. Ссылки для консолей магазинов

После деплоя бэкенда на HTTPS-домен:

| Поле | URL |
|---|---|
| Privacy Policy URL (Apple и Google) | `https://<домен>/legal/privacy.html` |
| Terms of Use / EULA (Apple, поле «License Agreement» или описание) | `https://<домен>/legal/terms.html` |
| Delete account URL (Google Play → Data safety) | `https://<домен>/legal/delete-account.html` |
| Support URL (Apple, обязательно) | страница с контактами или `mailto:` на сайте |

Сборка с боевым адресом:

```bash
flutter build appbundle --dart-define=SERVER_URL=https://<домен>
flutter build ipa       --dart-define=SERVER_URL=https://<домен>
```

## 3. Apple — App Privacy (App Store Connect → App Privacy)

- **Do you collect data?** Yes.
- **Tracking:** No (нет рекламы, нет IDFA, нет передачи данных брокерам).

| Тип данных | Linked to user | Tracking | Цель |
|---|---|---|---|
| Contact Info → Email Address | Yes | No | App Functionality |
| Contact Info → Name | Yes | No | App Functionality |
| User Content → Other User Content (мероприятия, данные организации) | Yes | No | App Functionality |
| Identifiers → User ID | Yes | No | App Functionality |
| Usage Data → Product Interaction (избранное) | Yes | No | App Functionality |

Город выбирается вручную — это **не** Location. Если подключите аналитику/крэш-репорты (Firebase, Sentry) — добавить Diagnostics и обновить политику.

**Export Compliance:** в `Info.plist` добавлен `ITSAppUsesNonExemptEncryption = false` (используется только стандартный HTTPS).

**Age Rating:** все пункты «None»; «User-Generated Content» — Yes (контент организаторов, с премодерацией). Ожидаемый итог — 13+ (по новой шкале Apple).

## 4. Google Play — Data safety

- Данные шифруются при передаче: **Yes**.
- Пользователь может запросить удаление: **Yes** → URL из раздела 2.
- Data shared with third parties: **No** (хостинг и Google Fonts — сервис-провайдеры, это не «sharing» по правилам Google).

| Категория | Collected | Optional | Цель |
|---|---|---|---|
| Personal info → Name | Yes | No (при регистрации) | Account management, App functionality |
| Personal info → Email address | Yes | No | Account management |
| Personal info → User IDs | Yes | No | Account management |
| App activity → Other user-generated content | Yes | Yes | App functionality |
| App activity → App interactions (избранное) | Yes | Yes | App functionality |

Также в Play Console: Content rating (анкета IARC), Target audience (13+, не «для детей»), Ads — No, App access — **дать ревьюерам тестовый логин организатора**.

## 5. Что уже сделано в коде

- `DELETE /api/v1/users/me` — удаление аккаунта (обезличивание + удаление сессий, избранного, членства). Статус `DELETED`.
- Публичные страницы `/legal/privacy.html`, `terms.html`, `delete-account.html` (+ EN-версии); страница удаления работает сама — логин и подтверждение.
- Мобильное приложение: в Профиле — «Политика конфиденциальности», «Пользовательское соглашение», «Удалить аккаунт».
- Android: разрешение `INTERNET` в основном манифесте (раньше было только в debug — релиз не ходил бы в сеть).
- Адрес сервера задаётся через `--dart-define=SERVER_URL`.
- Веб-кабинет: обязательная галочка согласия при регистрации.

## 6. Что ещё блокирует публикацию

1. **Профиль в мобильном приложении — заглушка** (`alua.tech@eventhub.kz`, фиктивная статистика, переключатель «Организатор»). Apple отклоняет приложения с демо-данными (Guideline 2.1). Нужно: реальный вход/регистрация или убрать вкладку профиля для гостей.
2. **Если в мобильном появится регистрация:** галочка согласия с документами на экране регистрации и кнопка «Удалить аккаунт», вызывающая `DELETE /users/me` напрямую в приложении (сейчас она открывает веб-страницу — допустимо, но прямой вызов надёжнее для ревью).
3. **Жалобы на контент (Guideline 1.2):** для UGC Apple ожидает кнопку «Пожаловаться» на карточке мероприятия. Сейчас есть только email в соглашении — добавьте кнопку (хотя бы `mailto:`).
4. **Подпись Android-релиза:** `android/app/build.gradle.kts` подписывает release debug-ключом — Play его не примет. Создать upload keystore и `key.properties` (не коммитить).
5. **HTTPS на бэкенде.** iOS (ATS) блокирует `http://`.
6. **Push-переключатель в Профиле** ничего не делает. Либо реализовать (тогда дописать в политику токены устройств), либо убрать.
7. **Google Fonts** грузится из сети. Лучше вшить шрифты в `assets` и выставить `GoogleFonts.config.allowRuntimeFetching = false` — тогда пункт о Google можно убрать из политики.
8. **Иконки и сплэш** — проверить, что стоят свои, а не дефолтные Flutter; скриншоты для 6.7"/6.5" iPhone и телефона Android; описание на ru/kk/en.
9. **Google Play, личный аккаунт разработчика:** перед продакшеном обязателен закрытый тест — 12 тестировщиков в течение 14 дней.
10. **Казахская версия документов.** Сейчас RU (основная) и EN. Для аудитории РК желательно добавить KK.
