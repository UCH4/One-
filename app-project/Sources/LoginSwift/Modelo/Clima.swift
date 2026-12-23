import Foundation

/// El pronóstico para la hora del partido, de Open-Meteo (gratis y sin clave).
/// Solo se manda el punto de la cancha, nunca datos de la persona.
struct Clima: Hashable {
    var temperatura: Double
    // Índice UV: 0 a 11 o más.
    var uv: Double
    // Porcentaje del cielo tapado.
    var nubes: Int
    // Probabilidad de lluvia, en porcentaje.
    var lluvia: Int
    var esDeDia: Bool

    /// "28°" redondeado.
    var grados: String { "\(Int(temperatura.rounded()))°" }

    /// Cuánto sol va a dar en una cancha al aire libre.
    var sol: String {
        if !esDeDia { return "De noche: sin sol" }
        if nubes >= 80 { return "Nublado: casi sin sol" }
        if uv >= 8.0 { return "Sol muy fuerte: llevá agua y protector" }
        if uv >= 6.0 { return "Sol fuerte: llevá agua" }
        if uv >= 3.0 { return "Sol moderado" }
        return "Sol suave"
    }

    var icono: String {
        if lluvia >= 50 { return "cloud.rain.fill" }
        if !esDeDia { return nubes >= 60 ? "cloud.moon.fill" : "moon.stars.fill" }
        if nubes >= 60 { return "cloud.sun.fill" }
        return "sun.max.fill"
    }

    /// El pronóstico llega hasta 16 días; más lejos no hay.
    static func hayPronostico(_ fecha: Date, ahora: Date = Date()) -> Bool {
        fecha > ahora.addingTimeInterval(-3600.0) && fecha < ahora.addingTimeInterval(15.0 * 86400.0)
    }

    /// Dirección para pedir la hora justa del partido, en hora de Greenwich.
    static func enlace(_ lugar: Coordenada, _ fecha: Date) -> URL? {
        let formato = DateFormatter()
        formato.locale = Locale(identifier: "en_US_POSIX")
        formato.timeZone = TimeZone(identifier: "GMT")
        formato.dateFormat = "yyyy-MM-dd'T'HH:00"
        let hora = formato.string(from: fecha)
        return URL(string: "https://api.open-meteo.com/v1/forecast?latitude=\(lugar.latitud)&longitude=\(lugar.longitud)&hourly=temperature_2m,uv_index,cloud_cover,precipitation_probability,is_day&timezone=GMT&start_hour=\(hora)&end_hour=\(hora)")
    }

    /// Lee la respuesta. nil si falta algo.
    static func leer(_ data: Data) -> Clima? {
        guard let respuesta = try? JSONDecoder().decode(RespuestaClima.self, from: data) else { return nil }
        let horas = respuesta.hourly
        guard let temperatura = horas.temperature_2m.first else { return nil }
        return Clima(
            temperatura: temperatura, uv: horas.uv_index.first ?? 0.0, nubes: horas.cloud_cover.first ?? 0,
            lluvia: horas.precipitation_probability.first ?? 0, esDeDia: (horas.is_day.first ?? 1) == 1
        )
    }

    static func traer(_ lugar: Coordenada, _ fecha: Date) async -> Clima? {
        guard hayPronostico(fecha), let url = enlace(lugar, fecha) else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return leer(data)
        } catch {
            logger.error("No se pudo traer el clima: \(error)")
            return nil
        }
    }
}

// La forma del JSON de Open-Meteo. Los nombres tienen que ser iguales a los de la respuesta.
struct RespuestaClima: Codable {
    var hourly: HorasClima
}

struct HorasClima: Codable {
    var temperature_2m: [Double]
    var uv_index: [Double]
    var cloud_cover: [Int]
    var precipitation_probability: [Int]
    var is_day: [Int]
}
