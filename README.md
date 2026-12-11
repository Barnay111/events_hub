# EventHub Kyzylorda — Backend Platform

Платформа мероприятий и возможностей Кызылорды и Казахстана (MVP Backend).

## 🚀 Технологический стек

- **Язык**: Java 21
- **Фреймворк**: Spring Boot 3.3.4 (Spring Web, Spring Security, Spring Data JPA, Spring Cache)
- **База данных**: PostgreSQL 16
- **Миграции БД**: Liquibase
- **Кэширование**: Redis (Spring Data Redis)
- **Безопасность**: Spring Security + JWT (Access Token & Refresh Token)
- **Маппинг**: MapStruct + Lombok
- **Документация**: Springdoc OpenAPI / Swagger UI
- **Контейнеризация**: Docker & Docker Compose

---

## 🏗 Архитектура

Проект построен как **модульный монолит** с разделением по бизнес-доменам в пакете `kz.eventhub`:

- `auth` — регистрация, авторизация (JWT), генерация и отзыв refresh-токенов.
- `user` — управление пользователями, профилями и ролями (`USER`, `ORGANIZER`, `MODERATOR`, `ADMIN`).
- `city` — справочник городов Казахстана.
- `category` — справочник категорий мероприятий.
- `tag` — теги для классификации возможностей.
- `organization` — профили организаций и заявки на верификацию организаторов.
- `event` — каталог мероприятий, динамический поиск, фильтры по городам/целевой аудитории/датам/форматам, черновики и модерация.
- `favorite` — персональные списки избранного пользователей.
- `admin` — очередь модерации публикаций и подтверждение организаций с аудитом действий (`moderation_history`).
- `security` — JWT фильтрация, `UserPrincipal` и Spring Security конфиг.
- `common` — единый формат ответов (`ApiResponse`, `PageResponse`) и глобальный обработчик ошибок (`@RestControllerAdvice`).

---

## 🛠 Быстрый запуск

### 1. Запуск через Docker Compose (Рекомендуется)

Запуск PostgreSQL 16, Redis и готового приложения backend:

```bash
docker-compose up --build -d
```

Приложение будет доступно по адресу: `http://localhost:8080`, веб-кабинет организатора — `http://localhost:3000`.

### 2. Локальный запуск (для разработки)

1. Убедитесь, что запущены PostgreSQL и Redis (можно использовать `docker-compose up postgres redis -d`).
2. Скопируйте файл конфигурации:
   ```bash
   cp .env.example .env
   ```
3. Соберите и запустите проект:
   ```bash
   mvn clean spring-boot:run
   ```

---

## 🖥 Веб-кабинет организатора (`web/`)

React + Vite + TypeScript. Каждая организация управляет своими мероприятиями:

1. Пользователь регистрируется и подаёт заявку на организацию.
2. Модератор подтверждает её (`PATCH /api/v1/admin/organizations/{id}/verify?approve=true`) — владелец получает роль `ORGANIZER`.
3. В кабинете выбирается организация → список её мероприятий по статусам, создание и редактирование черновиков, отправка на модерацию. Причина отклонения видна в форме.

Мероприятия от имени неподтверждённой организации создать нельзя.

```bash
cd web
npm install
npm run dev        # http://localhost:5173, /api проксируется на http://localhost:8080
```

Другой адрес бэкенда: `API_PROXY_TARGET=http://host:port npm run dev`. В Docker кабинет раздаёт nginx и проксирует `/api` на сервис `backend`.

---

## 📚 Swagger / Documentation

После запуска приложения интерактивная документация REST API доступна по адресам:
- **Swagger UI**: [http://localhost:8080/swagger-ui.html](http://localhost:8080/swagger-ui.html)
- **OpenAPI JSON**: [http://localhost:8080/v3/api-docs](http://localhost:8080/v3/api-docs)

---

## 🧪 Тестирование

Запуск модульных и интеграционных тестов:

```bash
mvn clean test
```

---

## 👥 Роли и тестовая учётная запись

В стартовых миграциях Liquibase предустановлена учётная запись администратора:
- **Email**: `admin@eventhub.kz`
- **Пароль**: `Admin123!`
- **Роли**: `ADMIN`, `MODERATOR`, `USER`
