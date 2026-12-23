# Marketing

- `posts/`: imágenes listas (1080×1350). Se generan con `python3 marketing/fuente/armar.py`.
- `textos/`: el texto de cada publicación (mismo nombre que la imagen o el carrusel).
- `textos.md`: todos los textos juntos, la bio, las historias y el guion del reel.
- `publicar.mjs`: publica en Instagram con la API oficial de Meta.

## Opción simple: Meta Business Suite (sin configurar nada)
1. Entrá a business.facebook.com con tu cuenta y conectá el Instagram.
2. Crear publicación → subí las imágenes de `posts/` → pegá el texto de `textos/` → Programar.

## Opción automática: una vez, unos 20 minutos
1. **Cuenta profesional:** en Instagram → Configuración → Tipo de cuenta → Cambiar a cuenta profesional → Creador.
2. **Página de Facebook:** creá una página con el nombre del estudio y vinculale el Instagram
   (Configuración de la página → Cuentas vinculadas → Instagram).
3. **App de Meta:** en developers.facebook.com → Mis apps → Crear app → tipo "Empresa".
   Agregale el producto "Instagram" (API con inicio de sesión de Facebook).
4. **Token:** en developers.facebook.com/tools/explorer elegí tu app, pedí los permisos
   `instagram_basic`, `instagram_content_publish`, `pages_show_list` y `pages_read_engagement`, y tocá "Generar token".
   Pasalo a uno de larga duración (60 días) en developers.facebook.com/tools/debug/accesstoken → "Extender".
5. **Id de Instagram:** en el explorador pedí `me/accounts?fields=instagram_business_account` y copiá el número.
6. Creá `marketing/.env` (nunca se sube al git):
   ```
   IG_USUARIO=el número del paso 5
   IG_TOKEN=el token del paso 4
   ```
7. Probá sin publicar: `node marketing/publicar.mjs post 2-testers --probar`. Después sin `--probar`.

Las imágenes se toman del repositorio público, así que primero se sube el git y después se publica.
Cada 60 días hay que renovar el token (paso 4).
