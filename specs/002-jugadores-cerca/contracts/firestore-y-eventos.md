# Contratos: reglas de Firestore y eventos

## Reglas (resumen de lo que MUST permitir y negar)
- `one_disponibles/{uid}`: leer → autenticado; crear/actualizar/borrar → solo `uid == auth.uid`,
  campos `celda, puestos, desde` válidos.
- `invitaciones/{invitado}` (crear): quien crea es el organizador; existe `one_disponibles/{invitado}`;
  el invitado no bloqueó al organizador; `getAfter` de límite diario ≤ 3 y del partido ≤ 10;
  el puesto está libre; el partido no empezó.
- `invitaciones/{invitado}` (actualizar): solo el invitado; solo `estado` de `pendiente` a
  `aceptada`/`rechazada`; antes de `vence`.
- `one_partidos/{id}` (actualizar por invitado): agrega solo `aceptados[auth.uid] = puesto` si su
  invitación queda `aceptada` en el mismo lote (`getAfter`).
- `one_limite_invitaciones/*`: leer → nadie; escribir → solo dentro del lote de invitar, +1.

Casos de prueba obligatorios (prueba.mjs): crear disponible propio sí / ajeno no; invitar siendo
organizador sí / no organizador no; 4.ª invitación del día no; 11.ª del partido no; aceptar el
invitado sí / otro no; aceptar vencida no; entrar al partido sin invitación aceptada no.

## Evento al servidor de avisos
`{ tipo: "invitacionPartido", partidoId, invitadoId }` → push al invitado:
"{organizador} te invita a jugar de {puesto}: {día hora} en {cancha}". El Worker verifica que la
invitación exista y esté pendiente antes de mandar.
