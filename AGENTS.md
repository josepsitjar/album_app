# AGENTS.md - KeepYourPhoto Mobile (Android / Flutter)

Aquest document defineix el context, l'arquitectura, les regles de codificació i els rols dels agents d'IA (Antigravity) per al desenvolupament de l'aplicació Android de **keepyourphoto.com** utilitzant **Flutter**.

---

## 1. Visió General del Projecte

* **Nom del projecte:** KeepYourPhoto Mobile (Android)
* **Application ID (Android / Google Play):** `com.keepyourphoto.app`
* **Propòsit:** Client mòbil per a Android desenvolupat amb Flutter i visualitzador d'alt rendiment per a la plataforma web existent **keepyourphoto.com** (repositori backend: `josepsitjar/album`).
* **Backend Existent:** L'API ja està desenvolupada i desplegada amb **Django** (Django REST Framework). Tota l'autenticació d'usuaris i l'accés a les seves fotografies i àlbums es realitzarà exclusivament consumint aquesta API REST.
* **Objectiu principal:** Oferir una experiència fluida, ràpida, adaptativa i segura per explorar, visualitzar (incloent vista de mapa), cercar i gestionar les fotografies privades i àlbums de l'usuari autenticat, amb memòria cau intel·ligent.

---

## 2. Stack Tecnològic, Configuració i Publicació Android

* **Framework i Llenguatge:** Flutter (darrera versió estable) & Dart amb Null Safety estricte i anàlisi estàtica estricta (`strict-casts`, `strict-inference`, `strict-raw-types`).
* **Plataforma objectiu i Google Play:**
  * Android API 24+ (Android 7.0 o superior), `targetSdk` alineat amb els requisits vigents de Google Play, optimitzat per a **Material 3**.
  * Signatura de *release* mitjançant `android/key.properties` i keystore fora de control de versions (`.gitignore`), amb ofuscació/reducció R8 activada per a *release*.
  * Permisos mínims (`INTERNET`) i ús de *Scoped Storage* / `share_plus` per compartir o desar fotografies sense permisos amplis innecessaris.
  * Suport per a *Android App Links* (`keepyourphoto.com`) mitjançant `go_router`.
* **Configuració d'Entorns:** La URL base de l'API i variables d'entorn es configuren amb `--dart-define` (per defecte `API_BASE_URL=https://www.keepyourphoto.com/apidjrframework/`), sense *hardcoding* de secrets.
* **Arquitectura d'Estat i Injecció de Dependències (100% alineat amb `flutter-apply-architecture-best-practices`):**
  * Patró **MVVM** natiu de Flutter: **ViewModels** que estenen `ChangeNotifier` (o `Listenable`), exposant snapshots immutables d'estat, i **Views** que escolten canvis amb `ListenableBuilder` / `AnimatedBuilder`.
  * **Injecció de Dependències:** `provider` per registrar i injectar *Services*, *Repositories* i *ViewModels* per constructor.
