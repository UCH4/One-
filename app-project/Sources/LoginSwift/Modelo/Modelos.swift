import Foundation

/// Parte de la cancha. Sirve para encontrar el puesto parecido en otro formato.
enum Linea: String, CaseIterable, Identifiable, Hashable {
    // Un enum es una lista cerrada de opciones. El texto de la derecha es su rawValue.
    case arco = "Arquero"
    case defensa = "Defensa"
    case medio = "Mediocampo"
    case ataque = "Ataque"

    // Identifiable pide un id, para que las listas distingan cada elemento.
    var id: String { rawValue }
}

/// Todos los puestos. Cada formato usa los suyos: ver `Formato.posiciones`.
enum Posicion: String, CaseIterable, Codable, Identifiable, Hashable {
    // Codable (arriba) permite guardarlo como texto y volver a leerlo.
    case arquero
    // Defensa.
    case cierre, defensor, central, lateral, lateralDerecho, lateralIzquierdo
    // Mediocampo.
    case ala, mediocampista, volante, volanteCentral, volanteDerecho, volanteIzquierdo, enganche
    // Ataque.
    case pivot, delantero, extremoDerecho, extremoIzquierdo

    var id: String { rawValue }

    // Nombre para mostrar. Se calcula cada vez que se pide, no se guarda.
    var nombre: String {
        // switch elige un camino según el valor y obliga a cubrir todos los casos.
        switch self {
        case .arquero: return "Arquero"
        case .cierre: return "Cierre"
        case .defensor: return "Defensor"
        case .central: return "Defensor central"
        case .lateral: return "Lateral"
        case .lateralDerecho: return "Lateral derecho"
        case .lateralIzquierdo: return "Lateral izquierdo"
        case .ala: return "Ala"
        case .mediocampista: return "Mediocampista"
        case .volante: return "Volante por afuera"
        case .volanteCentral: return "Volante central"
        case .volanteDerecho: return "Volante derecho"
        case .volanteIzquierdo: return "Volante izquierdo"
        case .enganche: return "Enganche"
        case .pivot: return "Pivot"
        case .delantero: return "Delantero"
        case .extremoDerecho: return "Extremo derecho"
        case .extremoIzquierdo: return "Extremo izquierdo"
        }
    }

    /// Para los botones de la cancha, donde no entra el nombre completo.
    var corto: String {
        switch self {
        case .central: return "Central"
        case .lateralDerecho: return "Lat. der."
        case .lateralIzquierdo: return "Lat. izq."
        case .mediocampista: return "Medio"
        case .volante: return "Volante"
        case .volanteCentral: return "Vol. central"
        case .volanteDerecho: return "Vol. der."
        case .volanteIzquierdo: return "Vol. izq."
        case .extremoDerecho: return "Ext. der."
        case .extremoIzquierdo: return "Ext. izq."
        // default junta todo lo que no se nombró arriba: usa el nombre completo.
        default: return nombre
        }
    }

    // A qué parte de la cancha pertenece cada puesto.
    var linea: Linea {
        switch self {
        case .arquero: return .arco
        case .cierre, .defensor, .central, .lateral, .lateralDerecho, .lateralIzquierdo: return .defensa
        case .ala, .mediocampista, .volante, .volanteCentral, .volanteDerecho, .volanteIzquierdo, .enganche: return .medio
        case .pivot, .delantero, .extremoDerecho, .extremoIzquierdo: return .ataque
        }
    }

    /// En qué formatos existe este puesto: "Fútbol 7 y 11".
    var formatos: String {
        let numeros = Formato.allCases.filter { $0.posiciones.contains(self) }.map { "\($0.rawValue)" }
        // Con uno solo no hay nada que unir.
        guard numeros.count > 1, let ultimo = numeros.last else { return "Fútbol \(numeros.first ?? "")" }
        // dropLast son todos menos el último.
        return "Fútbol \(numeros.dropLast().joined(separator: ", ")) y \(ultimo)"
    }

