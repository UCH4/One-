# Spec 018: Widget que cambia según el momento (Android)

**Estado**: hecha · 2026-12-29 · Ucha eligió las 4 ideas "en orden de prioridad" (7, 6, 8, 5)

## Modos (en este orden de prioridad)
1. Próximo partido dentro de 24 h: cuenta regresiva, **puntitos por lugar** (hasta 12; si son más, barra), colores; al organizador, si falta gente y faltan < 3 h, botón **"Pedir refuerzo"** que abre el partido (no manda nada solo: evita toques sin querer).
2. **Después del partido** (hasta 12 h): "¿Cómo salió?" + "Votar figura".
3. **Votación del grupo abierta** en la que no voté: pregunta, 2 opciones con más votos y "Votar" (abre el grupo).
4. Próximo partido en unos días.
5. **Partidos cerca** hoy que buscan gente (dentro de mi radio): cuántos y el más cercano + "Ver".
6. Nada: "Sin partidos".

## Requisitos
- Sin nombres ni fotos de otras personas (el nombre del grupo sí, es mío).
- Todo lo decide Modelo/ResumenWidget.swift (con pruebas); Android solo dibuja.
