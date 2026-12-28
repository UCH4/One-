# Research: Jugadores cerca para invitar

## 1. Cómo encontrar jugadores cerca sin exponer ubicación
- **Decision**: colección `one_disponibles/{uid}` con `celda` (casilla de `Cerca`, 0,05°) y `puestos`.
  Búsqueda: `celda in [9 casillas alrededor de la cancha]`, luego se traen los perfiles (ya públicos,
  con lat/long aproximados) y se filtra por distancia ≤ radio del jugador y ≤ radio de búsqueda.
- **Rationale**: reusa las casillas existentes; una sola consulta indexable; la casilla no revela más
  que lo que ya muestra el perfil aproximado.
- **Alternatives**: geohash con librería (dependencia nueva, Skip); consultar todos los perfiles
  (no escala, expone más).

## 2. Límites (3 por invitado/día, 10 por partido)
- **Decision**: invitar = lote atómico que crea la invitación y suma 1 a
  `one_limite_invitaciones/{invitado}_{AAAAMMDD}` y a `invitacionesEnviadas` del partido; las reglas
  validan con `getAfter` que no pasen de 3 y 10.
- **Rationale**: sin servidor extra; las reglas lo hacen cumplir aunque alguien modifique la app.
- **Alternatives**: endpoint del Worker (más código y secretos); confiar en la app (inseguro).

## 3. Aceptar la invitación
- **Decision**: el invitado, en un lote, pasa la invitación a `aceptada` y se agrega a `aceptados` del
  partido con el puesto invitado; regla nueva `entroPorInvitacion()` en la actualización del partido.
- **Rationale**: mismo resultado que pedir + aceptar, sin otro paso del organizador.
- **Alternatives**: crear una solicitud aceptada (dos escrituras más y lógica duplicada).

## 4. Aviso al invitado
- **Decision**: evento `invitacionPartido` en `Nube.eventos` → el Worker manda push al invitado.
- **Rationale**: mismo camino que los avisos existentes.

## 5. Valor por defecto de "Aparecer"
- **Decision**: prendido si `Cerca.activado` (Disponible para reemplazos) ya estaba prendido; si no,
  apagado. Se guarda en el teléfono y se refleja creando/borrando `one_disponibles/{uid}`.
