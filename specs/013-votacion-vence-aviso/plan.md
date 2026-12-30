# Plan 013
- **Dónde**: servidor de avisos, en el cron que ya existe (`scheduled`, minutos 17 y 47).
- **Cómo**: runQuery a `one_grupos/*/encuestas` (collection group) con `cerrada != true` y `fecha` de los últimos 8 días; para cada una calcular `vencida()` con la misma lógica que la app (portar `Encuesta.vencida` a `src/encuestas.js`).
- **Una vez**: marcar `avisadaVencida: true` con escritura condicionada (`currentDocument.updateTime`), y solo mandar si la marca se escribió.
- **Reglas**: el campo `avisadaVencida` solo lo escribe el servidor (la app no lo puede tocar).
- **Índice**: collection group `encuestas` por `fecha` (probar en producción, ver memoria de índices).
- **Riesgo**: costo de lecturas: con pocos grupos es despreciable; limitar a 200 por pasada.
