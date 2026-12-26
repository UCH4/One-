import Foundation

/// Dónde se guardan los datos de prueba. Con cuenta se usa `Nube`.
protocol Almacen {
    // Un protocol es un contrato: dice qué hay que saber hacer, pero no cómo.
    // Devuelve los datos guardados, o nil si no hay.
    func cargar() -> Datos?
    func guardar(_ datos: Datos)
}

// Cumple el contrato guardando en un archivo del teléfono.
final class AlmacenLocal: Almacen {
    // private: solo se usa adentro de esta clase.
    private let archivo: URL

    init(nombre: String = "one-datos.json") {
        // Ubicación del archivo en la carpeta de documentos de la app.
        archivo = URL.documentsDirectory.appendingPathComponent(nombre)
    }

    func cargar() -> Datos? {
        // try? intenta, y si falla devuelve nil en vez de un error.
        guard let data = try? Data(contentsOf: archivo) else { return nil }
        // do / catch: prueba algo que puede fallar y, si falla, sigue en catch.
        do {
            // Convierte el JSON del archivo en un objeto Datos.
            return try JSONDecoder().decode(Datos.self, from: data)
        } catch {
            logger.error("No se pudieron leer los datos guardados: \(error)")
            return nil
        }
    }

    func guardar(_ datos: Datos) {
        do {
            // Lo inverso: pasa los datos a JSON y los escribe.
            try JSONEncoder().encode(datos).write(to: archivo)
        } catch {
            logger.error("No se pudieron guardar los datos: \(error)")
        }
    }
}

/// Sin disco, para tests.
final class AlmacenEnMemoria: Almacen {
    // Los datos viven en una variable y se pierden al cerrar.
    var datos: Datos?

    init(datos: Datos? = nil) {
        self.datos = datos
    }

    func cargar() -> Datos? { datos }
    func guardar(_ datos: Datos) { self.datos = datos }
}

