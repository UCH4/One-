# Spec 019: Elegir qué muestra el widget + racha (Android)

**Estado**: hecha · 2026-12-31 · Ucha: "el widget estaría bueno que haya más opciones" → eligió elegir qué muestra y la racha.

## Qué cambia
1. **Configurar → Widget → "El widget muestra"**: Automático (como hoy) · Mi racha · Partidos cerca.
   - En los tres, un partido mío dentro de 24 h sigue ganando (no se pierde lo urgente).
   - "Mi racha": siempre la racha (si no hay partido en 24 h).
   - "Partidos cerca": partidos cerca hoy; si no hay, la racha.
2. **Modo nuevo "racha"**: "🔥 Tu racha" · "N semanas" · "Ya jugaste esta semana ✅" o "Esta semana todavía no jugaste" · "Mejor: M · X partidos". Con 0 semanas: "Arrancá tu racha" y botón "Buscar partido".
3. En Automático la racha reemplaza a "Sin partidos" cuando no hay otra cosa.

## Requisitos
- Preferencia guardada en el teléfono (el widget es local). Sin datos de otras personas.
- La decisión vive en Modelo/ResumenWidget.swift con pruebas; Android solo dibuja.

## Tareas
- [x] T001 ResumenWidget.racha + decidir(preferencia:) + pruebas
- [x] T002 Tienda.widgetMuestra + Configurar
- [x] T003 WidgetOne.kt dibuja "racha"
- [x] T004 Novedades v48