    /// Puestos que existen en ese formato y coinciden con el texto. Sin texto, todos.
    static func buscar(_ texto: String, en formato: Formato?) -> [Posicion] {
        // Sin formato, busca entre los puestos que se usan en alguno.
        let opciones: [Posicion] = formato?.posiciones ?? Posicion.allCases.filter { puesto in
            Formato.allCases.contains(where: { $0.posiciones.contains(puesto) })
        }
        // Sin acentos ni mayúsculas, igual que las localidades.
        let pedido = Localidades.simple(texto)
        if pedido.isEmpty { return opciones }
        return opciones.filter { Localidades.simple($0.nombre).contains(pedido) }
    }
}

// Los tres tipos de partido. El número es la cantidad de jugadores por equipo.
enum Formato: Int, CaseIterable, Codable, Identifiable, Hashable {
    case cinco = 5
    case siete = 7
    case once = 11

    var id: Int { rawValue }
    // \(...) mete un valor adentro de un texto: "Fútbol 5".
    var nombre: String { "Fútbol \(rawValue)" }
    // Jugadores en total, contando los dos equipos.
    var jugadores: Int { rawValue * 2 }

    /// Un equipo completo: cuántos de cada puesto.
    var alineacion: [Posicion: Int] {
        switch self {
        case .cinco: return [.arquero: 1, .cierre: 1, .ala: 2, .pivot: 1]
        case .siete: return [.arquero: 1, .central: 1, .lateral: 2, .mediocampista: 1, .volante: 1, .delantero: 1]
        case .once: return [.arquero: 1, .central: 2, .lateralDerecho: 1, .lateralIzquierdo: 1, .volanteCentral: 1, .volanteDerecho: 1, .volanteIzquierdo: 1, .enganche: 1, .delantero: 2]
        }
    }

    /// Lo que falta para completar: los dos equipos (o uno, en un vs), menos el puesto de quien organiza.
    func faltan(equipos: Int, sinContar puesto: Posicion?) -> [Posicion: Int] {
        var lista: [Posicion: Int] = [:]
        for (posicion, cantidad) in alineacion { lista[posicion] = cantidad * equipos }
        if let puesto, let actual = lista[puesto] { lista[puesto] = max(0, actual - 1) }
        return lista
    }

    /// El primero de cada línea es el más común: se usa para pasar los perfiles viejos.
    var posiciones: [Posicion] {
        switch self {
        case .cinco: return [.arquero, .cierre, .ala, .pivot]
        case .siete: return [.arquero, .central, .lateral, .mediocampista, .volante, .delantero]
        case .once: return [.arquero, .central, .lateralDerecho, .lateralIzquierdo, .volanteCentral, .volanteDerecho, .volanteIzquierdo, .enganche, .delantero, .extremoDerecho, .extremoIzquierdo]
        }
    }
}

// Un struct agrupa datos. Este es un punto del mapa.
struct Coordenada: Codable, Hashable {
    var latitud: Double
    var longitud: Double

    /// Punto de partida hasta que la persona elige su zona: el Obelisco.
    static let inicial = Coordenada(latitud: -34.6037, longitud: -58.3816)

    /// Corrida hasta medio kilómetro: los demás ven tu perfil, no tu casa.
    var aproximada: Coordenada {
        // Deja solo dos decimales.
        Coordenada(latitud: (latitud * 100.0).rounded() / 100.0, longitud: (longitud * 100.0).rounded() / 100.0)
    }

    /// Distancia en kilómetros (haversine).
    func distancia(a otra: Coordenada) -> Double {
        // Para pasar de grados a radianes, que es lo que usan sin y cos.
        let rad = Double.pi / 180.0
        // Diferencia de latitud entre los dos puntos.
        let dLat = (otra.latitud - latitud) * rad
        // Diferencia de longitud.
        let dLon = (otra.longitud - longitud) * rad
        // Desde acá, la fórmula del haversine, que tiene en cuenta que la Tierra es redonda.
        let senoLat = sin(dLat / 2.0)
        let senoLon = sin(dLon / 2.0)
        let h = senoLat * senoLat + cos(latitud * rad) * cos(otra.latitud * rad) * senoLon * senoLon
        // 6371 es el radio de la Tierra en kilómetros.
        return 2.0 * 6371.0 * asin(min(1.0, sqrt(h)))
    }
}