// Partidos inventados para usar la app sin cuenta.
enum DatosDePrueba {
    // Si no se pasa una fecha, usa la de este momento.
    static func crear(ahora: Date = Date()) -> Datos {
        // Perfil de ejemplo.
        let yo = Perfil(id: "yo", nombre: "Tu nombre", puestos: ["5": "ala", "11": "delantero"], zona: "Palermo", punto: Coordenada(latitud: -34.5795, longitud: -58.4265), radioKm: 5, appMapas: .sistema)

        // Función adentro de otra: arma una fecha a tantos días de hoy y a cierta hora.
        func en(_ dias: Int, _ hora: Int, _ minuto: Int) -> Date {
            let calendario = Calendar.current
            // Arranca a la medianoche de hoy y suma los días. ?? da un valor de repuesto si hay nil.
            let dia = calendario.date(byAdding: .day, value: dias, to: calendario.startOfDay(for: ahora)) ?? ahora
            // Le suma la hora, pasada a minutos.
            return calendario.date(byAdding: .minute, value: hora * 60 + minuto, to: dia) ?? dia
        }

        // Partidos de ejemplo, con distintos formatos y zonas.
        let partidos: [Partido] = [
            Partido(id: "p1", formato: .cinco, direccion: "Cancha del Parque", zona: "Palermo", lugar: Coordenada(latitud: -34.5768, longitud: -58.4205), fecha: en(1, 21, 0), organizadorId: "tomas", organizadorNombre: "Tomás G.", cupos: [Cupo(posicion: .ala, cantidad: 1), Cupo(posicion: .arquero, cantidad: 1)], aceptados: ["yo": "ala"]),
            Partido(id: "p2", formato: .siete, direccion: "Club del Barrio", zona: "Villa Crespo", lugar: Coordenada(latitud: -34.5975, longitud: -58.4390), fecha: en(2, 20, 30), organizadorId: "lucia", organizadorNombre: "Lucía M.", cupos: [Cupo(posicion: .mediocampista, cantidad: 2), Cupo(posicion: .delantero, cantidad: 1)], gratis: true),
            Partido(id: "p3", formato: .cinco, direccion: "Canchas Pacífico", zona: "Palermo", lugar: Coordenada(latitud: -34.5822, longitud: -58.4312), fecha: en(1, 19, 30), organizadorId: "fede", organizadorNombre: "Fede S.", cupos: [Cupo(posicion: .arquero, cantidad: 1)], precio: 3000, alias: "fede.futbol.mp"),
            Partido(id: "p4", formato: .siete, direccion: "Predio Norte", zona: "Colegiales", lugar: Coordenada(latitud: -34.5742, longitud: -58.4470), fecha: en(1, 22, 0), organizadorId: "caro", organizadorNombre: "Caro P.", cupos: [Cupo(posicion: .central, cantidad: 2), Cupo(posicion: .delantero, cantidad: 1)]),
            Partido(id: "p5", formato: .once, direccion: "Campo Grande", zona: "Núñez", lugar: Coordenada(latitud: -34.5470, longitud: -58.4580), fecha: en(5, 10, 0), organizadorId: "marcos", organizadorNombre: "Marcos L.", cupos: [Cupo(posicion: .volanteCentral, cantidad: 2), Cupo(posicion: .lateralDerecho, cantidad: 1)]),
            Partido(id: "p6", formato: .cinco, direccion: "Fútbol Centenario", zona: "Caballito", lugar: Coordenada(latitud: -34.6075, longitud: -58.4345), fecha: en(3, 18, 0), organizadorId: "nacho", organizadorNombre: "Nacho R.", cupos: [Cupo(posicion: .pivot, cantidad: 1)]),
            Partido(id: "p7", formato: .cinco, direccion: "La Canchita", zona: "Palermo", lugar: Coordenada(latitud: -34.5850, longitud: -58.4220), fecha: en(3, 21, 0), organizadorId: "yo", organizadorNombre: "Vos", cupos: [Cupo(posicion: .arquero, cantidad: 1), Cupo(posicion: .cierre, cantidad: 1)])
        ]
        // Pedidos de ejemplo: aceptados y pendientes, míos y de otros.
        let solicitudes: [Solicitud] = [
            Solicitud(id: "s1", partidoId: "p1", organizadorId: "tomas", jugadorId: "yo", jugadorNombre: "Vos", posicion: .ala, estado: .aceptada),
            Solicitud(id: "s2", partidoId: "p2", organizadorId: "lucia", jugadorId: "yo", jugadorNombre: "Vos", posicion: .mediocampista, estado: .pendiente),
            Solicitud(id: "s3", partidoId: "p7", organizadorId: "yo", jugadorId: "bruno", jugadorNombre: "Bruno D.", posicion: .arquero, estado: .pendiente),
            Solicitud(id: "s4", partidoId: "p7", organizadorId: "yo", jugadorId: "sofi", jugadorNombre: "Sofi A.", posicion: .cierre, estado: .pendiente)
        ]
        // Un mensaje de ejemplo.
        let mensajes: [Mensaje] = [
            Mensaje(id: "m1", partidoId: "p1", autorId: "tomas", autorNombre: "Tomás G.", texto: "¡Bienvenido! Nos juntamos 15 minutos antes en la puerta.", fecha: ahora)
        ]
        // Los perfiles de quienes pidieron sumarse.
        let jugadores: [Jugador] = [
            Jugador(id: "bruno", nombre: "Bruno D.", puestos: ["5": "arquero", "11": "delantero"], zona: "Palermo", presentacion: "Atajo desde chico. Llevo guantes y llego puntual."),
            Jugador(id: "sofi", nombre: "Sofi A.", puestos: ["5": "ala"], zona: "Recoleta", presentacion: "Juego de medio, pero me adapto a la defensa.")
        ]
        // Junta todo y lo devuelve.
        return Datos(perfil: yo, partidos: partidos, solicitudes: solicitudes, mensajes: mensajes, jugadores: jugadores)
    }

