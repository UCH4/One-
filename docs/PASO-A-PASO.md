# Paso a paso: de la beta a Google Play

Checklist completo para publicar One. Marcá cada casilla a medida que avanzás.
Los textos para copiar y pegar están en [PLAY.md](PLAY.md).

---

## Parte 0: lo que ya está hecho ✅

- [x] App con reportes, bloqueos, filtro de insultos y borrado de cuenta desde la app
- [x] Edad mínima de 13 años al crear la cuenta
- [x] Términos: https://uchalabs.pages.dev/terminos
- [x] Privacidad: https://uchalabs.pages.dev/privacidad
- [x] Borrar cuenta sin la app: https://uchalabs.pages.dev/borrar-cuenta
- [x] Web del estudio: https://uchalabs.pages.dev (gratis)
- [x] Gmail del estudio: uchalabs@gmail.com
- [x] Llave para firmar la app, guardada fuera del repo en `~/Developer/One-firma/`
- [x] Script que arma la versión para Play: `app-project/armar-play.sh`
- [x] Huella de la llave cargada en Firebase

---

## Parte 1: cosas gratis para hacer ya (5 minutos)

### 1.1 Activar "Mirar sin cuenta"
1. Entrá a https://console.firebase.google.com con tu cuenta personal, que es la dueña del proyecto.
2. Proyecto **onemore** → **Authentication** → pestaña **Método de acceso**.
3. Tocá **Anónimo** → **Habilitar** → **Guardar**.

- [ ] Hecho

### 1.2 Copia de seguridad de la llave de firma
1. En Finder abrí la carpeta `~/Developer/One-firma/` (Ir → Ir a la carpeta…).
2. Copiá los dos archivos (`one-subida.jks` y `keystore.properties`) a un pendrive o a una carpeta privada de Google Drive.
3. **No los mandes por WhatsApp ni los subas a GitHub.**

- [ ] Hecho

### 1.3 Juntar testers
Google pide **12 testers durante 14 días**. Hoy hay 7 en Firebase.
1. Pedile a 5 amigos más (o más, por si alguno se va) su mail de Gmail.
2. Anotalos en una lista. Los vas a cargar en el paso 3.3.

- [ ] Tengo 12 mails o más

---

## Parte 2: crear la cuenta de Play Console (necesita tarjeta)

### 2.1 Pedir permiso para la tarjeta
Para tu papá: *"Son 25 dólares, un solo pago y para siempre, para publicar mis apps en Google Play. No hay nada mensual."*

- [ ] Tengo permiso

### 2.2 Registrarse
1. Abrí https://play.google.com/console **con la cuenta uchalabs@gmail.com**. Usá una ventana de incógnito si tenés tu cuenta personal abierta.
2. Tipo de cuenta: **Personal**.
3. **Acerca de ti → Tu experiencia:** el texto que está en la conversación, o resumido de [PLAY.md](PLAY.md).
4. **¿Usaste otra cuenta para Play Console?** → **No**.
5. **Sitio web:** `https://uchalabs.pages.dev`
6. **Contacto:** tu nombre real como en el DNI, el mail uchalabs@gmail.com (verificalo con el código) y tu celular con `+54 9` adelante.
7. Pagá los 25 dólares. Si la tarjeta falla, mirá la sección "Si el pago falla" al final.

- [ ] Cuenta creada y pagada

### 2.2b Sumar uchalabs como dueña de Firebase (gratis, ya)
No hace falta migrar nada: el proyecto puede tener las dos cuentas como dueñas.
1. Con tu cuenta personal: https://console.firebase.google.com → proyecto **onemore** → ⚙️ **Configuración del proyecto** → **Usuarios y permisos**.
2. **Agregar miembro** → `uchalabs@gmail.com` → rol **Propietario** → Agregar.
3. Abrí el mail de invitación en uchalabs@gmail.com y aceptala.
4. No saques tu cuenta personal: dejá las dos.

- [ ] Hecho

### 2.3 Verificar identidad
Google te pide una foto del **DNI** y a veces una selfie. Puede tardar entre unas horas y unos días.
También te pide verificar el celular con un SMS y, a veces, confirmar que tenés un celular Android (instalando la app de Play Console).

- [ ] Identidad verificada

---

## Parte 3: crear One en Play Console

### 3.1 Crear la app
1. **Crear app**.
2. Nombre: **One: partidos de fútbol** · Idioma: **Español (Latinoamérica)** · **App** · **Gratis**.
3. Aceptá las declaraciones y tocá **Crear app**.

- [ ] App creada

### 3.2 Completar "Contenido de la app"
En el menú: **Política → Contenido de la app**. Completá cada sección con las respuestas de [PLAY.md](PLAY.md):