/// Qué tan en serio se juega: así nadie cae en un partido que no es para él.
enum Nivel: String, CaseIterable, Codable, Identifiable, Hashable {
    case tranqui, intermedio, competitivo

    var id: String { rawValue }

    var nombre: String {
        switch self {
        case .tranqui: return "Tranqui"
        case .intermedio: return "Intermedio"
        case .competitivo: return "Competitivo"
        }
    }

    var explicacion: String {
        switch self {
        case .tranqui: return "Para pasarla bien, sin presión."
        case .intermedio: return "Se corre y se juega con ganas."
        case .competitivo: return "Se juega en serio, a ganar."
        }
    }
}

/// Quiénes pueden jugar.
enum TipoPartido: String, CaseIterable, Codable, Identifiable, Hashable {
    case abierto, femenino, mixto

    var id: String { rawValue }

    var nombre: String {
        switch self {
        case .abierto: return "Abierto"
        case .femenino: return "Femenino"
        case .mixto: return "Mixto"
        }
    }
}

/// Lugares que el organizador busca cubrir en una posición.
struct Cupo: Codable, Hashable {
    // Qué puesto se busca.
    var posicion: Posicion
    // Cuántos jugadores para ese puesto.
    var cantidad: Int
}

// Un partido publicado.
struct Partido: Identifiable, Codable, Hashable {
    // Código único del partido.
    var id: String
    // Fútbol 5, 7 u 11.
    var formato: Formato
    // Nombre de la cancha o dirección.
    var direccion: String
    // Barrio o localidad.
    var zona: String
    // Punto exacto en el mapa.
    var lugar: Coordenada
    // Día y hora.
    var fecha: Date
    // Quién lo organiza.
    var organizadorId: String
    var organizadorNombre: String
    // [Cupo] es una lista de cupos: los puestos que faltan.
    var cupos: [Cupo]
    /// Quién juega y de qué: id del jugador -> posición.
    var aceptados: [String: String] = [:]
    // Arranca en false: un partido nuevo no está cancelado.
    var cancelado: Bool = false
    /// Cuánto paga cada jugador, en pesos. 0 es "no dice".
    var precio: Int = 0
    /// Algo para avisar: "llevar remera blanca".
    var nota: String = ""
    /// De qué juega quien organiza ("" si no juega). Se guarda el nombre interno del puesto.
    var puestoOrganizador: String = ""
    /// Privado: solo lo ven y lo pueden pedir los amigos de quien organiza.
    var privado: Bool = false
    /// Partido "vs": id del partido del equipo rival ("" si es un partido común).
    var vsId: String = ""
    /// Nombre de este equipo en un partido vs.
    var equipo: String = ""

