import Foundation

/// Lo que muestra el widget de la pantalla de inicio: mi próximo partido.
struct ResumenWidget: Equatable {
    var id: String
    var fecha: Date
    var cancha: String
    var libres: Int

    /// Se sigue mostrando hasta 2 horas después de empezar ("Jugando ahora").
    static let horasJugando: Double = 2.0

    /// El próximo partido no cancelado que organizo o en el que me aceptaron.
    static func elegir(_ partidos: [Partido], yo: String, ahora: Date = Date()) -> Partido? {
        let desde = ahora.addingTimeInterval(-horasJugando * 3600.0)
        let mios = partidos.filter { p in
            !p.cancelado && p.fecha > desde && (p.organizadorId == yo || p.aceptados[yo] != nil)
        }
        return mios.sorted { $0.fecha < $1.fecha }.first
    }
}
