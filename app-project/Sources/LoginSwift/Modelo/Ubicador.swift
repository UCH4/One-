import Foundation
// ! significa "no": esto va solo en iPhone.
#if !SKIP
// CoreLocation maneja el GPS.
import CoreLocation
// MapKit son los mapas de Apple.
import MapKit
#endif

/// Un punto del mapa con su nombre. Sale de una búsqueda, del GPS o de tocar el mapa.
struct Lugar: Identifiable, Codable, Hashable {
    // Nombre principal, como el de la cancha.
    var nombre: String
    // Segundo renglón, como la dirección.
    var detalle: String
    /// Barrio o localidad.
    var zona: String
    var punto: Coordenada
    /// Es un barrio o localidad entera, no un punto exacto.
    var esZona: Bool = false

    var id: String { "\(nombre)|\(punto.latitud),\(punto.longitud)" }
}

// Motivos por los que puede fallar la ubicación.
enum ProblemaUbicacion: Error {
    case sinPermiso, apagada, noDisponible

    // Explicación para mostrar en cada caso.
    var texto: String {
        switch self {
        case .sinPermiso: return "One no tiene permiso para ver tu ubicación. Podés darlo en los ajustes del teléfono, o buscar una dirección."
        case .apagada: return "La ubicación del teléfono está apagada. Prendela o buscá una dirección."
        case .noDisponible: return "No pudimos encontrar tu ubicación. Probá de nuevo o buscá una dirección."
        }
    }
}

/// Convierte texto, enlaces de mapas y GPS en lugares. iOS usa Apple Maps y Android el buscador del teléfono.
@MainActor enum Ubicador {
    /// `enviado` es true cuando la persona tocó buscar, y no mientras escribe.
    static func buscar(_ texto: String, cerca: Coordenada, enviado: Bool) async throws -> [Lugar] {
        // Saca espacios y saltos de línea de las puntas.
        let limpio = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        // Primero se fija si el texto ya trae coordenadas.
        if let punto = EnlaceMapa.punto(limpio) {
            return [await describir(punto, nombre: EnlaceMapa.nombre(limpio))]
        }
        // Después, si es un enlace de Google Maps.
        if let enlace = EnlaceMapa.enlace(limpio) {
            // Los enlaces cortos redirigen a uno largo, que tiene los datos.
            let final = try await abrirEnlace(enlace)
            if let punto = EnlaceMapa.punto(final) {
                return [await describir(punto, nombre: EnlaceMapa.nombre(final))]
            }
            // Sin coordenadas, busca por el nombre del lugar.
            guard let nombre = EnlaceMapa.nombre(final) else { return [] }
            return try await buscarTexto(nombre, cerca: cerca, enviado: true)
        }
        // Si no, es una búsqueda común.
        var lugares: [Lugar] = []
        for encontrado in try await buscarTexto(limpio, cerca: cerca, enviado: enviado) {
            var lugar = encontrado
            // Cambia el partido por la localidad ("Almirante Brown" -> "Adrogué").
            lugar.zona = Localidades.precisar(lugar.zona, en: lugar.punto)
            lugares.append(lugar)
        }
        return lugares
    }

    /// Le pone nombre a un punto. Si no hay conexión devuelve el punto sin nombre.
    static func describir(_ punto: Coordenada, nombre: String? = nil) async -> Lugar {
        // Pide la dirección del punto. Si no la consigue, arma un lugar sin nombre.
        var lugar = await describirPunto(punto) ?? Lugar(nombre: "", detalle: "", zona: "", punto: punto)
        // Conserva el punto original, no el de la dirección más cercana.
        lugar.punto = punto
        lugar.zona = Localidades.precisar(lugar.zona, en: punto)
        // Si vino un nombre, lo pone de título y la dirección pasa al segundo renglón.
        if let nombre {
            if !lugar.nombre.isEmpty { lugar.detalle = lugar.nombre }
            lugar.nombre = nombre
        }
        return lugar
    }

    /// Dónde está el teléfono, solo si ya compartió la ubicación antes: no pregunta nada.
    static func siCompartida() async -> Coordenada? {
        #if SKIP
        guard ubicacionCompartidaAndroid() else { return nil }
        return await ubicacionActualAndroid()
        #else
        let estado = CLLocationManager().authorizationStatus
        // Ya contestó que sí (en Mac, donde corren las pruebas, no existe "mientras se usa").
        guard estado != .notDetermined && estado != .denied && estado != .restricted else { return nil }
        return try? await Localizador().ubicar()
        #endif
    }