    /// Partido de un grupo fijo: solo lo ven sus integrantes ("" si no es de un grupo).
    var grupoId: String = ""
    /// Quiénes confirmaron que van ("¿Venís?").
    var confirmados: [String: Bool] = [:]
    /// Quiénes hicieron check-in en la cancha ("Llegué").
    var llegaron: [String: Bool] = [:]
    /// Quiénes ya pagaron: lo marca quien organiza.
    var pagaron: [String: Bool] = [:]
    /// Equipos parejos armados por quien organiza: id -> 0 o 1.
    var equipos: [String: Int] = [:]
    /// Amigos que ya juegan: su lugar queda guardado hasta que lo confirman con un toque (id -> puesto).
    var reservados: [String: String] = [:]
    /// Amigos invitados con prioridad: les llega el aviso, pero el lugar sigue abierto para cualquiera (id -> puesto).
    var invitados: [String: String] = [:]
    /// Qué tan en serio se juega y quiénes pueden jugar.
    var nivel: Nivel = .intermedio
    var tipo: TipoPartido = .abierto
    /// Alias, CBU o CVU para pagarle a quien organiza ("" si no dice).
    var alias: String = ""
    /// Gratis: nadie paga nada. Distinto de precio 0, que es "no dice".
    var gratis: Bool = false
    /// Lo que se paga, corto: "$3000 c/u", "Gratis" o "" si no dice.
    var textoPago: String { gratis ? "Gratis" : (precio > 0 ? "$\(precio) c/u" : "") }
    /// Alquiler de jugador, aparte de lo que paga cada uno: "Alquiler $3000" o "".
    var textoAlquiler: String { pagoJugador > 0 ? "Refuerzo $\(pagoJugador)" : "" }
    /// Si alguien se baja, el primero de la lista de espera entra solo (lo hace el servidor de avisos).
    var esperaAutomatica: Bool = false
    /// Partido fijo: cuando termina, el servidor de avisos arma solo el de la semana siguiente,
    /// con el lugar guardado para los que jugaron.
    var fijo: Bool = false
    /// Cuándo quien organiza pidió ayuda a los jugadores de la zona (segundos desde 1970; 0 si todavía no).
    /// Lo anota el servidor de avisos: la app solo lo lee.
    var urgente: Double = 0
    /// Reemplazo pago: lo que quien organiza le paga a cada jugador que venga a completar (0 es que no paga).
    /// One no toca la plata: se arreglan entre ellos, por alias, después del partido.
    var pagoJugador: Int = 0
    /// Quiénes pueden ver un partido privado o de grupo (amigos de quien organiza o los del grupo).
    /// Los abiertos no lo usan: los ve cualquiera.
    var visibles: [String] = []
    /// Partido fijo: cada cuántos días se arma el siguiente (3, 7, 14 o 30 = el mismo día del mes siguiente).
    var cadaDias: Int = 7
    /// Partido fijo: cuántos quedan contando este (0 es sin fin). Con 1, este es el último.
    var vecesFijo: Int = 0

    /// Opciones de repetición del partido fijo.
    static let intervalos: [Int] = [3, 7, 14, 30]
    static func nombreIntervalo(_ dias: Int) -> String {
        switch dias {
        case 3: return "Cada 3 días"
        case 14: return "Cada 2 semanas"
        case 30: return "Una vez por mes"
        default: return "Todas las semanas"
        }
    }
    /// "Todas las semanas, sin fin" o "Cada 3 días, 4 veces".
    var textoFijo: String {
        let cada = Partido.nombreIntervalo(cadaDias)
        return vecesFijo > 0 ? "\(cada), \(vecesFijo) \(vecesFijo == 1 ? "vez más" : "veces")" : "\(cada), sin fin"
    }

    var esVs: Bool { !vsId.isEmpty }

    /// "Intermedio" o "Tranqui · Femenino": el nivel y, si no es abierto, quiénes juegan.
    var etiqueta: String { tipo == .abierto ? nivel.nombre : "\(nivel.nombre) · \(tipo.nombre)" }

    /// Bajarse cuesta más cuanto más cerca del partido (ver TipoFalta):
    /// gratis hasta 24 h antes, "con aviso" hasta 12, "con poco aviso" hasta 4 y "tarde" hasta 2.
    static let horasGratis: Double = 24.0
    static let horasPocoAviso: Double = 12.0
    static let horasAviso: Double = 4.0
    /// Desde cuántas horas antes ya no se puede bajar.
    static let horasCierre: Double = 2.0
    /// Desde cuántas horas antes el organizador ya no puede sacar a nadie.
    static let horasSacar: Double = 3.0

    /// Horas que faltan para que empiece (negativo si ya empezó).
    func horasParaEmpezar(_ ahora: Date = Date()) -> Double {
        fecha.timeIntervalSince(ahora) / 3600.0
    }

    // condición ? a : b devuelve a si se cumple y b si no.
    var resumen: String { zona.isEmpty ? formato.nombre : "\(formato.nombre) en \(zona)" }
}

/// Alguien sin la app que se anotó desde el link del partido. Quien organiza lo acepta o no.
/// Lo escribe el servidor de avisos (ver servidor-avisos/src/web.js).
struct AnotadoWeb: Identifiable, Hashable {
    var id: String
    var partidoId: String
    var organizadorId: String
    var nombre: String
    var posicion: Posicion
    var fecha: Date
}

