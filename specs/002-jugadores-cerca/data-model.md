# Data Model: Jugadores cerca para invitar

## Disponible — `one_disponibles/{uid}`
| Campo | Tipo | Regla |
|---|---|---|
| celda | string | formato `F_C` de `Cerca`; requerido |
| puestos | [string] | 1 a 3 valores de `Posicion` |
| desde | number (epoch) | fecha reciente |
Existe solo si el usuario prendió "Aparecer en Buscar jugadores". Escribe/borra solo el dueño.

## Invitación — `one_partidos/{partidoId}/invitaciones/{invitadoUid}`
| Campo | Tipo | Regla |
|---|---|---|
| organizadorId | string | = organizador del partido = quien crea |
| puesto | string | un puesto libre del partido |
| estado | string | `pendiente` → `aceptada` / `rechazada`; `vencida` se calcula |
| fecha | number | reciente |
| vence | number | min(fecha + 24 h, inicio del partido) |
Transiciones: solo el invitado cambia `pendiente` → `aceptada`/`rechazada`, antes de `vence`.
El organizador puede borrarla (cancelar) mientras está pendiente.

## Límite diario — `one_limite_invitaciones/{invitadoUid}_{AAAAMMDD}`
| Campo | Tipo | Regla |
|---|---|---|
| cuenta | int | 1..3, solo sube de a 1 en el mismo lote que crea una invitación |

## Partido (cambios)
- `invitacionesEnviadas`: int 0..10, sube de a 1 con cada invitación.
- `aceptados[uid] = puesto` permitido al invitado con invitación `aceptada` vigente.

## Valores calculados en la app
- Distancia redondeada a km (mínimo "a 1 km").
- Orden: distancia ascendente, luego reputación descendente.
