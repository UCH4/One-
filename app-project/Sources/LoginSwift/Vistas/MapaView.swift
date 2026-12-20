import SwiftUI
#if !SKIP
import MapKit
#endif

// Un marcador del mapa.
struct PuntoMapa: Identifiable, Hashable {
    var id: String
    var lugar: Coordenada
    // Lo que dice, como la hora.
    var texto: String
    // Si es el elegido, se pinta de lima.
    var destacado: Bool
    /// Partido en el que participo.
    var propio: Bool = false
}

/// Mapa compartido: Apple Maps en iOS, OpenStreetMap en Android (ver Skip/MapaOSM.kt).
struct MapaView: View {
    // Marcadores para mostrar.
    let puntos: [PuntoMapa]
    // Dónde se centra.
    let centro: Coordenada
    /// Alto aproximado visible, en kilómetros.
    var km: Double = 6.0
    // false deja el mapa fijo.
    var interactivo: Bool = true
    /// Cambiarlo vuelve a llevar el mapa al centro, aunque el centro sea el mismo.
    var llamado: Int = 0
    // Qué hacer al tocar un marcador o el mapa. Por defecto, nada.
    var alTocarPunto: (String) -> Void = { _ in }
    var alTocarMapa: (Coordenada) -> Void = { _ in }

    #if SKIP
    var body: some View {
        // En Android usa el mapa hecho en Kotlin.
        ComposeView { context in
            MapaOSM(
                puntos: puntos, centro: centro, km: km, llamado: llamado, interactivo: interactivo,
                alTocarPunto: alTocarPunto, alTocarMapa: alTocarMapa, modifier: context.modifier
            )
        }
    }
    #else
    // Parte del mapa que se ve.
    @State private var camara: MapCameraPosition = .automatic

    var body: some View {
        // MapReader convierte un punto de la pantalla en una coordenada.
        MapReader { lector in
            // Si es interactivo, permite mover y acercar.
            Map(position: $camara, interactionModes: interactivo ? [.pan, .zoom] : []) {
                ForEach(puntos) { punto in
                    // Un marcador por punto. bottom: la punta toca el lugar exacto.
                    Annotation("", coordinate: punto.lugar.clLocation, anchor: .bottom) {
                        Button {
                            alTocarPunto(punto.id)
                        } label: {
                            etiqueta(punto)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            // Toque en el mapa: calcula qué coordenada es.
            .onTapGesture { posicion in
                if let c = lector.convert(posicion, from: .local) {
                    alTocarMapa(Coordenada(latitud: c.latitude, longitud: c.longitude))
                }
            }
        }
        .allowsHitTesting(interactivo)
        // El mapa siempre en claro, que se lee mejor.
        .environment(\.colorScheme, .light)
        // Al aparecer va al centro, y vuelve cada vez que cambian centro o llamado.
        .onAppear { camara = .region(region) }
        .onChange(of: centro) { _, _ in
            withAnimation { camara = .region(region) }
        }
        .onChange(of: llamado) { _, _ in
            withAnimation { camara = .region(region) }
        }
    }

    // Zona que se ve, en metros.
    private var region: MKCoordinateRegion {
        MKCoordinateRegion(center: centro.clLocation, latitudinalMeters: km * 1000.0, longitudinalMeters: km * 1000.0)
    }

    /// Marcador con punta. Sin texto es solo el punto desde el que se busca.
    @ViewBuilder private func etiqueta(_ punto: PuntoMapa) -> some View {
        if punto.texto.isEmpty {
            Circle().fill(Color.blue).frame(width: 16, height: 16)
                .overlay(Circle().stroke(Color.white, lineWidth: 3))
                .accessibilityLabel("Centro de la búsqueda")
        } else {
            // Colores según esté elegido o no.
            let fondo = punto.destacado ? Tema.lima : Tema.fondo
            VStack(spacing: 0) {
                Text(punto.texto)
                    .font(Tema.titular(19))
                    .foregroundStyle(punto.destacado ? Tema.barra : Color.white)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 36)
                    .background(fondo)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(punto.propio && !punto.destacado ? Tema.lima : Color.clear, lineWidth: 2))
                Punta().fill(fondo).frame(width: 16, height: 9)
            }
        }
    }
    #endif
}

#if !SKIP
// Triángulo de la punta del marcador.
private struct Punta: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Mueve el lápiz, traza dos líneas y cierra la forma.
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// Pasa nuestra coordenada a la de Apple.
extension Coordenada {
    var clLocation: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitud, longitude: longitud)
    }
}
#endif