// En qué quedó un pedido para sumarse.
enum EstadoSolicitud: String, Codable, Hashable {
    case pendiente, aceptada, rechazada
}

// Pedido de un jugador para entrar a un partido.
struct Solicitud: Identifiable, Codable, Hashable {
    var id: String
    // A qué partido quiere entrar.
    var partidoId: String
    // Quién tiene que responder.
    var organizadorId: String
    // Quién lo pide.
    var jugadorId: String
    var jugadorNombre: String
    // De qué quiere jugar.
    var posicion: Posicion
    var estado: EstadoSolicitud
    /// Alquiler: viene a completar y quien organiza le paga lo ofrecido (pagoJugador del partido).
    var alquilado: Bool = false
    /// Alias del jugador para que quien organiza le pague el alquiler ("" si no lo cargó).
    var aliasCobro: String = ""
}

// Un mensaje del chat de un partido.
struct Mensaje: Identifiable, Codable, Hashable {
    var id: String
    var partidoId: String
    // Quién lo escribió.
    var autorId: String
    var autorNombre: String
    var texto: String
    var fecha: Date
    /// Reacciones: id de quien reaccionó -> emoji. Cada uno pone (o saca) solo la suya.
    var reacciones: [String: String]? = nil

    /// Las que se pueden poner. Las reglas de Firestore aceptan solo estas.
    static let emojis = ["👍", "❤️", "😂", "⚽", "🔥", "👏"]

    /// "👍 3  🔥 1", en el orden de la lista.
    var resumenReacciones: String {
        let todas = Array((reacciones ?? [:]).values)
        return Mensaje.emojis.compactMap { e in
            let n = todas.filter { $0 == e }.count
            return n == 0 ? nil : (n == 1 ? e : "\(e) \(n)")
        }.joined(separator: "  ")
    }
}

/// App que abre "Cómo llegar".
enum AppMapas: String, CaseIterable, Codable, Identifiable, Hashable {
    case sistema, google, waze

    var id: String { rawValue }

    var nombre: String {
        switch self {
        case .sistema:
            // #if SKIP: esto va solo en Android. Después de #else, solo en iPhone.
            #if SKIP
            return "La del teléfono"
            #else
            return "Apple Maps"
            #endif
        case .google: return "Google Maps"
        case .waze: return "Waze"
        }
    }

    // URL? con signo de pregunta es un opcional: puede haber un enlace o nada (nil).
    func enlace(a destino: Coordenada) -> URL? {
        // Arma "latitud,longitud", el formato que esperan las apps de mapas.
        let punto = "\(destino.latitud),\(destino.longitud)"
        switch self {
        case .sistema:
            #if SKIP
            // geo: abre la app de mapas que la persona usa en Android.
            return URL(string: "geo:\(punto)?q=\(punto)")
            #else
            return URL(string: "https://maps.apple.com/?daddr=\(punto)")
            #endif
        case .google:
            return URL(string: "https://www.google.com/maps/dir/?api=1&destination=\(punto)")
        case .waze:
            return URL(string: "https://waze.com/ul?ll=\(punto)&navigate=yes")
        }
    }
}

// Los datos del usuario.
struct Perfil: Codable, Hashable {
    var id: String
    var nombre: String
    /// De qué juega en cada formato: "5" -> "arquero". Si un formato no está, no lo juega.
    var puestos: [String: String]
    var zona: String
    // Centro desde donde se buscan partidos.
    var punto: Coordenada
    // Hasta cuántos kilómetros se considera "cerca".
    var radioKm: Int
    // App preferida para "Cómo llegar".
    var appMapas: AppMapas
    // Frase con la que se presenta.
    var presentacion: String = ""
    /// Código para que te agreguen de amigo. Lo ven todos.
    var codigo: String = ""
    /// Usuario único (@ucha1234): el apodo se puede repetir, esto no. Lo ven todos.
    var usuario: String = ""
    /// Se sumó durante la beta: lleva la insignia de tester fundador para siempre. Opcional por los datos guardados antes.
    var tester: Bool? = nil
    /// Amigos: id -> nombre. Opcional para poder leer los datos de prueba guardados antes de que existiera.
    /// Amigos y bloqueados se guardan aparte, en un documento que solo lee su dueño.
    var amigos: [String: String]? = nil
    /// A quién bloqueó: id -> nombre, para poder mostrar la lista y desbloquear.
    var bloqueados: [String: String]? = nil

