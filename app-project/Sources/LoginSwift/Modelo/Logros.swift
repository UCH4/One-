import Foundation

/// Un logro con su progreso, como en las consolas: un anillo que se llena hasta completarse.
struct Logro: Identifiable, Hashable {
    var id: String
    var nombre: String
    /// Cómo se consigue.
    var texto: String
    var icono: String
    var actual: Int
    var meta: Int
    /// Lo que suma al puntaje de logros al completarlo.
    var puntos: Int

    /// De 0 a 1, para el anillo.
    var progreso: Double { min(1.0, Double(max(0, actual)) / Double(meta)) }
    var completo: Bool { actual >= meta }
    /// "3/10", o "Listo" si ya está.
    var cuenta: String { completo ? "Listo" : "\(actual)/\(meta)" }
}

enum Logros {
    /// Todos los logros, calculados con lo que ya se sabe del jugador.
    static func calcular(_ e: Estadisticas, amigos: Int, puntosFaltas: Int, traidos: Int = 0) -> [Logro] {
        // Palabra de honor: cuenta partidos solo mientras no tenga faltas vigentes.
        let cumplidos = puntosFaltas == 0 ? e.jugados : 0
        return [
            Logro(id: "debut", nombre: "Debut", texto: "Jugá tu primer partido.", icono: "play.fill", actual: e.jugados, meta: 1, puntos: 10),
            Logro(id: "organizador", nombre: "Organizador", texto: "Organizá tu primer partido.", icono: "plus.circle.fill", actual: e.organizados, meta: 1, puntos: 10),
            Logro(id: "figura", nombre: "Figura", texto: "Que te voten figura de un partido.", icono: "star.fill", actual: e.votosFigura, meta: 1, puntos: 15),
            Logro(id: "barra", nombre: "La barra", texto: "Sumá 5 amigos.", icono: "person.2.fill", actual: amigos, meta: 5, puntos: 15),
            Logro(id: "racha", nombre: "En racha", texto: "Jugá 4 semanas seguidas.", icono: "calendar", actual: e.mejorRacha, meta: 4, puntos: 40),
            Logro(id: "puntual", nombre: "Puntual", texto: "Hacé check-in en la cancha en 5 partidos.", icono: "location.fill", actual: e.llegadas, meta: 5, puntos: 25),
            Logro(id: "embajador", nombre: "Embajador", texto: "Que 3 amigos nuevos entren a One con tu link.", icono: "person.2.fill", actual: traidos, meta: 3, puntos: 50),
            Logro(id: "habitue", nombre: "Habitué", texto: "Jugá 10 partidos.", icono: "calendar", actual: e.jugados, meta: 10, puntos: 25),
            Logro(id: "todoterreno", nombre: "Todoterreno", texto: "Jugá en 3 puestos distintos.", icono: "mappin.circle.fill", actual: e.puestosDistintos, meta: 3, puntos: 25),
            Logro(id: "canchas", nombre: "Todas las canchas", texto: "Jugá fútbol 5, 7 y 11.", icono: "map.fill", actual: e.formatosDistintos, meta: 3, puntos: 25),
            Logro(id: "noche", nombre: "Noctámbulo", texto: "Jugá 5 partidos a las 22 o más tarde.", icono: "moon.stars.fill", actual: e.nocturnos, meta: 5, puntos: 25),
            Logro(id: "palabra", nombre: "Palabra de honor", texto: "Jugá 10 partidos sin faltas en los últimos 60 días.", icono: "checkmark.circle.fill", actual: cumplidos, meta: 10, puntos: 50),
            Logro(id: "capitan", nombre: "Capitán", texto: "Organizá 10 partidos.", icono: "person.fill", actual: e.organizados, meta: 10, puntos: 50),
            Logro(id: "crack", nombre: "Crack", texto: "Que te voten figura 10 veces.", icono: Icono.trofeo, actual: e.votosFigura, meta: 10, puntos: 50),
            Logro(id: "leyenda", nombre: "Leyenda del barrio", texto: "Jugá 50 partidos.", icono: "house.fill", actual: e.jugados, meta: 50, puntos: 100),
        ]
    }

    /// Puntaje de los logros completos.
    static func puntaje(_ lista: [Logro]) -> Int {
        lista.filter { $0.completo }.reduce(0) { $0 + $1.puntos }
    }

    /// Los que faltan, del más avanzado al menos: lo próximo que puede conseguir.
    static func proximos(_ lista: [Logro]) -> [Logro] {
        lista.filter { !$0.completo }.sorted { $0.progreso > $1.progreso }
    }

    /// Parte la lista en filas de n, para dibujarla en grilla sin LazyVGrid (que en Android no deja deslizar).
    static func enFilas(_ lista: [Logro], de n: Int) -> [[Logro]] {
        var filas: [[Logro]] = []
        var fila: [Logro] = []
        for logro in lista {
            fila.append(logro)
            if fila.count == n {
                filas.append(fila)
                fila = []
            }
        }
        if !fila.isEmpty { filas.append(fila) }
        return filas
    }

    /// Completos que todavía no se festejaron.
    static func nuevos(_ lista: [Logro], vistos: Set<String>) -> [Logro] {
        lista.filter { $0.completo && !vistos.contains($0.id) }
    }
}
