# Investigación nocturna — 28/12/2026

Lo que quedó hecho esta noche, lo que falta publicar y lo que se puede mejorar, ordenado por prioridad.

## Hecho (en git, NO publicado)
| Qué | Dónde | Pruebas |
|---|---|---|
| Fotos del partido (006) | app + Worker + reglas | servidor 89, reglas 417, app 86 |
| Borrar cuenta borra fotos de partidos y feed | Worker `DELETE /foto-partido/mias`, Nube.borrarTodo | — |
| Android: pestañas livianas (solo mapa queda armado) | RaizView.paginas | compila Kotlin |
| Perfil: pedidos a internet como mucho 1 por minuto | Tienda.refrescarPerfil | — |
| Solapas sin cortar + degradé a la derecha si se deslizan | Estilo.Solapas | — |
| Encuestas vencen / se cierran (007) | Grupos, GruposView, reglas | 7 reglas + 1 Swift |

## Para publicar cuando digas "dale"
1. `firebase deploy --only firestore:rules` (fotos + encuestas).
2. `npx wrangler deploy` (fotos del partido + borrado).
3. Instalar en el iPhone y probar: subir foto en un partido ya empezado, votar/cerrar encuesta.
4. Subir v42 a Play (armar-play.sh + publicar-play.mjs).

## Cosas a revisar en el teléfono (no se pueden probar con pruebas automáticas)
- Android: que cambiar de pestaña ya no se trabe (si sigue, próximo paso: medir con Android Studio Profiler qué vista tarda).
- Que el degradé de las solapas se vea bien sobre el fondo de Avisos.
- Que al volver a una pestaña (ej. Avisos) no pierda la solapa elegida: ahora se re-arma al abrir. Si molesta, guardar la solapa elegida en la Tienda.

## Ideas de mejora, por prioridad
### Alta (rápidas, mucho impacto)
1. **Bajarme del partido más arriba** en el detalle (ya anotado): hoy hay que scrollear mucho.
2. **Aviso al grupo cuando se cierra una votación** con el horario ganador (push por el Worker, evento `encuestaCerrada`).
3. **Fotos: aviso push** "Subieron fotos del partido" a los que jugaron (1 por partido por día, para no molestar).
4. **Fotos en el feed de amigos**: "Nico subió 3 fotos del partido" (solo a amigos que jugaron, por privacidad).
5. **Indicador de carga en fotos** (AsyncImage queda en gris si falla): mostrar "No se pudo cargar" con reintento.

### Media
6. **Widget próximo partido (003)**: el pendiente más pedido; WidgetKit en iPhone, Glance en Android. 2–3 sesiones.
7. **Recordatorio de votar**: si una votación de horario tiene <50% de votos 24 h antes del primer horario, aviso al grupo.
8. **Fotos sin recorte cuadrado**: hoy se recortan a 512×512; para fotos de partido conviene 1080 px del lado largo (subir TAMANO_MAXIMO del Worker a ~700 KB).
9. **Modo offline**: mostrar arriba "Última actualización hace X min" en Mis partidos.
10. **Accesibilidad**: etiquetas de VoiceOver/TalkBack en la barra de abajo y en las reacciones de emoji.

### Baja / costo
11. Verificación por teléfono (004): necesita plan Blaze (SMS pagos). Alternativa gratis: verificación por mail + reputación.
12. Dominio propio uchalabs.com (mejor para links y App Links).

## Riesgos anotados
- Firestore gratuito (Spark): 50k lecturas/día. Feed (120 docs por carga) + fotos pueden sumar; si crecen los usuarios, cachear el feed 5 min.
- Workers AI gratis: ~10k neuronas/día; cada revisión de foto gasta. Límites puestos: 20 fotos/hora por IP, 5 por persona por partido.
- Índice: la consulta de borrar fotos usa `runQuery` por `autorId` en `one_fotos_partido` (campo simple, índice automático: OK).

## Marketing
El agente de marketing está armando `marketing/plan-semana-v42.md`: 28 piezas para 7 días (4 por día, 1 reel diario). Nada se publica sin tu OK.
