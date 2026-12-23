import SwiftUI
#if !SKIP && canImport(EventKitUI)
import EventKit
import EventKitUI
#endif

/// Agregar un partido al calendario del teléfono.
/// En Android abre la app de calendario con todo cargado; en iPhone, la pantalla del sistema para agregar el evento.
/// En ninguno de los dos hace falta pedir permiso para leer el calendario.
enum Calendario {
    /// Cuánto dura: una hora, y fútbol 11 un poco más.
    static func duracion(_ formato: Formato) -> Double {
        formato == .once ? 105.0 * 60.0 : 60.0 * 60.0
    }

    static func titulo(_ partido: Partido) -> String { "\(partido.formato.nombre) · \(partido.direccion)" }

    static func lugar(_ partido: Partido) -> String {
        partido.zona.isEmpty ? partido.direccion : "\(partido.direccion), \(partido.zona)"
    }

    static func detalle(_ partido: Partido) -> String {
        var texto = "Partido de One"
        if partido.precio > 0 { texto += " · $\(partido.precio) por jugador" }
        if !partido.nota.isEmpty { texto += "\n\(partido.nota)" }
        return texto + "\n\(Tienda.paginaPartido)\(partido.id)"
    }

    #if SKIP
    /// Abre la app de calendario de Android. false si el teléfono no tiene ninguna.
    static func agregar(_ partido: Partido) -> Bool {
        let inicio = partido.fecha.timeIntervalSince1970
        return agregarAlCalendarioAndroid(titulo(partido), inicio, inicio + duracion(partido.formato), lugar(partido), detalle(partido))
    }
    #endif
}

/// Botón "Agregar al calendario" de la pantalla del partido.
struct CalendarioBoton: View {
    let partido: Partido
    @State private var abierto: Bool = false
    @State private var sinApp: Bool = false

    var body: some View {
        Button {
            #if SKIP
            sinApp = !Calendario.agregar(partido)
            #else
            abierto = true
            #endif
        } label: {
            Label("Agregar al calendario", systemImage: "calendar")
                .fontWeight(.semibold)
                .foregroundStyle(Tema.lima)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
        }
        .sheet(isPresented: $abierto) { HojaCalendario(partido: partido) }
        .alert("Calendario", isPresented: $sinApp) {
            Button("Entendido") { sinApp = false }
        } message: {
            Text("No encontramos una app de calendario en este teléfono.")
        }
    }
}

/// En iPhone: la pantalla del sistema para agregar el evento. En Android no se usa.
struct HojaCalendario: View {
    let partido: Partido

    var body: some View {
        #if !SKIP && canImport(EventKitUI)
        EventoCalendarioView(partido: partido).ignoresSafeArea()
        #else
        EmptyView()
        #endif
    }
}

#if !SKIP && canImport(EventKitUI)
/// EKEventEditViewController envuelto para SwiftUI. Desde iOS 17 corre aparte y no pide permiso.
struct EventoCalendarioView: UIViewControllerRepresentable {
    let partido: Partido
    @Environment(\.dismiss) var dismiss

    func makeCoordinator() -> Coordinador { Coordinador(cerrar: { dismiss() }) }

    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let almacen = EKEventStore()
        let evento = EKEvent(eventStore: almacen)
        evento.title = Calendario.titulo(partido)
        evento.startDate = partido.fecha
        evento.endDate = partido.fecha.addingTimeInterval(Calendario.duracion(partido.formato))
        evento.location = Calendario.lugar(partido)
        evento.notes = Calendario.detalle(partido)
        evento.url = URL(string: "\(Tienda.paginaPartido)\(partido.id)")
        let pantalla = EKEventEditViewController()
        pantalla.eventStore = almacen
        pantalla.event = evento
        pantalla.editViewDelegate = context.coordinator
        return pantalla
    }

    func updateUIViewController(_ pantalla: EKEventEditViewController, context: Context) {}

    final class Coordinador: NSObject, EKEventEditViewDelegate {
        let cerrar: () -> Void
        init(cerrar: @escaping () -> Void) { self.cerrar = cerrar }

        func eventEditViewController(_ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
            cerrar()
        }
    }
}
#endif
