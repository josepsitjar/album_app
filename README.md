# KeepYourPhoto Mobile (`keepyourphoto_app`)

Client mòbil Android en **Flutter** per a **keepyourphoto.com** (`applicationId`: `com.keepyourphoto.app`).
Per a les regles d'arquitectura, disseny adaptatiu i endpoints de l'API Django, consulta [AGENTS.md](AGENTS.md).

---

## Requisits i Entorn Configurat

L'entorn local està configurat amb les rutes següents (registrades també a `flutter config` i `~/.bashrc`):

* **Flutter SDK:** `~/flutter`
* **OpenJDK 17:** `~/Android/jdk-17`
* **Android SDK (API 36):** `~/Android/Sdk`
* **Emulador Android (AVD):** `keepyourphoto_pixel_8` (Pixel 8, Android API 36, `google_apis;x86_64`)

Si obres un terminal antic i no reconeix `adb` o `emulator`, recarrega el perfil:

```bash
source ~/.bashrc
```

Pots comprovar que tot l'entorn Android està correcte amb:

```bash
flutter doctor
```

---

## 1. Engegar l'Emulador Android

1. Llista els emuladors disponibles:

   ```bash
   flutter emulators
   ```

2. Arrenca l'emulador configurat:

   ```bash
   flutter emulators --launch keepyourphoto_pixel_8
   ```

3. Espera uns segons que arrenqui Android i comprova que Flutter detecta el dispositiu connectat:

   ```bash
   flutter devices
   ```

*(Opcional: també pots arrencar-lo directament amb `emulator -avd keepyourphoto_pixel_8`).*

---

## 2. Inicialitzar i Executar l'App

Des de l'arrel del projecte (`/home/josep/PERSONAL/APP_KYP`):

1. Instal·la les dependències:

   ```bash
   flutter pub get
   ```

2. Si has modificat fitxers de traducció (`lib/l10n/*.arb`) o models (`@freezed` / `@JsonSerializable`), regenera el codi:

   ```bash
   flutter gen-l10n
   dart run build_runner build
   ```

3. Executa l'aplicació a l'emulador actiu (connectat per defecte a `https://www.keepyourphoto.com/apidjrframework/`):

   ```bash
   flutter run
   ```

   Si vols apuntar temporalment a una altra URL de backend (per exemple, un servidor Django local):

   ```bash
   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/apidjrframework/
   ```

   > **Nota:** A l'emulador d'Android, `10.0.2.2` apunta al `localhost` del teu ordinador.

---

## 3. Verificació, Tests i Compilació APK

* **Anàlisi estàtica:**
  ```bash
  flutter analyze
  ```
* **Proves unitàries i de widget:**
  ```bash
  flutter test
  ```
* **Generar APK de debug:**
  ```bash
  flutter build apk --debug
  ```
  L'APK es desa a `build/app/outputs/flutter-apk/app-debug.apk`.