    // Posicion? porque puede no haber elegido puesto en ese formato.
    func puesto(_ formato: Formato) -> Posicion? { Puestos.leer(puestos, formato) }
}

// Funciones para leer y cambiar los puestos. El enum sin casos sirve solo para agruparlas.
enum Puestos {
    // [String: String] es un diccionario: a cada clave le corresponde un valor.
    static func leer(_ puestos: [String: String], _ formato: Formato) -> Posicion? {
        // guard: si no se cumple, sale de la función. Acá, si no hay puesto guardado, devuelve nil.
        guard let guardado = puestos["\(formato.rawValue)"] else { return nil }
        // Convierte el texto guardado en una Posicion.
        return Posicion(rawValue: guardado)
    }

    /// Tocar el puesto ya elegido lo saca.
    static func tocar(_ puestos: [String: String], _ formato: Formato, _ posicion: Posicion) -> [String: String] {
        // Copia para modificar: lo que recibe una función no se puede cambiar.
        var nuevos = puestos
        let clave = "\(formato.rawValue)"
        // Si ya estaba elegido lo borra (nil), y si no lo guarda.
        if nuevos[clave] == posicion.rawValue { nuevos[clave] = nil } else { nuevos[clave] = posicion.rawValue }
        return nuevos
    }

    /// Los perfiles viejos tenían un solo puesto para todo.
    static func desde(_ posicion: Posicion) -> [String: String] {
        var puestos: [String: String] = [:]
        // Repite para cada formato.
        for formato in Formato.allCases {
            // Busca el primer puesto de la misma parte de la cancha. $0 es cada puesto que revisa.
            if let igual = formato.posiciones.first(where: { $0.linea == posicion.linea }) {
                puestos["\(formato.rawValue)"] = igual.rawValue
            }
        }
        return puestos
    }
}

/// Perfil público de otro jugador.
struct Jugador: Identifiable, Codable, Hashable {
    var id: String
    var nombre: String
    var puestos: [String: String]
    var zona: String
    var presentacion: String
    var tester: Bool? = nil
    var usuario: String = ""

    func puesto(_ formato: Formato) -> Posicion? { Puestos.leer(puestos, formato) }
}

/// Usuario único: de 3 a 20 letras minúsculas, números, punto o guion bajo.
enum Usuario {
    static let letras = Set("abcdefghijklmnopqrstuvwxyz0123456789._")

    /// Deja solo lo que se puede usar: sin tildes, en minúscula.
    static func limpiar(_ texto: String) -> String {
        let base = texto.lowercased()
            .replacingOccurrences(of: "á", with: "a").replacingOccurrences(of: "é", with: "e")
            .replacingOccurrences(of: "í", with: "i").replacingOccurrences(of: "ó", with: "o")
            .replacingOccurrences(of: "ú", with: "u").replacingOccurrences(of: "ü", with: "u")
            .replacingOccurrences(of: "ñ", with: "n").replacingOccurrences(of: " ", with: "")
        return String(String(base.filter { letras.contains($0) }).prefix(20))
    }

    static func valido(_ usuario: String) -> Bool {
        usuario.count >= 3 && usuario.count <= 20 && usuario.filter { letras.contains($0) }.count == usuario.count
    }

    /// Una propuesta a partir del nombre: "Ucha" -> "ucha4821".
    static func propuesta(_ nombre: String) -> String {
        var base = String(limpiar(nombre).prefix(14))
        if base.count < 3 { base = "jugador" }
        return base + String(Int.random(in: 1000...9999))
    }

    /// Palabras que nadie puede usar, para que no se hagan pasar por la app.
    static func reservado(_ usuario: String) -> Bool {
        ["one", "onefutbol", "soporte", "admin", "uchalabs", "moderador", "oficial"].contains(where: { usuario.hasPrefix($0) && usuario.count <= $0.count + 2 })
    }
}

