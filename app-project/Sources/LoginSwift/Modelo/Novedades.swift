import Foundation

/// Lo nuevo de una versión: se muestra una vez, al abrir la app después de actualizar.
struct LoNuevo: Hashable {
    var version: Int
    var icono: String
    var titulo: String
    var texto: String
}

enum Novedades {
    /// Agregá acá lo nuevo de cada versión que se publica.
    static let lista: [LoNuevo] = [
        LoNuevo(version: 48, icono: "calendar", titulo: "Tu racha en el widget", texto: "En Configurar → Widget elegí qué muestra: automático, tu racha de semanas jugando o partidos cerca. Si tenés partido en las próximas 24 horas, aparece igual."),
        LoNuevo(version: 47, icono: "phone.fill", titulo: "Teléfono y precio de las canchas", texto: "En Canchas ves cuánto sale la hora y escribís por WhatsApp con un toque. ¿Sabés el dato de una cancha? Cargalo y lo ven todos."),
        LoNuevo(version: 45, icono: "house", titulo: "Widget que cambia solo", texto: "En Android, el widget muestra la cuenta regresiva y quién falta, te pide votar la figura al terminar, te avisa de votaciones del grupo y de partidos cerca."),
        LoNuevo(version: 44, icono: "square.and.arrow.up", titulo: "Invitá al grupo entero con un link", texto: "Si creaste un grupo, tocá Invitar por link y mandalo al WhatsApp: cada uno entra solo, sin agregarlos de a uno."),
        LoNuevo(version: 43, icono: "calendar", titulo: "Widget del próximo partido", texto: "En Android, agregá el widget de One a tu pantalla de inicio y mirá tu próximo partido sin abrir la app."),
        LoNuevo(version: 42, icono: "star.fill", titulo: "Fotos del partido", texto: "Después de jugar, subí las fotos al partido. Las ven solo los que jugaron."),
        LoNuevo(version: 42, icono: "person.2.fill", titulo: "Lo que hacen tus amigos", texto: "En Avisos → Amigos ves cuando arman un partido, se suman o ganan un logro. Reaccioná con un emoji."),
        LoNuevo(version: 42, icono: "calendar", titulo: "Votá el día del partido", texto: "En tu grupo armá una votación de día y hora. Con el más votado, creás el partido en un toque."),
        LoNuevo(version: 41, icono: "person.2.fill", titulo: "Buscar jugadores", texto: "¿Te falta uno? En tu partido mirá quiénes están cerca y juegan de eso, e invitalos. Vos elegís si aparecés en Configurar."),
        LoNuevo(version: 41, icono: "star.fill", titulo: "Carta dorada", texto: "Invitá 3 amigos con tu link y tu carta de jugador pasa a dorada."),
        LoNuevo(version: 41, icono: "square.and.arrow.up", titulo: "Compartí el resultado", texto: "En el partido, mandá el resultado como imagen al grupo."),
        LoNuevo(version: 41, icono: "mappin.circle.fill", titulo: "Canchas favoritas", texto: "Tocá la estrella en un partido: los de esa cancha te salen primero."),
        LoNuevo(version: 39, icono: "bubble.left.fill", titulo: "Reaccioná en el chat", texto: "Mantené apretado un mensaje para reaccionar o copiarlo."),
        LoNuevo(version: 39, icono: "map.fill", titulo: "Toda la Argentina", texto: "Ahora podés elegir tu zona en cualquier provincia: primero la provincia, después tu localidad."),
        LoNuevo(version: 37, icono: "trophy.fill", titulo: "Ranking de grupos", texto: "Desafiá con tu grupo al partido de otro grupo. Si los dos organizadores cargan el mismo resultado, suman puntos: ganarle a uno de arriba suma más."),
        LoNuevo(version: 37, icono: "calendar", titulo: "Racha", texto: "Cuántas semanas seguidas venís jugando. Si esta semana todavía no jugaste, te avisamos el jueves."),
        LoNuevo(version: 37, icono: "play.fill", titulo: "Revancha", texto: "En un partido vs, \"Armar la revancha\" crea el mismo partido para otra semana con tu equipo."),
        LoNuevo(version: 36, icono: "bell.fill", titulo: "Avisos solo de tu puesto", texto: "En Configurar, con \"Disponible para reemplazos\" prendido, elegí tus puestos: te avisamos solo si falta uno de esos."),
        LoNuevo(version: 36, icono: "location.fill", titulo: "¿Llegaron todos?", texto: "10 minutos antes te avisamos para hacer check-in. Si organizás, ves quién falta y les escribís."),
        LoNuevo(version: 36, icono: "calendar", titulo: "Tu mes en One", texto: "En tu perfil: partidos, goles, canchas y tu dupla del mes, listo para compartir en historias."),
        LoNuevo(version: 36, icono: "bubble.left.fill", titulo: "Encuestas en los grupos", texto: "\"¿Quién va el jueves?\": armá una encuesta en tu grupo fijo y todos votan con un toque."),
        LoNuevo(version: 36, icono: "dollarsign.circle.fill", titulo: "Cobrar sin perseguir", texto: "Si organizás, ves quién falta pagar y se lo recordás por el chat con tu alias. Y si dan lluvia, preguntás si se juega."),
        LoNuevo(version: 35, icono: "location.fill", titulo: "Check-in en la cancha", texto: "Cuando llegás, tocá \"Llegué a la cancha\": los demás ven que estás. Se puede desde 45 minutos antes."),
        LoNuevo(version: 35, icono: "trophy.fill", titulo: "Torneos femeninos y mixtos", texto: "Al armar un torneo elegís quiénes juegan: abierto, femenino o mixto."),
        LoNuevo(version: 35, icono: "checkmark.circle.fill", titulo: "Los capitanes cargan el resultado", texto: "Cada capitán carga cómo salió su partido. Si los dos coinciden, queda en la tabla."),
        LoNuevo(version: 35, icono: "star.fill", titulo: "Tu carta con tus notas", texto: "La carta de jugador ahora muestra la nota que te pusieron tus compañeros y lo que más destacan."),
        LoNuevo(version: 35, icono: "person.2.fill", titulo: "Goleadores del grupo", texto: "En cada grupo fijo ves la tabla de goleadores y los últimos resultados."),
        LoNuevo(version: 35, icono: "trophy.fill", titulo: "Compartí al campeón", texto: "Cuando termina un torneo, compartí el cartel del campeón en tus historias."),
        LoNuevo(version: 35, icono: "person.2.fill", titulo: "Logros nuevos", texto: "Puntual (5 check-ins) y Embajador (3 amigos que entran con tu link)."),
        LoNuevo(version: 34, icono: "trophy.fill", titulo: "Semis, final y campeón", texto: "Cuando termina la liga, el organizador arma la fase final: semis 1° vs 4° y 2° vs 3°, y la final se arma sola. Al final se ve el campeón."),
        LoNuevo(version: 33, icono: "person.fill", titulo: "Tu @usuario", texto: "Tu apodo se puede repetir, tu @usuario no: así te encuentran seguro. Lo cambiás en tu perfil."),
        LoNuevo(version: 33, icono: "checkmark.circle.fill", titulo: "Amigos y grupos con aceptación", texto: "Para ser amigos, el otro tiene que aceptar. Y a un grupo entrás solo si aceptás la invitación."),
        LoNuevo(version: 33, icono: "star.fill", titulo: "Torneos más claros", texto: "Ves en qué puesto va tu equipo, tu próximo partido, las fechas estimadas y cómo queda la fase final."),
        LoNuevo(version: 32, icono: "bell.fill", titulo: "Ahora se llama Refuerzo", texto: "Lo que era \"alquilar jugador\" ahora es pedir un refuerzo: si te falta uno a último momento, ofrecés un pago y el que viene va como refuerzo."),
        LoNuevo(version: 32, icono: "person.fill", titulo: "Equipos más parejos", texto: "Al armar los equipos, One usa las calificaciones de cada uno para separar a los mejores."),
        LoNuevo(version: 32, icono: "checkmark.circle.fill", titulo: "Más fluida", texto: "Cambiar de pestaña con la barra de abajo ahora es instantáneo y parejo."),
        LoNuevo(version: 29, icono: "bell.fill", titulo: "Alquilar jugador", texto: "¿Te falta uno de urgencia? En las últimas 24 horas podés ofrecer plata al que venga a completar. Se ve en naranja y lo aceptás vos. Le pagás por alias: One no cobra nada."),
        LoNuevo(version: 29, icono: "star.fill", titulo: "Calificá a tus compañeros", texto: "Después del partido, poné del 1 al 10 su ataque, defensa, pase, físico y actitud. Es anónimo y suma a su perfil."),
        LoNuevo(version: 29, icono: "magnifyingglass", titulo: "Chats más ordenados", texto: "Buscá cualquier chat y plegá Partidos, Grupos o Amigos para encontrar todo más rápido."),
        LoNuevo(version: 26, icono: "star.fill", titulo: "¿Se paga o es gratis?", texto: "Cada partido dice si cada uno paga su parte o si es gratis, en el mapa y en las listas. El alias se copia con un toque."),
        LoNuevo(version: 26, icono: "info.circle.fill", titulo: "El botón ?", texto: "En el mapa, tocá ? y te explicamos cada cosa: colores, filtros, canchas y alertas."),
        LoNuevo(version: 26, icono: "play.fill", titulo: "Más rápida y una guía nueva", texto: "La app anda más fluida y pesa la mitad. La guía suma cómo leer el mapa, tu carta, los logros y el ranking."),
        LoNuevo(version: 25, icono: Icono.trofeo, titulo: "Equipo de la semana", texto: "En Ranking: los 5 que más jugaron esta semana en tu barrio. Compartilo en tus historias."),
        LoNuevo(version: 25, icono: "mappin.circle.fill", titulo: "Canchas de tu zona", texto: "En el mapa, tocá Canchas: dónde se juega cerca, con los partidos próximos de cada una."),
        LoNuevo(version: 25, icono: "person.crop.circle.fill", titulo: "Fotos en todos lados", texto: "Las fotos aparecen en los jugadores del partido, en los pedidos y en tus amigos. Tu carta para compartir lleva la tuya."),
        LoNuevo(version: 24, icono: Icono.trofeo, titulo: "Logros", texto: "12 logros con anillos que se llenan jugando, organizando y cumpliendo. Mirá los tuyos en el perfil."),
        LoNuevo(version: 24, icono: "star.fill", titulo: "Tu carta de jugador", texto: "Media de 40 a 99 y nivel Debut, Titular o Crack. Compartila, y mirá la de cualquiera con Ver perfil."),
        LoNuevo(version: 24, icono: "person.crop.circle.fill", titulo: "Foto de perfil", texto: "Subila en Configurar. La revisamos antes de mostrarla."),
        LoNuevo(version: 24, icono: "bell.fill", titulo: "Alertas de partidos", texto: "\"Avisame cuando haya fútbol 5 los martes de noche que busque arquero\": armala desde el mapa con Avisame."),
        LoNuevo(version: 24, icono: "mappin.circle.fill", titulo: "Mapa por horario", texto: "Lima si empieza en menos de 3 horas, blanco si es hoy. Tus partidos llevan ✓ y el mapa arranca donde estás."),
        LoNuevo(version: 24, icono: "checkmark.circle.fill", titulo: "¿Vas?", texto: "Te preguntamos 24, 12 y 4 horas antes. Cuanto más tarde te bajás, más descuenta, y cada falta se borra a los 60 días."),
        LoNuevo(version: 23, icono: "square.and.arrow.up", titulo: "Compartí tu partido al toque", texto: "Apenas lo publicás, mandalo al grupo de WhatsApp. Los que no tienen One se anotan desde el link."),
        LoNuevo(version: 22, icono: "checkmark.circle.fill", titulo: "Actualizar sin vueltas", texto: "El botón Actualizar ya no cierra la app, y te avisamos de una versión nueva más rápido."),
        LoNuevo(version: 21, icono: "person.crop.circle.fill", titulo: "Partidos de amigos", texto: "En el mapa, el filtro Amigos muestra los partidos que arma un amigo o donde ya juega alguno."),
        LoNuevo(version: 21, icono: "checkmark.circle.fill", titulo: "Arreglos", texto: "Ya no aparece \"Sin conexión\" al entrar, los botones se ven mejor y el filtro de insultos conoce los de acá."),
        LoNuevo(version: 20, icono: "calendar", titulo: "Partido fijo", texto: "El de todas las semanas: cuando termina, se arma solo el siguiente y los que jugaron tienen su lugar guardado."),
        LoNuevo(version: 20, icono: "bell.fill", titulo: "Falta uno cerca", texto: "Prendelo en Configurar y te avisamos cuando a alguien de tu zona le falta un jugador. Si organizás, lo pedís con un toque."),
        LoNuevo(version: 20, icono: "square.and.arrow.up", titulo: "Anotarse sin la app", texto: "Desde el link del partido, los que no tienen One se anotan con su nombre. Vos los aceptás."),
        LoNuevo(version: 20, icono: "calendar", titulo: "Agregar al calendario", texto: "En el partido, un toque y queda agendado."),
        LoNuevo(version: 20, icono: "checkmark.circle.fill", titulo: "Repetir un partido", texto: "El mismo partido otra semana con los que jugaron, en un toque. Y si alguien no viene, liberás su lugar."),
        LoNuevo(version: 19, icono: "person.2.fill", titulo: "Lista de espera automática", texto: "Si alguien se baja, entra solo el primero que esperaba y le avisamos. Se prende al crear el partido."),
        LoNuevo(version: 19, icono: "map.fill", titulo: "Nivel y quiénes juegan", texto: "Cada partido dice si es tranqui, intermedio o competitivo, y si es femenino o mixto. Filtralo en el mapa."),
        LoNuevo(version: 19, icono: "checkmark.circle.fill", titulo: "Alias para pagar", texto: "Quien organiza pone su alias: lo copiás con un toque y le avisás que ya pagaste."),
        LoNuevo(version: 19, icono: "bell.fill", titulo: "Los avisos abren el partido", texto: "Tocá una notificación y vas directo a ese partido. Los links de One también abren la app."),
        LoNuevo(version: 19, icono: "info.circle.fill", titulo: "Reportar un problema", texto: "En Configurar, Ayuda. En la beta de Android también podés sacudir el teléfono: va con captura."),
        LoNuevo(version: 18, icono: "square.and.arrow.up", titulo: "Pasá el partido por WhatsApp", texto: "En el partido, tocá Compartir: el link muestra qué puesto falta y abre One ahí mismo. Si no la tienen, la bajan."),
        LoNuevo(version: 18, icono: "person.crop.circle.fill", titulo: "Tu tarjeta de jugador", texto: "En tu perfil: partidos, puesto, veces figura y reputación, lista para subir a tus historias."),
        LoNuevo(version: 18, icono: "checkmark.circle.fill", titulo: "Tester fundador", texto: "Por probar One en la beta, tu perfil lleva la insignia para siempre. ¡Gracias!"),
        LoNuevo(version: 17, icono: "checkmark.circle.fill", titulo: "Buscar actualización", texto: "En Configurar, abajo de la versión: revisá cuando quieras si hay una nueva."),
        LoNuevo(version: 16, icono: "person.crop.circle.fill", titulo: "Entrá con Google", texto: "Y si ya tenés cuenta con mail, vinculala con Google desde Configurar: entrás con cualquiera de las dos."),
        LoNuevo(version: 16, icono: "bubble.left.fill", titulo: "Todos los chats juntos", texto: "Partidos, amigos y grupos, en la solapa Chats de Avisos."),
        LoNuevo(version: 16, icono: "map.fill", titulo: "Mapa más claro", texto: "En Android, el mapa ahora es color crema y se lee mejor."),
        LoNuevo(version: 15, icono: "checkmark.circle.fill", titulo: "Actualizar ya no se traba", texto: "La app pesa menos de un tercio y, si Android frena la instalación, te ofrece bajarla desde la web."),
        LoNuevo(version: 15, icono: "info.circle.fill", titulo: "Novedades al actualizar", texto: "Cada vez que salga algo nuevo te lo contamos acá, una sola vez."),
        LoNuevo(version: 14, icono: "bell.fill", titulo: "¿Venís?", texto: "Un día antes te preguntamos si vas, y el organizador ve quién confirmó."),
        LoNuevo(version: 14, icono: "person.2.fill", titulo: "Amigos con lugar guardado", texto: "Al crear, guardale el puesto a un amigo o invitalo primero. También podés anotar a alguien sin la app."),
        LoNuevo(version: 14, icono: "plus.circle.fill", titulo: "Estoy solo yo", texto: "Los puestos arrancan en 0. Con un toque se busca el equipo entero menos tu puesto."),
        LoNuevo(version: 14, icono: "person.crop.circle.fill", titulo: "Grupos fijos", texto: "Los de siempre: chat propio y partidos que solo ven ustedes. Desde Perfil, Amigos."),
        LoNuevo(version: 14, icono: Icono.trofeo, titulo: "Resultado, figura e historial", texto: "Cargá cómo salió, votá a la figura y validá el resultado. Queda en tu historial."),
        LoNuevo(version: 14, icono: "checkmark.circle.fill", titulo: "Suplentes, equipos parejos y pagos", texto: "Anotate aunque esté lleno, armá equipos parejos con un toque y marcá quién pagó.")
    ]

    /// Número de compilación instalado (el 14 de "versión 0.0.1 (14)").
    static var instalada: Int {
        Int(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "") ?? 0
    }

    /// Lo que se agregó después de la última versión que vio la persona.
    static func desde(_ vista: Int, hasta: Int) -> [LoNuevo] {
        lista.filter { $0.version > vista && $0.version <= hasta }
    }
}
