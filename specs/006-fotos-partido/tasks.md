# Tasks: Fotos del partido

- [X] T001 Servidor: `POST /foto-partido/P` (revisión con IA, límites 30/5, ventana -30 min a +7 días) y `DELETE /foto-partido/P/FOTO` (autor u organizador); `GET /ver-foto-partido/FOTO`
- [X] T002 Reglas: `one_partidos/P/fotos` (leen los que jugaron, reportar sumándose) y `one_fotos_partido` (solo servidor) + 9 casos
- [X] T003 App: `FotoPartido`, Nube (traer, subir/borrar, reportar), Tienda
- [X] T004 `AlbumPartidoView` en el detalle del partido y `FotoGrandeView` (compartir, borrar, reportar)
- [X] T005 Pruebas: servidor 89/89, reglas 410/410, app 85/85
- [ ] T006 Publicar reglas y servidor (con el sí) y probar subiendo una foto real
- [ ] T007 Al borrar la cuenta, borrar también sus fotos de partidos (pendiente)

Notas: las fotos van recortadas en cuadrado de 512 px (lo mismo que las de perfil). La dirección de cada foto tiene un id al azar y solo la conocen los que ven el álbum.