/// Testers fundadores: todo el que use la app mientras dure la beta.
enum Tester {
    /// Al salir en las tiendas, pasa a false: los que entren después ya no reciben la insignia.
    static let betaAbierta: Bool = true
}

/// Todo lo que la app guarda.
struct Datos: Codable {
    var perfil: Perfil
    var partidos: [Partido]
    var solicitudes: [Solicitud]
    var mensajes: [Mensaje]
    var jugadores: [Jugador]
}

// Opciones del filtro de día. El texto es lo que se muestra.
enum FiltroDia: String, CaseIterable, Identifiable, Hashable {
    case cualquiera = "Cualquier día"
    case hoy = "Hoy"
    case manana = "Mañana"
    case semana = "Próximos 7 días"

    var id: String { rawValue }
}

// Opciones del filtro de horario.
enum FiltroFranja: String, CaseIterable, Identifiable, Hashable {
    case cualquiera = "Cualquier hora"
    case manana = "Antes de las 13"
    case tarde = "De 13 a 19"
    case noche = "Después de las 19"

    var id: String { rawValue }
}

// Filtros elegidos en el mapa. nil significa "sin filtro".
struct Filtros: Hashable {
    /// Dónde mirar. nil es la zona del perfil.
    var lugar: Lugar? = nil
    var formato: Formato? = nil
    var posicion: Posicion? = nil
    /// Solo partidos donde falta alguien en mi puesto.
    var paraMi: Bool = false
    var dia: FiltroDia = .cualquiera
    var franja: FiltroFranja = .cualquiera
    /// Solo partidos de este nivel o de este tipo.
    var nivel: Nivel? = nil
    var tipo: TipoPartido? = nil
    /// Solo partidos que arma un amigo, o donde ya juega alguno.
    var amigos: FiltroAmigos? = nil
    /// Solo partidos que pagan por jugar (alquiler de jugador).
    var alquiler: Bool = false
}

/// Una cancha que paga por aparecer primera en su zona. Se cargan a mano desde la consola de Firebase.
struct Patrocinio: Identifiable, Hashable {
    var id: String
    var nombre: String
    /// Frase corta: "2x1 los martes", "Reservá por WhatsApp".
    var texto: String
    var direccion: String
    var lugar: Coordenada
    /// Hasta cuántos km de la cancha se muestra.
    var alcanceKm: Double
    /// WhatsApp (https://wa.me/...) o la web de la cancha. Solo https.
    var enlace: String
    /// Hasta cuándo está pago.
    var hasta: Date
}

/// Filtro de amigos del mapa.
enum FiltroAmigos: String, CaseIterable, Identifiable, Hashable {
    case cualquiera = "Con amigos"
    case organiza = "Lo arma un amigo"
    case juega = "Juega un amigo"

    var id: String { rawValue }
}

// Pasa fechas a texto.
enum Fechas {
    // static: la función es del tipo, se usa como Fechas.hora(...).
    // HH:mm es hora de 24 con minutos, como 21:30.
    static func hora(_ fecha: Date) -> String { formatear(fecha, "HH:mm") }

    static func dia(_ fecha: Date) -> String {
        // Calendar sabe de días, meses y husos horarios.
        let calendario = Calendar.current
        let hoy = Date()
        if calendario.isDate(fecha, inSameDayAs: hoy) { return "Hoy" }
        // Suma un día a hoy y compara.
        if let manana = calendario.date(byAdding: .day, value: 1, to: hoy), calendario.isDate(fecha, inSameDayAs: manana) { return "Mañana" }
        // EEE d/M da algo como "Vie 25/12".
        return formatear(fecha, "EEE d/M").capitalized
    }

    private static func formatear(_ fecha: Date, _ formato: String) -> String {
        // DateFormatter convierte una fecha en texto.
        let f = DateFormatter()
        // Español de Argentina, para los nombres de los días.
        f.locale = Locale(identifier: "es_AR")
        f.dateFormat = formato
        return f.string(from: fecha)
    }
}
