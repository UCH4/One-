# Spec 017: Widget más dinámico (Android)

**Estado**: hecha · 2026-12-29 · pedido de Ucha: "que sea más dinámico"

## Historias
1. (P1) Si el partido es dentro de 24 h, veo una **cuenta regresiva que corre sola** ("Empieza en 2:14:30"), sin abrir la app.
2. (P1) Veo una **barra de cupos** (9/10) y qué falta ("Falta arquero").
3. (P2) Veo el **clima** del partido si la app ya lo trajo ("24° · 30 % de lluvia").
4. (P2) El widget **cambia de color**: naranja si falta gente y faltan menos de 3 h; lima con "¡Equipo completo!"; "Jugando ahora" durante el partido.

## Requisitos
- FR1 Solo cosas que Android permite en widgets (RemoteViews): Chronometer en cuenta regresiva, ProgressBar, fondos.
- FR2 Sin nombres ni fotos de otras personas.
- FR3 Sin gasto de batería extra: el reloj lo corre Android; los datos se refrescan como antes.
