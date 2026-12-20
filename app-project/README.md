# One: notas técnicas

Para ver qué es la app y cómo probarla, empezá por la [portada del repo](../README.md).

App para conseguir jugadores y sumarse a partidos de fútbol. Un solo código en Swift para iOS y Android, con [Skip](https://skip.dev) en modo Lite: en iOS corre SwiftUI y en Android se traduce a Kotlin y Jetpack Compose.

## Pantallas

- **Entrada**: crear cuenta o entrar con mail y contraseña, y armar el perfil la primera vez.
- **Perfil**: un puesto para cada formato (Fútbol 5, 7 y 11), zona, radio, app de mapas preferida, partidos a los que te uniste y los que creaste.
- **Mapa**: un marcador por partido, búsqueda por lugar y filtros por tu puesto, formato, posición y horario.
- **Crear**: publicar un partido marcando la cancha en el mapa y responder solicitudes, con el perfil de cada solicitante.
- **Avisos**: solicitudes, respuestas y un chat por partido.

## Organización

- `Sources/LoginSwift/Modelo`: modelos, lógica (`Tienda.swift`), cuenta (`Sesion.swift`), Firebase (`Nube.swift`) y datos de prueba (`Almacen.swift`).
- `Sources/LoginSwift/Vistas`: pantallas en SwiftUI.
- `Sources/LoginSwift/Skip/MapaOSM.kt`: mapa de OpenStreetMap para Android. En iOS se usa Apple Maps.
- `Darwin` y `Android`: los proyectos de cada plataforma.

## Ubicación

Un lugar se elige de cinco formas: escribiendo una dirección o localidad, pegando un enlace de Google Maps, con la ubicación del teléfono, desde la lista por partido o tocando el mapa.

- `Modelo/Ubicador.swift` busca direcciones y lee los enlaces. En iOS usa MapKit y en Android, `Skip/UbicacionAndroid.kt` con el buscador del sistema y, si no encuentra nada, Nominatim (OpenStreetMap).
- `Resources/localidades.json` trae las localidades de la provincia de Buenos Aires y los barrios de Capital, con su punto. Sale de [Georef](https://www.argentina.gob.ar/georef) (datos.gob.ar) y funciona sin conexión.
- Del perfil se guarda un punto redondeado a 1 km aproximadamente, nunca la dirección.

## Firebase

Las cuentas usan Authentication (mail y contraseña) y los datos, Firestore, en las colecciones `one_perfiles`, `one_partidos` (con `mensajes` adentro) y `one_solicitudes`.

Estos dos archivos se bajan de la consola de Firebase y no se suben al repo:

- `Android/app/google-services.json`
- `Darwin/GoogleService-Info.plist`

Los permisos están en `firestore.rules`. Se publican desde la consola o con `firebase deploy --only firestore:rules --project <id>`. Para probarlos sin tocar los datos reales hace falta Java 21:

```bash
firebase emulators:start --project demo-one --only auth,firestore
```

## Correr

Los comandos usan el Swift de Xcode. El de `swiftly` (6.3.2) no puede compilar el plugin de Skip con Xcode 27.

```bash
export PATH="$(dirname "$(/usr/bin/xcrun -f swift)"):$PATH"
swift test                                # tests
gradle -p Android installDebug            # Android, con un emulador o teléfono conectado
open Project.xcworkspace                  # iOS, esquema "LoginSwift App"
```

Al compilar desde Xcode, Skip también lanza la app en Android. Para compilar solo iOS, poné `SKIP_ACTION = none` en `Darwin/LoginSwift.xcconfig`.

## Publicar la beta de Android

```bash
./publicar-android.sh "Qué cambió en esta versión"
```

Sube el número de versión (`CURRENT_PROJECT_VERSION` en `Skip.env`), compila, sube el APK a Firebase App Distribution y avisa a los grupos `amigos` y `testing`. Los testers se agregan desde la consola de Firebase.

La app avisa cuando hay una versión nueva (`Actualizador.kt`). Ese aviso solo va en las versiones compiladas con `-Pbeta`: Google Play no lo permite.

El APK se firma con `~/.android/debug.keystore`. Guardá una copia fuera del repo: con otra firma, los teléfonos rechazan la actualización y hay que desinstalar la app.
