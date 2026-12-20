import Foundation
#if !SKIP
import CoreLocation
import MapKit
#endif

/// Un punto del mapa con su nombre. Sale de una búsqueda, del GPS o de tocar el mapa.
struct Lugar: Identifiable, Codable, Hashable {
    var nombre: String
    var detalle: String
    /// Barrio o localidad.
    var zona: String
    var punto: Coordenada
    /// Es un barrio o localidad entera, no un punto exacto.
    var esZona: Bool = false

    var id: String { "\(nombre)|\(punto.latitud),\(punto.longitud)" }
}

enum ProblemaUbicacion: Error {
    case sinPermiso, apagada, noDisponible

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
        let limpio = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        if let punto = EnlaceMapa.punto(limpio) {
            return [await describir(punto, nombre: EnlaceMapa.nombre(limpio))]
        }
        if let enlace = EnlaceMapa.enlace(limpio) {
            let final = try await abrirEnlace(enlace)
            if let punto = EnlaceMapa.punto(final) {
                return [await describir(punto, nombre: EnlaceMapa.nombre(final))]
            }
            guard let nombre = EnlaceMapa.nombre(final) else { return [] }
            return try await buscarTexto(nombre, cerca: cerca, enviado: true)
        }
        var lugares: [Lugar] = []
        for encontrado in try await buscarTexto(limpio, cerca: cerca, enviado: enviado) {
            var lugar = encontrado
            lugar.zona = Localidades.precisar(lugar.zona, en: lugar.punto)
            lugares.append(lugar)
        }
        return lugares
    }

    /// Le pone nombre a un punto. Si no hay conexión devuelve el punto sin nombre.
    static func describir(_ punto: Coordenada, nombre: String? = nil) async -> Lugar {
        var lugar = await describirPunto(punto) ?? Lugar(nombre: "", detalle: "", zona: "", punto: punto)
        lugar.punto = punto
        lugar.zona = Localidades.precisar(lugar.zona, en: punto)
        if let nombre {
            if !lugar.nombre.isEmpty { lugar.detalle = lugar.nombre }
            lugar.nombre = nombre
        }
        return lugar
    }

    /// Dónde está el teléfono ahora. Pide permiso la primera vez.
    static func actual() async throws -> Lugar {
        #if SKIP
        guard await PermisoUbicacion.pedir() else { throw ProblemaUbicacion.sinPermiso }
        guard ubicacionPrendida() else { throw ProblemaUbicacion.apagada }
        guard let punto = await ubicacionActualAndroid() else { throw ProblemaUbicacion.noDisponible }
        return await describir(punto)
        #else
        return await describir(try await Localizador().ubicar())
        #endif
    }

    #if SKIP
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
    private static func buscarTexto(_ texto: String, cerca: Coordenada, enviado: Bool) async throws -> [Lugar] {
        let pedido = MKLocalSearch.Request()
        pedido.naturalLanguageQuery = texto
        pedido.region = MKCoordinateRegion(center: cerca.clLocation, latitudinalMeters: 80000.0, longitudinalMeters: 80000.0)
        do {
            let respuesta = try await MKLocalSearch(request: pedido).start()
            return respuesta.mapItems.prefix(6).map { lugar($0.placemark, nombre: $0.name) }
        } catch let error as MKError where error.code == .placemarkNotFound {
            return []
        }
    }

    private static func describirPunto(_ punto: Coordenada) async -> Lugar? {
        let marcas = try? await CLGeocoder().reverseGeocodeLocation(CLLocation(latitude: punto.latitud, longitude: punto.longitud))
        return marcas?.first.map { lugar($0, nombre: nil) }
    }

    private static func lugar(_ marca: CLPlacemark, nombre: String?) -> Lugar {
        let calle = [marca.thoroughfare, marca.subThoroughfare].compactMap { $0 }.joined(separator: " ")
        let zona = marca.subLocality ?? marca.locality ?? marca.administrativeArea ?? ""
        let titulo = nombre ?? (calle.isEmpty ? (marca.name ?? zona) : calle)
        var partes: [String] = []
        for parte in [calle, zona, marca.locality ?? ""] where !parte.isEmpty && parte != titulo && !partes.contains(parte) {
            partes.append(parte)
        }
        let c = marca.location?.coordinate ?? CLLocationCoordinate2D(latitude: 0.0, longitude: 0.0)
        return Lugar(nombre: titulo, detalle: partes.joined(separator: ", "), zona: zona, punto: Coordenada(latitud: c.latitude, longitud: c.longitude))
    }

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
        for parte in texto.replacingOccurrences(of: "\n", with: " ").components(separatedBy: " ") where parte.hasPrefix("https://") {
            guard let url = URL(string: parte), let host = url.host else { continue }
            if host == "maps.app.goo.gl" || host == "goo.gl" || host == "maps.google.com" || host == "www.google.com" || host == "google.com" || host == "www.google.com.ar" {
                return url
            }
        }
        return nil
    }

    static func punto(_ texto: String) -> Coordenada? {
        let limpio = texto.replacingOccurrences(of: "%2C", with: ",").replacingOccurrences(of: "%2c", with: ",")
        // "!3d…!4d…" es la cancha; "@…" es apenas el centro de la pantalla, por eso va después.
        if let punto = par(limpio, despuesDe: "!3d", separador: "!4d") { return punto }
        if limpio.contains("https://") {
            for marca in ["?q=", "&q=", "query=", "destination=", "?ll=", "&ll=", "/search/", "/@"] {
                if let punto = par(limpio, despuesDe: marca, separador: ",") { return punto }
            }
            return nil
        }
        let partes = limpio.components(separatedBy: ",")
        guard partes.count == 2 else { return nil }
        let a = partes[0].trimmingCharacters(in: .whitespaces)
        let b = partes[1].trimmingCharacters(in: .whitespaces)
        guard a.contains("."), b.contains("."), let latitud = Double(a), let longitud = Double(b) else { return nil }
        return valida(latitud, longitud)
    }

    /// Nombre del lugar que viene en un enlace de Google Maps, si lo trae.
    static func nombre(_ texto: String) -> String? {
        for marca in ["/place/", "?q=", "&q="] {
            let partes = texto.components(separatedBy: marca)
            guard partes.count > 1 else { continue }
            var crudo = partes[1]
            for corte in ["/", "&", "?"] { crudo = crudo.components(separatedBy: corte)[0] }
            let nombre = (crudo.replacingOccurrences(of: "+", with: " ").removingPercentEncoding ?? "").trimmingCharacters(in: .whitespaces)
            if !nombre.isEmpty && punto(nombre) == nil { return nombre }
        }
        return nil
    }

    private static func par(_ texto: String, despuesDe marca: String, separador: String) -> Coordenada? {
        let partes = texto.components(separatedBy: marca)
        guard partes.count > 1 else { return nil }
        let numeros = partes[partes.count - 1].components(separatedBy: separador)
        guard numeros.count > 1, let latitud = numero(numeros[0]), let longitud = numero(numeros[1]) else { return nil }
        return valida(latitud, longitud)
    }

    /// Lee el número con que empieza el texto.
    private static func numero(_ texto: String) -> Double? {
        var cifras = ""
        for letra in texto.replacingOccurrences(of: "+", with: "") {
            if !"-.0123456789".contains(letra) { break }
            cifras += String(letra)
        }
        return Double(cifras)
    }

    private static func valida(_ latitud: Double, _ longitud: Double) -> Coordenada? {
        guard latitud >= -90.0, latitud <= 90.0, longitud >= -180.0, longitud <= 180.0 else { return nil }
        return Coordenada(latitud: latitud, longitud: longitud)
    }
}

#if !SKIP
/// Pide el permiso y una única lectura del GPS.
@MainActor private final class Localizador: NSObject, @preconcurrency CLLocationManagerDelegate {
    private let gps = CLLocationManager()
    private var espera: CheckedContinuation<Coordenada, Error>?

    func ubicar() async throws -> Coordenada {
        try await withCheckedThrowingContinuation { continuacion in
            espera = continuacion
            gps.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
            // Al asignar el delegado, iOS avisa enseguida el estado del permiso.
            gps.delegate = self
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .denied, .restricted: terminar(.failure(ProblemaUbicacion.sinPermiso))
        default: manager.requestLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let c = locations.last?.coordinate else { return }
        terminar(.success(Coordenada(latitud: c.latitude, longitud: c.longitude)))
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        logger.error("Falló el GPS: \(error)")
        terminar(.failure(ProblemaUbicacion.noDisponible))
    }

    private func terminar(_ resultado: Result<Coordenada, Error>) {
        espera?.resume(with: resultado)
        espera = nil
    }
}
#endif
