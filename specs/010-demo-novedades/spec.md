# Spec 010: Modo demo con las novedades de la 42 (para reels)

**Estado**: hecha · 2026-12-29

## Problema
El plan de marketing tiene 5 reels sobre funciones nuevas que no aparecían en el modo demo, y los reels se graban con la app real (sin cuentas reales).

## Historia
(P1) Como Ucha, lanzo el simulador con `-demo -demoNovedades` y se recorre solo: feed de amigos → votación en el chat del grupo → fotos del partido → buscar jugadores cerca.

## Requisitos
- FR1 Todo inventado y local: no toca Firebase (Sesion ya usa AlmacenEnMemoria con -demo, solo en DEBUG).
- FR2 Fotos: dibujadas al momento (degradé + emoji), guardadas en temporales.
- FR3 Jugadores cerca: lista fija (Tienda.demoCerca), se usa solo si no hay nube.

## Cómo grabar
1. Compilar Debug para simulador (`xcodebuild ... -configuration Debug -destination "generic/platform=iOS Simulator"`).
2. `xcrun simctl launch --terminate-running-process <sim> com.uch4.OneMore -demo -demoNovedades`
3. `xcrun simctl io <sim> recordVideo app.mp4` mientras corre (~30 s).