    /// Datos para grabar publicidades en el simulador (se abre con el argumento -demo, solo en Debug).
    /// Suma un partido de hoy que busca un refuerzo pago y le pone nombre al perfil.
    static func publicidad(ahora: Date = Date()) -> Datos {
        var datos = crear(ahora: ahora)
        datos.perfil.nombre = "Juan"
        // A la hora en punto, dentro de unas 3 horas (el refuerzo pago solo se ofrece en las últimas 24 h).
        let enTresHoras = Calendar.current.dateInterval(of: .hour, for: ahora.addingTimeInterval(3 * 3600))?.start ?? ahora.addingTimeInterval(3 * 3600)
        datos.partidos.insert(Partido(id: "p8", formato: .cinco, direccion: "Complejo Belgrano", zona: "Belgrano", lugar: Coordenada(latitud: -34.5620, longitud: -58.4560), fecha: enTresHoras, organizadorId: "martin", organizadorNombre: "Martín V.", cupos: [Cupo(posicion: .pivot, cantidad: 1)], precio: 4500, pagoJugador: 3000), at: 0)
        // Uno que ya se jugó hace un rato, para mostrar la calificación.
        datos.partidos.append(Partido(id: "p9", formato: .cinco, direccion: "Canchas Pacífico", zona: "Palermo", lugar: Coordenada(latitud: -34.5822, longitud: -58.4312), fecha: ahora.addingTimeInterval(-2 * 3600), organizadorId: "martin", organizadorNombre: "Martín V.", cupos: [Cupo(posicion: .arquero, cantidad: 1), Cupo(posicion: .ala, cantidad: 1)], aceptados: ["yo": "ala", "martin": "pivot", "bruno": "arquero", "sofi": "cierre"]))
        // Un vs de ayer que perdimos 2 a 3: para la publicidad de la revancha.
        let ayer = Calendar.current.dateInterval(of: .hour, for: ahora.addingTimeInterval(-26 * 3600))?.start ?? ahora.addingTimeInterval(-26 * 3600)
        var mio = Partido(id: "rv1", formato: .cinco, direccion: "Canchas Pacífico", zona: "Palermo", lugar: Coordenada(latitud: -34.5822, longitud: -58.4312), fecha: ayer, organizadorId: "yo", organizadorNombre: "Juan", cupos: [Cupo(posicion: .arquero, cantidad: 1), Cupo(posicion: .cierre, cantidad: 1), Cupo(posicion: .ala, cantidad: 2)], aceptados: ["bruno": "arquero", "sofi": "cierre", "nico": "ala", "lucia": "ala"])
        mio.puestoOrganizador = "pivot"
        mio.vsId = "rv2"
        mio.equipo = "Los Pibes"
        mio.grupoId = "g-pibes"
        var rival = Partido(id: "rv2", formato: .cinco, direccion: "Canchas Pacífico", zona: "Palermo", lugar: Coordenada(latitud: -34.5822, longitud: -58.4312), fecha: ayer, organizadorId: "martin", organizadorNombre: "Martín V.", cupos: [Cupo(posicion: .arquero, cantidad: 1), Cupo(posicion: .ala, cantidad: 3)], aceptados: ["t1": "arquero", "t2": "ala", "t3": "ala", "t4": "ala"])
        rival.puestoOrganizador = "pivot"
        rival.vsId = "rv1"
        rival.equipo = "Atlético Martes"
        datos.partidos.append(mio)
        datos.partidos.append(rival)
        datos.jugadores += [
            Jugador(id: "nico", nombre: "Nico R.", puestos: ["5": "ala"], zona: "Palermo", presentacion: ""),
            Jugador(id: "lucia", nombre: "Lucía M.", puestos: ["5": "ala"], zona: "Palermo", presentacion: ""),
            Jugador(id: "t1", nombre: "Fede G.", puestos: ["5": "arquero"], zona: "Palermo", presentacion: ""),
            Jugador(id: "t2", nombre: "Tomi L.", puestos: ["5": "ala"], zona: "Palermo", presentacion: ""),
            Jugador(id: "t3", nombre: "Santi P.", puestos: ["5": "ala"], zona: "Palermo", presentacion: ""),
            Jugador(id: "t4", nombre: "Leo C.", puestos: ["5": "ala"], zona: "Palermo", presentacion: ""),
        ]
        datos.jugadores.append(Jugador(id: "martin", nombre: "Martín V.", puestos: ["5": "pivot"], zona: "Belgrano", presentacion: "Organizo todos los jueves."))
        return datos
    }
}
