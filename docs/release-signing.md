# Подпись release-сборки Android (Google Play)

Ключ создаётся один раз. Если его потерять, обновлять приложение в Play станет нельзя
(без Play App Signing). Храните `upload-keystore.jks` и пароли в менеджере паролей, а не в git.

## 1. Создать ключ загрузки

```bash
keytool -genkey -v -keystore ~/keys/tolqyn-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

## 2. Создать `mobile/android/key.properties` (в `.gitignore`)

```properties
storePassword=<пароль хранилища>
keyPassword=<пароль ключа>
keyAlias=upload
storeFile=/Users/<you>/keys/tolqyn-upload.jks
```

Если файла нет, `build.gradle.kts` подписывает release debug-ключом: так работает
`flutter run --release`, но Play такую сборку не примет.

## 3. Собрать

```bash
cd mobile
flutter build appbundle --release --dart-define=SERVER_URL=https://tolqyn-nine.vercel.app
# iOS (только iPhone, портрет):
flutter build ipa --release --dart-define=SERVER_URL=https://tolqyn-nine.vercel.app
```

Можно также передать `--dart-define=SUPPORT_EMAIL=...`: на этот адрес уходят жалобы
на события (по умолчанию тот же, что в политике конфиденциальности).

В Play Console включите **Play App Signing**: Google хранит ключ подписи приложения,
а ваш ключ остаётся только ключом загрузки, и при утере его можно сбросить.
