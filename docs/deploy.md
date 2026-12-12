# Деплой на VPS (PS Cloud, Ubuntu 22.04)

Схема: один домен, HTTPS через Caddy (сертификат Let's Encrypt получается сам).

```
интернет ──443──▶ caddy ──▶ web (nginx: сайт-кабинет)
                               ├─ /api/*   ──▶ backend (Go) ──▶ postgres, redis
                               └─ /legal/* ──▶ backend
```

Наружу открыты только порты 80 и 443. Postgres, Redis и backend доступны только внутри docker-сети.
Файлы: `docker-compose.prod.yml`, `deploy/Caddyfile`, `deploy/gen-secrets.sh`, `.env.prod.example`.

Ниже `tolqyn.kz` и `203.0.113.10` — примеры; подставьте свой домен и IP сервера.

## 0. Домен

1. Купите домен (для `.kz` — у любого регистратора, например PS.kz).
2. В DNS создайте **A-запись** `@` → IP сервера. Если нужен `www`, добавьте ещё одну A-запись `www` и блок в `deploy/Caddyfile`.
3. Проверьте с Mac (может занять от минут до пары часов):
   ```bash
   dig +short tolqyn.kz        # должен вернуть IP сервера
   ```
   Пока домен не указывает на сервер, Caddy не сможет получить сертификат.

## 1. Подготовка сервера

```bash
ssh root@203.0.113.10

apt update && apt upgrade -y

# swap 2 ГБ: сборка фронта (npm) и Go на маленьком тарифе иначе может упасть по памяти
fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab

# файрвол: SSH, HTTP, HTTPS (443/udp — HTTP/3)
ufw allow OpenSSH && ufw allow 80/tcp && ufw allow 443/tcp && ufw allow 443/udp
ufw --force enable

# Docker + compose plugin
curl -fsSL https://get.docker.com | sh
docker compose version
```

Рекомендуется: вход по SSH-ключу вместо пароля (`ssh-copy-id root@203.0.113.10` с Mac, затем в `/etc/ssh/sshd_config` — `PasswordAuthentication no` и `systemctl restart ssh`). Сначала убедитесь, что вход по ключу работает.

## 2. Код на сервер

С Mac, из корня проекта:

```bash
rsync -az --delete \
  --exclude .git --exclude .env --exclude backups \
  --exclude mobile --exclude web/node_modules --exclude web/dist \
  ./ root@203.0.113.10:/opt/tolqyn/
```

(Либо `git clone` на сервере, если репозиторий доступен оттуда.)

## 3. Секреты

На сервере:

```bash
cd /opt/tolqyn
bash deploy/gen-secrets.sh tolqyn.kz you@example.com
```

Скрипт создаёт `.env` со случайными паролями и печатает пароль админа (`admin@eventhub.kz`) — **сохраните его** в менеджер паролей.
При старте backend заменяет им демо-пароль `Admin123!` из миграции, так что демо-пароль на сервере не работает.
Сменить пароль админа: поправьте `ADMIN_PASSWORD` в `.env` и выполните `docker compose -f docker-compose.prod.yml up -d backend`.

`.env` не теряйте: без `POSTGRES_PASSWORD` не подключиться к уже созданной базе.

## 4. Запуск

```bash
cd /opt/tolqyn
docker compose -f docker-compose.prod.yml up -d --build
docker compose -f docker-compose.prod.yml ps        # все сервисы running / healthy
docker compose -f docker-compose.prod.yml logs -f caddy backend   # Ctrl+C для выхода
```

Проверка с Mac:

```bash
curl -s https://tolqyn.kz/api/v1/cities | head -c 300
curl -sI https://tolqyn.kz/legal/privacy.html | head -1   # HTTP/2 200
```

И откройте `https://tolqyn.kz` в браузере — должен открыться веб-кабинет.

## 5. Наполнить ленту — до отправки на ревью

В боевой базе **нет демо-ивентов**. Если ревьюер откроет приложение и увидит пустую ленту, это почти гарантированный отказ (Apple 2.1 / 4.2).

1. Войдите в `https://tolqyn.kz` как `admin@eventhub.kz`.
2. Создайте (или используйте готовые проверенные) организации и опубликуйте несколько реальных ивентов в городе по умолчанию — Кызылорде — и желательно ещё в паре городов.
3. Проверьте в собранном приложении, что лента показывает именно их.

## 6. Сборка приложения

```bash
cd mobile
flutter build ipa       --dart-define=SERVER_URL=https://tolqyn.kz
flutter build appbundle --dart-define=SERVER_URL=https://tolqyn.kz
```

Ссылки для App Store Connect и Play Console: `https://tolqyn.kz/legal/privacy.html`, `https://tolqyn.kz/legal/terms.html` (подробнее — `docs/store-publishing.md`).

## 7. Обновление

```bash
# на Mac: та же команда rsync, что в разделе 2, затем на сервере:
cd /opt/tolqyn && docker compose -f docker-compose.prod.yml up -d --build
docker image prune -f
```

Миграции базы применяются автоматически при старте backend.

## 8. Резервные копии

Сервис `backup` раз в сутки делает дамп в `/opt/tolqyn/backups/` и хранит 14 дней.
Дампы лежат на том же сервере — периодически забирайте их к себе (или включите платное резервное копирование в PS Cloud):

```bash
rsync -az root@203.0.113.10:/opt/tolqyn/backups/ ~/tolqyn-backups/
```

Восстановление из дампа:

```bash
cd /opt/tolqyn
docker compose -f docker-compose.prod.yml stop backend
docker compose -f docker-compose.prod.yml exec -T postgres \
  pg_restore -U tolqyn -d tolqyn --clean --if-exists < backups/tolqyn-2026-12-12.dump
docker compose -f docker-compose.prod.yml start backend
```

## Частые проблемы

| Симптом | Причина |
|---|---|
| Caddy в логах: `challenge failed` / нет сертификата | Домен ещё не указывает на IP сервера или закрыты порты 80/443 |
| Сборка падает с `killed` / `signal: killed` | Мало памяти — проверьте, что swap включён (`free -h`) |
| backend перезапускается, в логах `ADMIN_PASSWORD` | Пароль короче 12 символов |
| backend: `password authentication failed` | Поменяли `POSTGRES_PASSWORD` после первого запуска — у созданной базы остался старый пароль |