* **Navegació:** `go_router` (amb `redirect` per a rutes protegides segons l'estat d'autenticació escoltant el ViewModel/Repositori de sessió, i suport per a Deep Links des de `keepyourphoto.com`).
* **Xarxa i API (Django Integration):** `dio` amb un `QueuedInterceptor` per injectar la capçalera d'autenticació DRF (`Authorization: Token <token>`), gestió d'expiració/revocació davant errors `401 Unauthorized` (tancament de sessió), i mapeig d'errors estàndard de Django REST Framework.
* **Càrrega i Caché d'Imatges Privades:**
  * Totes les imatges del backend són **privades** i requereixen la capçalera `Authorization: Token <token>` en cada petició (o URLs signades S3 si el backend retorna URLs signades); mai són accessibles públicament sense autenticació.
  * Utilitzar `cached_network_image` (amb un `CacheManager` personalitzat recolzat en el client `Dio` autenticat per a recursos protegits de l'API) i `extended_image` / visualitzador tàctil per al zoom.
* **Mapes / Geolocalització:** `flutter_map` + `latlong2` utilitzant tessel·les d'OpenStreetMap (sense API key ni facturació de Google Maps) per renderitzar el *FeatureCollection* de `/photosGeojson/`. Configurar una capçalera `User-Agent` identificativa amb `com.keepyourphoto.app` conforme a la política d'ús d'OSM.
* **Emmagatzematge Local:** `flutter_secure_storage` (Android Keystore) per guardar el token DRF de Django de forma xifrada, i `shared_preferences` per a preferències no sensibles d'usuari.
* **Serialització:** `freezed` + `json_serializable` amb `FieldRename.snake` per als models d'API.

---

## 3. Arquitectura del Projecte (`lib/`)

El projecte segueix estrictament la separació de capes i l'estructura híbrida de la skill `flutter-apply-architecture-best-practices` (**UI agrupada per funcionalitat; Data i Domain agrupats per tipus**):

```text
lib/
├── data/
│   ├── models/                 # API DTOs (freezed / json_serializable amb FieldRename.snake)
│   ├── repositories/           # Single source of truth: consumeixen Services, retornen Domain Models, caché i reintents
│   └── services/               # Wrappers sense estat d'APIs externes (Dio client, SecureStorage, Preferences, CacheManager)
├── domain/
│   ├── models/                 # Models de domini nets i immutables (freezed), independents del format JSON
│   └── use_cases/              # Opcional: només per a lògica complexa o compartida entre diversos ViewModels
└── ui/
    ├── core/                   # Widgets compartits, tema Material 3 (Light/Dark), l10n, router, shell adaptativa
    └── features/
        ├── auth/
        │   ├── view_models/    # ChangeNotifier per login, registre, sessió i userinfo
        │   └── views/          # Pantalles i widgets purs amb ListenableBuilder
        ├── gallery/
        │   ├── view_models/    # Paginació infinita DRF, filtres i estat de graella
        │   └── views/
        ├── photo_viewer/
        │   ├── view_models/    # Detall /single_photo/{id}/, metadades EXIF, accions compartir/descarregar
        │   └── views/
        ├── albums/
        │   ├── view_models/
        │   └── views/
        ├── map_view/
        │   ├── view_models/    # Càrrega i filtratge de GeoJSON /photosGeojson/
        │   └── views/
        └── settings/
            ├── view_models/    # Gestió de caché local, qualitat, contacte (/accounts/contact), logout
            └── views/
main.dart                       # Punt d'entrada i registre de dependències amb Provider
```

### Responsabilitats per Capa
* **Services (`data/services/`):** Classes sense estat que encapsulen `Dio`, emmagatzematge segur o plugins de plataforma. Retornen *API Models* (`data/models/`) o embolcalls `Result`.
* **Repositories (`data/repositories/`):** Consumeixen un o més *Services*. Transformen els *API Models* en **Domain Models** (`domain/models/`), gestionen la memòria cau en memòria/disc i actuen com a única font de veritat (*single source of truth*).
* **Use Cases (`domain/use_cases/`):** Capa **opcional**. Només s'afegeix quan una operació combina múltiples repositoris o té lògica de negoci complexa que embrutaria el ViewModel. Per a CRUD o lectura simple, el ViewModel crida directament el Repositori.
* **ViewModels (`ui/features/*/view_models/`):** Estenen `ChangeNotifier`, reben *Repositories* (o *Use Cases*) per constructor, gestionen els estats de càrrega/error/dades i exposen getters immutables i mètodes de comanda.
* **Views (`ui/features/*/views/`):** Widgets lleugers (`StatelessWidget` sempre que sigui possible) que utilitzen `ListenableBuilder` / `AnimatedBuilder`. Cap lògica de negoci ni crides HTTP dins la vista.

---

## 4. Disseny Adaptatiu i Responsive (Obligatori)

Tota la UI ha de complir les regles de la skill `flutter-build-responsive-layout` per garantir compatibilitat amb telèfons, tauletes, dispositius plegables i mode multifinestra a Android:

1. **No bloquejar l'orientació de pantalla:** L'app ha de suportar tant orientació vertical (*portrait*) com horitzontal (*landscape*).
2. **Mesura d'espai basada en finestra:**
   * Utilitzar `LayoutBuilder` (`constraints.maxWidth`) per decidir quin arbre de widgets construir segons l'espai assignat pel pare.
   * Utilitzar `MediaQuery.sizeOf(context)` per obtenir la mida de la finestra de l'app.
   * **Prohibit** utilitzar `MediaQuery.orientationOf` o `OrientationBuilder` a prop de l'arrel de l'arbre, i **prohibit** comprovar tipus de maquinari ("phone" vs "tablet").
3. **Navegació adaptativa:** Definir un punt de ruptura (p. ex. `largeScreenMinWidth = 600.0`) al shell principal per alternar entre navegació inferior (`NavigationBar`) en amplades estretes i barra lateral (`NavigationRail`) en pantalles àmplies.
4. **Graelles i llistats optimitzats:**
   * Sempre renderitzar de forma diferida (`ListView.builder`, `GridView.builder`, `SliverGrid`, `SliverList`).
   * A la galeria i llistat d'àlbums, usar `SliverGridDelegateWithMaxCrossAxisExtent` perquè el nombre de columnes s'ajusti dinàmicament a l'amplada de la finestra.
5. **Restricció d'amplada en pantalles grans:** Embolcallar formularis (login, registre, contacte), blocs de text i pantalles de configuració dins de `Center` -> `ConstrainedBox(constraints: BoxConstraints(maxWidth: 600))` (o fins a `800` en llistes de lectura) per evitar que s'estirin horitzontalment de forma antinatural.
6. **Múltiples entrades:** Suportar interacció tàctil, ratolí, *trackpad* i dreceres de teclat bàsiques (p. ex. fletxes/Escape al visualitzador de fotos) amb àrees tàctils accessibles.

---

## 5. Rols dels Agents i Workflow de Desenvolupament

Quan implementis una nova funcionalitat, assumeix el rol adequat i segueix **seqüencialment** els 8 passos de `flutter-apply-architecture-best-practices`:

1. **Definir Domain Models** (`lib/domain/models/`) immutables amb `freezed`.
2. **Implementar Services** (`lib/data/services/`) i **API Models** (`lib/data/models/` amb `FieldRename.snake`).
3. **Implementar Repositories** (`lib/data/repositories/`) consumint els *Services* i retornant *Domain Models*.
4. **Aplicar Lògica Condicional (Opcional):** Crear un *Use Case* a `lib/domain/use_cases/` només si cal lògica complexa o creuada entre repositoris; altrament passar al pas 5.
5. **Implementar el ViewModel** (`lib/ui/features/<feature>/view_models/`) estenent `ChangeNotifier` amb injecció per constructor.
6. **Implementar la View** (`lib/ui/features/<feature>/views/`) amb `ListenableBuilder` i disseny adaptatiu (`LayoutBuilder`, `ConstrainedBox`, etc.).
7. **Injectar Dependències** al contenidor `provider` a `main.dart` / mòdul DI.
8. **Executar Validació:** `flutter analyze` i proves unitàries/de widget per a *Repositories*, *Services* (interceptors JWT) i *ViewModels*.

### Focus per Àrees
* **Integrador API Django & Dades:** Implementar autenticació DRF Token (`POST api-token-auth/` i `Authorization: Token <token>`) amb `QueuedInterceptor` a `Dio`, suportar paginació estàndard DRF (`count`, `next`, `previous`, `results`) i garantir l'autenticació en la càrrega d'imatges privades.
* **UI/UX, Rendiment & Memòria Android:** Prioritzar els 60/120 fps amb `SliverGrid`/`SliverList`, transicions `Hero` entre graella i visualitzador, gestos naturals (pinch-to-zoom, double-tap, swipe) i ús de `memCacheWidth` / `memCacheHeight` a les graelles per evitar errors *Out Of Memory (OOM)* en imatges pesades, alliberant recursos en tancar el visualitzador.
* **QA & Testing:** Escriure proves unitàries per a la serialització JSON de Django, l'interceptor d'autenticació, la transformació Repository -> Domain Model i proves de widget per a pantalles crítiques i adaptatives.

---

## 6. Regles i Convencions de Codi

1. **Idioma del Codi:** Tots els identificadors (classes, variables, funcions, fitxers) i comentaris tècnics s'escriuran en **anglès**. Els textos visibles per a l'usuari (UI) es gestionaran mitjançant fitxers de localització (`l10n` / ARB) suportant inicialment **català, castellà i anglès**.
2. **Mapeig Python/Django a Dart:** Les respostes de l'API vindran en `snake_case`. S'ha d'utilitzar `json_serializable` amb `fieldRename: FieldRename.snake` als *API Models* de `data/models/` per mantenir `camelCase` idiomàtic a Dart.
3. **Tipatge Estricte:** Prohibició d'utilitzar `dynamic` tret que sigui estrictament necessari en deserialització JSON de baix nivell (p. ex. parsing de geometria GeoJSON dins `data/models/`).
4. **Immutabilitat:** Utilitzar `const` en tots els widgets possibles i classes immutables per als models i snapshots d'estat.
5. **Gestió d'Errors de Django:** Parsejar adequadament els codis HTTP (`400 Bad Request` amb validacions de camps de DRF com `detail` o `non_field_errors`, `401 Unauthorized` per netejar la sessió i redirigir al login, `403 Forbidden`, `404` i `500`) i mapejar-los a errors de domini tipats.
6. **Seguretat i Privacitat:** El token d'autenticació i les URLs privades de les fotografies **mai** s'han de registrar als logs de producció ni exposar sense autenticació.

---

## 7. Mapa d'Endpoints de l'API Django (`keepyourphoto.com`)

Aquests són els endpoints reals disponibles al backend (`urls.py` de l'app `album`):

### Autenticació i Usuaris (DRF TokenAuthentication)
* **Obtenir Token (Login principal):** `POST api-token-auth/` -> Envia `username` (email) i `password`; retorna `token`. Enviar a totes les peticions protegides com `Authorization: Token <token>`.
* **Informació de l'usuari:** `GET userinfo/` -> Dades del perfil de l'usuari autenticat.
* **Registre d'usuari:** `POST accounts/register` (sense barra final segons `urls.py`).
* **Contacte:** `POST accounts/contact` (sense barra final).
* *(Nota: El backend també exposa `/api/token/` (SimpleJWT), però els endpoints protegits com `/userinfo/` i `/photos/` utilitzen `TokenAuthentication` (`www-authenticate: Token`)).*

### Fotografies, Àlbums i Geolocalització (DRF DefaultRouter)
* **Llistat de fotos (Galeria):** `GET photos/` (suporta filtres/paginació segons `PhotoViewSet`).
* **Detall d'una foto:** `GET single_photo/{id}/` (utilitzar quan s'obri una foto al `photo_viewer` per obtenir resolució completa i metadades).
* **Àlbums:** `GET albums/` i `GET albums/{id}/` (col·leccions de l'usuari).
* **Mapa de fotos (GeoJSON):** `GET photosGeojson/` (retorna un *GeoJSON FeatureCollection* amb les coordenades de les fotografies per pintar-les al mapa amb `flutter_map`).
* **Fitxers d'imatge:** Si el backend retorna rutes del propi API, incloure la capçalera `Authorization: Token <token>` (o utilitzar directament URLs signades si l'emmagatzematge S3 les proporciona).

### Regla sobre Esquemes JSON
* Tot i que les rutes ja estan confirmades, **els agents NO han d'inventar els noms dels camps interns** de `Photo`, `Album`, `UserInfo` o `GeoJSON`. Abans de generar el model Dart de cadascun, s'ha de demanar a l'usuari el fragment de `serializers.py` o un exemple de resposta JSON real d'aquell endpoint.

---

## 8. Instruccions d'Execució per a l'Agent

* Abans de generar codi nou, revisa l'estructura existent a `lib/data/`, `lib/domain/` i `lib/ui/` per evitar duplicar widgets, repositoris o serveis.
* No introdueixis Riverpod, Bloc ni altres gestors d'estat que contradiguin l'arquitectura MVVM amb `ChangeNotifier` + `provider` definida a la Secció 2 i 3.
* Quan implementis una funcionalitat, verifica sempre amb `flutter analyze` i `flutter test` abans de donar-la per completada.
