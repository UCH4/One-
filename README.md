<p align="center">
  <img src="docs/portada.png" alt="One: tres teléfonos con el perfil, el mapa de partidos y el detalle de un partido">
</p>

<h1 align="center">One</h1>

<p align="center">
  <strong>¿Les falta uno para el partido? Encontralo en el mapa.</strong><br>
  App para conseguir jugadores y sumarse a partidos de fútbol en Buenos Aires.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-17%2B-0B2B1F?logo=apple&logoColor=white" alt="iOS 17 o más nuevo">
  <img src="https://img.shields.io/badge/Android-9%2B-0B2B1F?logo=android&logoColor=white" alt="Android 9 o más nuevo">
  <img src="https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white" alt="Swift y SwiftUI">
  <img src="https://img.shields.io/badge/Firebase-Auth%20y%20Firestore-FFCA28?logo=firebase&logoColor=black" alt="Firebase Auth y Firestore">
  <img src="https://img.shields.io/badge/Google%20Play-prueba%20cerrada-D9F54F" alt="Estado: prueba cerrada en Google Play">
</p>

<p align="center">
  <a href="#cómo-funciona">Cómo funciona</a> ·
  <a href="#probarla-en-tu-computadora">Probarla</a> ·
  <a href="#cómo-está-hecha">Cómo está hecha</a> ·
  <a href="#para-aprender-leyendo-el-código">Para aprender</a> ·
  <a href="#qué-falta">Qué falta</a>
</p>