- [ ] Política de privacidad: `https://uchalabs.pages.dev/privacidad`
- [ ] Acceso a la app: cuenta de prueba (la creamos juntos ese día)
- [ ] Anuncios: **No**, hasta que cargues la primera cancha patrocinada
- [ ] Clasificación del contenido (cuestionario)
- [ ] Público objetivo: 13 años o más
- [ ] Seguridad de los datos (la tabla de PLAY.md)
- [ ] Apps de noticias, salud, financieras, gubernamentales: **No** en todas

### 3.3 Ficha de Play Store
**Crecimiento → Presencia en Play Store → Ficha principal**:

- [ ] Descripción breve y completa (copiar de PLAY.md)
- [ ] Ícono 512×512: `docs/play/icono-512.png`
- [ ] Imagen destacada 1024×500: `docs/play/destacada.png`
- [ ] Capturas del celular: las 7 de `docs/play/` (1-mapa … 7-canchas), en ese orden. Se rehacen con `python3 marketing/fuente/play.py`
- [ ] Categoría: **Deportes** · mail de contacto: uchalabs@gmail.com

### 3.4 Prueba cerrada
1. **Pruebas → Prueba cerrada → Crear pista** (o usar "Alpha").
2. **Testers:** creá una lista de correos "Testers One" con los 12 mails o más.
3. **Países:** Argentina.
4. **Crear versión:**
   - En la terminal: `cd ~/Developer/One-/app-project && ./armar-play.sh`
   - Arrastrá el archivo `One-N.aab` que aparece en el Escritorio.
   - Notas de la versión: qué trae.
5. **Revisar y lanzar.** La primera revisión de Google puede tardar entre 1 y 7 días.
6. Cuando esté aprobada, copiá el **link para unirse a la prueba** y mandáselo a los testers.

- [ ] Versión subida
- [ ] Aprobada y link mandado

### 3.5 Después de la primera subida (avisame y lo hacemos juntos)
- [ ] Copiar las huellas SHA-1 y SHA-256 de **Configuración → Integridad de la app** y cargarlas en Firebase (si no, "Continuar con Google" falla en la versión de Play)
- [ ] Agregar el SHA-256 al servidor, para que los links abran la app directo
- [ ] Vincular Firebase con Play: en Firebase, ⚙️ → **Integraciones** → **Google Play** → Vincular (con uchalabs, que es dueña de los dos)

---

## Parte 4: los 14 días de prueba

- [ ] Que los 12 testers **acepten la invitación desde el link** e instalen One desde Play Store
- [ ] Que la usen seguido: Google mira que la prueba sea real
- [ ] Subir alguna versión nueva en el medio (`./armar-play.sh`) con mejoras de lo que reporten
- [ ] Contar los días desde que hay 12 anotados. Si alguno se va y quedan menos de 12, sumá otro rápido

---

## Parte 5: pedir la publicación

1. Pasados los 14 días aparece **"Solicitar acceso a producción"** en el panel.
2. Google hace preguntas sobre la prueba: cómo reclutaste testers, qué cambiaste con lo que dijeron. Respondé con la verdad: los cambios de las versiones están en "Lo nuevo" de la app.
3. Cuando lo aprueben: **Producción → Crear versión** → subir el último .aab → **Lanzar**.

- [ ] Acceso a producción aprobado
- [ ] **One publicada en Google Play** 🎉

---

## Parte 6: opcional, cuando haya plata

- [ ] **Dominio uchalabs.com** (unos 10 dólares por año, en Cloudflare → Domain Registration). Después lo conecto y los links pasan a `one.uchalabs.com`; los de `uchalabs.pages.dev` siguen andando.
- [ ] **Mail hola@uchalabs.com** gratis con Cloudflare Email Routing (necesita el dominio).
- [ ] **Canchas patrocinadas:** cuando una cancha pague, se carga en Firestore → `one_patrocinios`, y en Play cambiás "Anuncios" a **Sí**.
- [ ] **App Store (iPhone):** 99 dólares por año, más adelante.

---

## Moderar fotos reportadas

Las fotos de perfil las revisa la IA antes de mostrarse. Si igual alguien reporta una:
1. Firebase → Firestore → colección `one_reportes`: mirá el `reportadoId`.
2. Andá a la colección `one_fotos` y borrá el documento con ese id. La foto deja de verse en menos de una hora.
3. Si es grave, borrá la cuenta desde Authentication.

---

## Si el pago falla

1. Activá las **compras internacionales** en la app de la tarjeta.
2. Que el **nombre y la dirección** del perfil de pagos de Google coincidan con los de la tarjeta.
3. Tené saldo para los 25 dólares más los impuestos argentinos.
4. Sin VPN, y con el país del perfil de pagos en **Argentina** (no se puede cambiar después).
5. Probá con una tarjeta de banco. Mercado Pago, Ualá o Brubank a veces andan y a veces no.
6. Si sale un código de error (por ejemplo "OR-CCSEH-05"), pasámelo.
