import SwiftUI

/// El "?" redondo: abre la explicación de una pantalla.
struct BotonAyuda: View {
    var tamano: Double = 22.0

    var body: some View {
        Text("?")
            .font(.system(size: tamano * 0.62, weight: .heavy))
            .foregroundStyle(Tema.barra)
            .frame(width: tamano, height: tamano)
            .background(Tema.lima)
            .clipShape(Circle())
    }
}

/// Cómo se usa el mapa: cada cosa de la pantalla, con un ejemplo.
struct AyudaMapaView: View {
    @Environment(\.dismiss) private var cerrar

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    seccion("magnifyingglass", "Buscar una zona", "Escribí un barrio, una ciudad o una dirección y el mapa va hasta ahí. El botón de la derecha te lleva a donde estás.")
                    seccion("mappin.circle.fill", "Elegir por partido y localidad", "Si preferís una lista: elegís la localidad y ves todos sus partidos.")
                    seccion("checkmark.circle.fill", "Filtros", "Formato (5, 7 u 11), posición que falta, horario y nivel. \"Mi puesto\" deja solo los partidos donde falta lo que jugás.")
                    VStack(alignment: .leading, spacing: 10) {
                        titulo("calendar", "Los colores")
                        Text("Cada cartel es un partido con su hora. Cuanto más llamativo, más pronto empieza.").font(.subheadline).foregroundStyle(Tema.tenue)
                        color("19:30", fondo: Tema.lima, letra: Tema.barra, "Empieza en menos de 3 horas.")
                        color("21:00", fondo: Color.white, letra: Tema.barra, "Es hoy, más tarde.")
                        color("Sáb", fondo: Tema.fondo, letra: Color.white, "Otro día.")
                        color("✓ 20:30", fondo: Tema.fondo, letra: Color.white, "Tuyo o ya jugás: siempre se ve.")
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Tema.panel)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    seccion("play.fill", "Tocar un partido", "Abajo aparece qué puesto falta, cuándo es y a qué distancia. \"Ver partido\" abre todo: quiénes juegan, el clima y el botón para pedir lugar.")
                    VStack(alignment: .leading, spacing: 10) {
                        titulo("star.fill", "¿Se paga?")
                        HStack(spacing: 10) {
                            EtiquetaPago(texto: "$3000 c/u", gratis: false)
                            Text("Cada uno paga su parte. Cuando te aceptan, copiás el alias con un toque.").font(.subheadline).foregroundStyle(Tema.tenue)
                        }
                        HStack(spacing: 10) {
                            EtiquetaPago(texto: "Gratis", gratis: true)
                            Text("No pagás nada.").font(.subheadline).foregroundStyle(Tema.tenue)
                        }
                        Text("Si no dice nada, preguntale al organizador por el chat.").font(.footnote).foregroundStyle(Tema.tenue)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Tema.panel)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    seccion("house.fill", "Canchas", "Abajo a la derecha: las canchas donde se juega cerca, con sus partidos. Las patrocinadas dicen \"Patrocinado\".")
                    seccion("bell.fill", "Avisame", "Guardá lo que buscás (formato, días, horario) y te avisamos cuando aparezca un partido así. Hasta 3 alertas.")
                }
                .foregroundStyle(Color.white)
                .padding(16)
            }
            .background(Tema.fondo)
            .navigationTitle("Cómo usar el mapa")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Listo") { cerrar() } }
            }
        }
    }

    private func titulo(_ icono: String, _ texto: String) -> some View {
        HStack(spacing: 10) {
            Icono(nombre: icono, tamano: 18.0, color: Tema.lima).frame(width: 24)
            Text(texto).font(.headline)
        }
    }

    private func seccion(_ icono: String, _ nombre: String, _ texto: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            titulo(icono, nombre)
            Text(texto).font(.subheadline).foregroundStyle(Tema.tenue)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func color(_ hora: String, fondo: Color, letra: Color, _ texto: String) -> some View {
        HStack(spacing: 12) {
            Text(hora).font(.subheadline).fontWeight(.bold).foregroundStyle(letra)
                .padding(.horizontal, 10).frame(minWidth: 76).frame(height: 32)
                .background(fondo)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Tema.linea, lineWidth: 1.0))
            Text(texto).font(.subheadline)
        }
    }
}