> **¿Querés probarla?** En Android, sumate a la prueba de Google Play en [uchalabs.pages.dev/probar](https://uchalabs.pages.dev/probar).

## Cómo funciona

1. **Armás tu perfil.** Elegís de qué jugás en Fútbol 5, 7 y 11, y hasta qué distancia querés ir.
2. **Buscás en el mapa.** Cada marcador es un partido al que le falta gente, con su hora.
3. **Pedís un lugar.** Quien organiza ve tu perfil y te acepta o no.
4. **Coordinan por el chat.** Cada partido tiene el suyo, solo para los que juegan.

¿Te falta gente a vos? Publicás el partido con los puestos que buscás y te llegan los pedidos.

En la pestaña **Torneos** se arma una liga todos contra todos de 3 a 8 equipos, con fixture y tabla automáticos, y hay un **ranking** de partidos jugados: general, por municipio y entre amigos. Los que se anotan sin equipo pueden hablar en el chat del torneo, y los capitanes los invitan a sumarse.

Cada uno tiene un **código de amigo** para invitar por WhatsApp: cuando alguien lo usa, quedan amigos los dos. En Avisos → **Ideas**, los testers dejan ideas, errores y quejas, y votan las de los demás.

| Perfil | Mapa | Partido |
|:---:|:---:|:---:|
| <img src="docs/capturas/perfil.jpg" width="240" alt="Perfil con una cancha para elegir el puesto"> | <img src="docs/capturas/mapa.jpg" width="240" alt="Mapa de Buenos Aires con la hora de cada partido"> | <img src="docs/capturas/partido.jpg" width="240" alt="Detalle de un partido, con mapa, fecha y lugares"> |
| Tu puesto en cada formato | Partidos cerca, con filtros | Cuándo, dónde y cómo llegar |

| Crear | Avisos | Chat |
|:---:|:---:|:---:|
| <img src="docs/capturas/crear.jpg" width="240" alt="Formulario para publicar un partido"> | <img src="docs/capturas/avisos.jpg" width="240" alt="Pedidos de jugadores y respuestas"> | <img src="docs/capturas/chat.jpg" width="240" alt="Chat de un partido"> |
| Marcás la cancha en el mapa | Pedidos y respuestas | Un chat por partido |

<details>
<summary><strong>Ver el mapa en Android</strong></summary>

<br>

Sale del mismo código. Cambia el mapa: Apple Maps en iPhone y MapLibre con el estilo de OpenFreeMap en Android.

<img src="docs/capturas/mapa-android.jpg" width="240" alt="El mismo mapa de partidos en Android">

</details>

Los partidos y las personas de las capturas son de ejemplo.

**Un lugar se puede elegir de cinco formas:** escribiendo una dirección, pegando un enlace de Google Maps, con la ubicación del teléfono, desde una lista con las localidades de la provincia y los barrios de Capital, o tocando el mapa.

## Probarla en tu computadora

No hace falta tener Firebase: sin configurarlo, la app abre con partidos de ejemplo.

**Necesitás** una Mac con [Xcode](https://developer.apple.com/xcode/) y [Skip](https://skip.dev). Para Android, también [Android Studio](https://developer.android.com/studio).

```bash
brew install skiptools/skip/skip
skip checkup
```

`skip checkup` revisa que esté todo instalado y avisa si falta algo. Después:

```bash
git clone https://github.com/UCH4/One-.git
cd One-/app-project
open Project.xcworkspace
```

En Xcode elegí el esquema **LoginSwift App**, un simulador de iPhone, y tocá ▶.

> [!TIP]
> Xcode también intenta abrir la app en Android. Para usar solo el iPhone, poné `SKIP_ACTION = none` en `app-project/Darwin/LoginSwift.xcconfig`.

Para Android, con un emulador abierto o un teléfono conectado:

```bash
export PATH="$(dirname "$(/usr/bin/xcrun -f swift)"):$PATH"
gradle -p Android installDebug
```

<details>
<summary><strong>Conectarla a tu propio Firebase</strong></summary>

<br>

1. Creá un proyecto en la [consola de Firebase](https://console.firebase.google.com) y agregá una app de iOS y otra de Android, las dos con el identificador `com.uch4.OneMore`.
2. Activá **Authentication** con correo y contraseña, y creá una base de **Firestore**.
3. Bajá los dos archivos de configuración y ponelos acá:
   - `app-project/Darwin/GoogleService-Info.plist`
   - `app-project/Android/app/google-services.json`
4. Publicá los permisos desde `app-project`:

```bash
firebase deploy --only firestore --project TU_PROYECTO
```

Esos dos archivos están en `.gitignore`, así que no se suben al repo.

</details>

## Cómo está hecha

Se escribe **una sola vez en Swift**. En iPhone corre tal cual, y [Skip](https://skip.dev) la traduce a Kotlin para Android.

```mermaid
flowchart TD
    codigo["Código en Swift<br>pantallas y lógica"]
    codigo -->|directo| ios["iPhone<br>SwiftUI y Apple Maps"]
    codigo -->|Skip traduce| android["Android<br>Jetpack Compose y MapLibre"]
    ios <--> firebase[("Firebase<br>cuentas, partidos y chats")]
    android <--> firebase
```

Adentro de la app, los datos siempre hacen el mismo recorrido:

```mermaid
flowchart TD
    vistas["Vistas<br>lo que se ve"] -->|toque| tienda["Tienda<br>las reglas"]
    tienda -->|guarda| nube["Nube<br>Firestore"]
    nube -->|novedades| tienda
    tienda -->|redibuja| vistas
```

### Carpetas

```text
One-/
├── app-project/               la app actual
│   ├── Sources/LoginSwift/
│   │   ├── Modelo/            datos, reglas, cuenta y Firebase
│   │   ├── Vistas/            las pantallas
│   │   ├── Skip/              lo que es solo de Android, en Kotlin
│   │   └── Resources/         lista de localidades
│   ├── Tests/                 pruebas automáticas
│   ├── Darwin/                proyecto de iPhone
│   ├── Android/               proyecto de Android
│   └── firestore.rules        quién puede leer y escribir cada dato
├── docs/                      imágenes de esta página
└── LoginSwift/                la primera versión, de referencia
```

### Sin internet

La app muestra lo último que se cargó: tus partidos creados, a los que te uniste y los chats. Para publicar, unirte, responder o escribir hace falta conexión, así nadie ocupa un lugar que ya no está.

### Privacidad y permisos

- Podés borrar tu cuenta y tus datos desde la configuración del perfil.
- Del perfil se guarda un punto redondeado a 1 km aproximadamente, nunca tu dirección.
- El chat de un partido lo leen solo quien organiza y los jugadores aceptados.
- Tus amigos y la gente que bloqueaste están en un documento que solo podés leer vos.
- Los permisos se controlan en el servidor, en [`firestore.rules`](app-project/firestore.rules), y no solo en la app.

### Cumplir con el partido

- Hasta 3 horas antes te bajás sin problema. Entre 3 y 2 horas antes te podés bajar, pero queda anotado como baja tarde. Con menos de 2 horas, ya no.
- Quien organiza puede sacar a alguien hasta 3 horas antes, y después del partido marcar quién no fue.
- Las bajas tarde y los "no fue" arman la reputación que ve el organizador antes de aceptarte. Los que no fueron tampoco suman en el ranking.
- Todo esto lo controla también el servidor, en las reglas de Firebase.

### Convivencia

- Desde un partido, un pedido, un torneo o el nombre de alguien en el chat podés **reportar** o **bloquear**.
- Si bloqueás a alguien, dejás de ver sus partidos, torneos, mensajes y pedidos, y el servidor no lo deja pedirte lugar ni anotarse en tus torneos. No se le avisa.
- Los reportes los ve solo quien administra la app, desde la consola de Firebase.
- Nombres, canchas, torneos, equipos y mensajes pasan por un filtro de insultos ([`Moderacion.swift`](app-project/Sources/LoginSwift/Modelo/Moderacion.swift)).

### Tests

Prueban los filtros, los cupos, los pedidos, los torneos, el ranking y los enlaces de mapas, en Swift y también en el código traducido a Kotlin. Se corren desde `app-project`:

```bash
swift test
```

Las reglas de Firebase tienen sus propias pruebas en [`pruebas-reglas`](app-project/pruebas-reglas), contra el emulador local:

```bash
firebase emulators:start --only firestore --project demo-reglas   # en otra terminal
cd pruebas-reglas && npm install && npm test
```

Los detalles para desarrollar y publicar la beta están en las [notas técnicas](app-project/README.md).

## Para aprender leyendo el código

El proyecto también es para aprender Swift, así que el código está comentado paso a paso y en castellano. Un buen orden, de lo más fácil a lo más difícil:

1. [`Modelos.swift`](app-project/Sources/LoginSwift/Modelo/Modelos.swift): qué es un partido, un perfil y un puesto.
2. [`Estilo.swift`](app-project/Sources/LoginSwift/Vistas/Estilo.swift): cómo se leen las pantallas de SwiftUI.
3. [`PerfilView.swift`](app-project/Sources/LoginSwift/Vistas/PerfilView.swift): una pantalla completa.
4. [`Tienda.swift`](app-project/Sources/LoginSwift/Modelo/Tienda.swift): las reglas de la app.
5. [`Nube.swift`](app-project/Sources/LoginSwift/Modelo/Nube.swift): cómo se guarda todo en Firebase.

## Qué falta

La app está en prueba cerrada en Google Play. Estas son las ideas para más adelante:

- [ ] iPhone: avisos y App Store (necesitan la cuenta paga de Apple)
- [x] Google Play: firma de Play, página para borrar la cuenta, política de privacidad y prueba cerrada
- [ ] Pasar a producción en Google Play, después de 14 días con 12 testers
- [ ] Un dominio propio para los links
- [ ] Partidos privados y de grupo más protegidos en las reglas (hoy se esconden en la app)
- [ ] "Estoy libre", calificar puntualidad y fair play, rachas y resumen del año

Ya están: avisos en Android, links que abren el partido, entrar con Google, nivel de cada partido, historial con resultados validados, lista de espera automática, aviso de "falta uno cerca", partido fijo de todas las semanas, anotarse desde el link sin la app y agregar al calendario.

Si probás la beta, en [PROBAR.md](PROBAR.md) está la lista de qué mirar.

¿Encontraste un error o se te ocurre algo? [Contalo en un issue](https://github.com/UCH4/One-/issues).

## De dónde viene

One empezó como una app de iPhone hecha con UIKit para aprender Swift y Firebase. Después se rehízo de cero con SwiftUI y Skip para que también funcione en Android. El código original quedó en [`LoginSwift`](LoginSwift).

Las localidades salen de [Georef](https://www.argentina.gob.ar/georef) (datos.gob.ar) y los mapas de Android, de [OpenFreeMap](https://openfreemap.org) con datos de [OpenStreetMap](https://www.openstreetmap.org/copyright).