    /// Dónde está el teléfono ahora. Pide permiso la primera vez.
    static func actual() async throws -> Lugar {
        #if SKIP
        // Pide permiso. throw corta la función con un error.
        guard await PermisoUbicacion.pedir() else { throw ProblemaUbicacion.sinPermiso }
        // Revisa que la ubicación esté encendida.
        guard ubicacionPrendida() else { throw ProblemaUbicacion.apagada }
        // Lee la posición.
        guard let punto = await ubicacionActualAndroid() else { throw ProblemaUbicacion.noDisponible }
        return await describir(punto)
        #else
        // En iPhone, el permiso y la lectura los hace Localizador (al final de este archivo).
        return await describir(try await Localizador().ubicar())
        #endif
    }

    #if SKIP
    // En Android estas tres funciones llaman al código Kotlin de UbicacionAndroid.kt.
    private static func buscarTexto(_ texto: String, cerca: Coordenada, enviado: Bool) async throws -> [Lugar] {
        return try await buscarLugaresAndroid(texto, cerca, enviado)
    }

    private static func describirPunto(_ punto: Coordenada) async -> Lugar? {
        return await describirPuntoAndroid(punto)
    }

    private static func abrirEnlace(_ enlace: URL) async throws -> String {
        return try await abrirEnlaceAndroid(enlace.absoluteString)
    }
    #else
    // En iPhone, busca con Apple Maps.
    private static func buscarTexto(_ texto: String, cerca: Coordenada, enviado: Bool) async throws -> [Lugar] {
        let pedido = MKLocalSearch.Request()
        pedido.naturalLanguageQuery = texto
        // Da prioridad a lo que está cerca: una zona de 80 km.
        pedido.region = MKCoordinateRegion(center: cerca.clLocation, latitudinalMeters: 80000.0, longitudinalMeters: 80000.0)
        do {
            let respuesta = try await MKLocalSearch(request: pedido).start()
            // Toma los primeros 6 resultados.
            return respuesta.mapItems.prefix(6).map { lugar($0.placemark, nombre: $0.name) }
        } catch let error as MKError where error.code == .placemarkNotFound {
            // "No encontrado" no es un error: es una lista vacía.
            return []
        }
    }

    // Al revés: de un punto a una dirección.
    private static func describirPunto(_ punto: Coordenada) async -> Lugar? {
        let marcas = try? await CLGeocoder().reverseGeocodeLocation(CLLocation(latitude: punto.latitud, longitude: punto.longitud))
        return marcas?.first.map { lugar($0, nombre: nil) }
    }

    // Pasa un resultado de Apple a un Lugar.
    private static func lugar(_ marca: CLPlacemark, nombre: String?) -> Lugar {
        // Calle y altura. compactMap saca lo que falte y joined los une.
        let calle = [marca.thoroughfare, marca.subThoroughfare].compactMap { $0 }.joined(separator: " ")
        // Usa el dato más preciso que haya: barrio, localidad o provincia.
        let zona = marca.subLocality ?? marca.locality ?? marca.administrativeArea ?? ""
        // Título: el nombre, la calle o lo que haya.
        let titulo = nombre ?? (calle.isEmpty ? (marca.name ?? zona) : calle)
        var partes: [String] = []
        // Arma el detalle sin repetir palabras.
        for parte in [calle, zona, marca.locality ?? ""] where !parte.isEmpty && parte != titulo && !partes.contains(parte) {
            partes.append(parte)
        }
        let c = marca.location?.coordinate ?? CLLocationCoordinate2D(latitude: 0.0, longitude: 0.0)
        return Lugar(nombre: titulo, detalle: partes.joined(separator: ", "), zona: zona, punto: Coordenada(latitud: c.latitude, longitud: c.longitude))
    }

    // Abre el enlace y devuelve la dirección final.
    private static func abrirEnlace(_ enlace: URL) async throws -> String {
        let (_, respuesta) = try await URLSession.shared.data(from: enlace)
        return respuesta.url?.absoluteString ?? ""
    }
    #endif
}

/// Saca el punto de lo que se copia de Google Maps: un enlace o un par de coordenadas.
enum EnlaceMapa {
    /// Enlace de Google Maps adentro de un texto compartido, o nil.
    static func enlace(_ texto: String) -> URL? {
        // Separa el texto en palabras y mira solo las que son enlaces.
        for parte in texto.replacingOccurrences(of: "\n", with: " ").components(separatedBy: " ") where parte.hasPrefix("https://") {
            // host es el sitio. continue pasa a la palabra siguiente.
            guard let url = URL(string: parte), let host = url.host else { continue }
            // Solo abre sitios de Google, por seguridad.
            if host == "maps.app.goo.gl" || host == "goo.gl" || host == "maps.google.com" || host == "www.google.com" || host == "google.com" || host == "www.google.com.ar" {
                return url
            }
        }
        return nil
    }

    // Saca las coordenadas de un texto, si las tiene.
    static func punto(_ texto: String) -> Coordenada? {
        // %2C es una coma escrita para direcciones web.
        let limpio = texto.replacingOccurrences(of: "%2C", with: ",").replacingOccurrences(of: "%2c", with: ",")
        // "!3d…!4d…" es la cancha; "@…" es apenas el centro de la pantalla, por eso va después.
        if let punto = par(limpio, despuesDe: "!3d", separador: "!4d") { return punto }
        if limpio.contains("https://") {
            // Otros lugares del enlace donde pueden estar las coordenadas.
            for marca in ["?q=", "&q=", "query=", "destination=", "?ll=", "&ll=", "/search/", "/@"] {
                if let punto = par(limpio, despuesDe: marca, separador: ",") { return punto }
            }
            return nil
        }
        // Si no es un enlace, prueba con "latitud, longitud" escrito a mano.
        let partes = limpio.components(separatedBy: ",")
        guard partes.count == 2 else { return nil }
        let a = partes[0].trimmingCharacters(in: .whitespaces)
        let b = partes[1].trimmingCharacters(in: .whitespaces)
        // Exige el punto decimal, para no confundir una dirección con coordenadas.
        guard a.contains("."), b.contains("."), let latitud = Double(a), let longitud = Double(b) else { return nil }
        return valida(latitud, longitud)
    }

    /// Nombre del lugar que viene en un enlace de Google Maps, si lo trae.
    static func nombre(_ texto: String) -> String? {
        for marca in ["/place/", "?q=", "&q="] {
            // Corta el texto donde aparece la marca.
            let partes = texto.components(separatedBy: marca)
            guard partes.count > 1 else { continue }
            // Lo que viene después de la marca.
            var crudo = partes[1]
            // Termina en el primero de estos signos.
            for corte in ["/", "&", "?"] { crudo = crudo.components(separatedBy: corte)[0] }
            // En los enlaces, los espacios vienen como + o %20.
            let nombre = (crudo.replacingOccurrences(of: "+", with: " ").removingPercentEncoding ?? "").trimmingCharacters(in: .whitespaces)
            if !nombre.isEmpty && punto(nombre) == nil { return nombre }
        }
        return nil
    }

    // Busca dos números después de una marca.
    private static func par(_ texto: String, despuesDe marca: String, separador: String) -> Coordenada? {
        let partes = texto.components(separatedBy: marca)
        guard partes.count > 1 else { return nil }
        // Usa la última aparición, que es la del lugar elegido.
        let numeros = partes[partes.count - 1].components(separatedBy: separador)
        guard numeros.count > 1, let latitud = numero(numeros[0]), let longitud = numero(numeros[1]) else { return nil }
        return valida(latitud, longitud)
    }

    /// Lee el número con que empieza el texto.
    private static func numero(_ texto: String) -> Double? {
        // Junta letra por letra mientras sean de un número.
        var cifras = ""
        for letra in texto.replacingOccurrences(of: "+", with: "") {
            // break corta la repetición.
            if !"-.0123456789".contains(letra) { break }
            cifras += String(letra)
        }
        return Double(cifras)
    }

    // Controla que el punto exista: la latitud llega a 90 y la longitud a 180.
    private static func valida(_ latitud: Double, _ longitud: Double) -> Coordenada? {
        guard latitud >= -90.0, latitud <= 90.0, longitud >= -180.0, longitud <= 180.0 else { return nil }
        return Coordenada(latitud: latitud, longitud: longitud)
    }
}

#if !SKIP
/// Pide el permiso y una única lectura del GPS.
@MainActor private final class Localizador: NSObject, @preconcurrency CLLocationManagerDelegate {
    // El GPS del iPhone.
    private let gps = CLLocationManager()
    // Guarda a quién hay que responderle cuando llegue la posición.
    private var espera: CheckedContinuation<Coordenada, Error>?

    func ubicar() async throws -> Coordenada {
        // El GPS responde por funciones sueltas. Esto permite esperarlo con await.
        try await withCheckedThrowingContinuation { continuacion in
            espera = continuacion
            // Precisión de unos 10 metros.
            gps.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
            // Al asignar el delegado, iOS avisa enseguida el estado del permiso.
            gps.delegate = self
        }
    }

    // iOS la llama cuando cambia el permiso.
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        // Todavía no se preguntó: muestra el cartel.
        case .notDetermined: manager.requestWhenInUseAuthorization()
        // Dijo que no.
        case .denied, .restricted: terminar(.failure(ProblemaUbicacion.sinPermiso))
        // Con permiso, pide la posición una vez.
        default: manager.requestLocation()
        }
    }

    // iOS la llama cuando ya sabe dónde está.
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let c = locations.last?.coordinate else { return }
        terminar(.success(Coordenada(latitud: c.latitude, longitud: c.longitude)))
    }

    // iOS la llama si el GPS falla.
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        logger.error("Falló el GPS: \(error)")
        terminar(.failure(ProblemaUbicacion.noDisponible))
    }

    // Responde una sola vez y se limpia.
    private func terminar(_ resultado: Result<Coordenada, Error>) {
        espera?.resume(with: resultado)
        espera = nil
    }
}
#endif
