import SwiftUI

enum Tema {
    static let fondo = Color(red: 0.055, green: 0.231, blue: 0.165)
    static let panel = Color(red: 0.082, green: 0.314, blue: 0.227)
    static let barra = Color(red: 0.039, green: 0.173, blue: 0.122)
    static let linea = Color(red: 0.231, green: 0.447, blue: 0.349)
    static let cesped = Color(red: 0.110, green: 0.420, blue: 0.290)
    static let cespedClaro = Color(red: 0.125, green: 0.463, blue: 0.325)
    static let lima = Color(red: 0.847, green: 0.953, blue: 0.306)
    static let tenue = Color(red: 0.788, green: 0.871, blue: 0.827)
    static let aviso = Color(red: 1.0, green: 0.72, blue: 0.67)

    /// El campo de texto de Android trae más margen propio: con 50 cortaba las letras con cola.
    static var altoCampo: CGFloat {
        #if SKIP
        return 58
        #else
        return 50
        #endif
    }

    static func titular(_ tamano: CGFloat) -> Font {
        #if SKIP
        return Font.system(size: tamano * 0.88, weight: .heavy)
        #else
        return Font.system(size: tamano, weight: .heavy).width(.condensed)
        #endif
    }
}

struct BotonPrincipal: View {
    let texto: String
    var activo: Bool = true
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            Text(texto)
                .font(.headline)
                .foregroundStyle(activo ? Tema.barra : Tema.tenue)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(activo ? Tema.lima : Tema.panel)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .disabled(!activo)
    }
}

struct BotonSecundario: View {
    let texto: String
    var color: Color = Color.white
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            Text(texto)
                .font(.headline)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Tema.panel)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}

/// Dos solapas con subrayado, como "Me uní" y "Creé".
struct Solapas: View {
    let nombres: [String]
    @Binding var elegida: Int

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 24) {
                ForEach(0..<nombres.count, id: \.self) { indice in
                    Button {
                        elegida = indice
                    } label: {
                        VStack(spacing: 0) {
                            Text(nombres[indice])
                                .font(.headline)
                                .foregroundStyle(elegida == indice ? Color.white : Tema.tenue)
                                .frame(height: 42)
                            Rectangle()
                                .fill(elegida == indice ? Tema.lima : Color.clear)
                                .frame(width: 48, height: 3)
                        }
                    }
                    .buttonStyle(.plain)
                    .seleccionado(elegida == indice)
                }
                Spacer()
            }
            Rectangle().fill(Tema.linea).frame(height: 1)
        }
    }
}

struct Vacio: View {
    let titulo: String
    let detalle: String

    var body: some View {
        VStack(spacing: 6) {
            Text(titulo).font(.headline)
            Text(detalle)
                .font(.subheadline)
                .foregroundStyle(Tema.tenue)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }
}

struct FilaPartido: View {
    let partido: Partido
    let titulo: String
    let estado: String

    var body: some View {
        HStack(spacing: 14) {
            VStack(spacing: 2) {
                Text(Fechas.hora(partido.fecha)).font(Tema.titular(24))
                Text(Fechas.dia(partido.fecha))
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
            }
            .frame(width: 72)
            VStack(alignment: .leading, spacing: 2) {
                Text(titulo).font(.headline)
                Text(partido.resumen)
                    .font(.subheadline)
                    .foregroundStyle(Tema.tenue)
                Text(estado)
                    .font(.footnote)
                    .fontWeight(.semibold)
                    .foregroundStyle(Tema.lima)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(Tema.tenue)
        }
        .foregroundStyle(Color.white)
        .padding(12)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

extension View {
    /// Avisa a los lectores de pantalla que el control está elegido.
    @ViewBuilder func seleccionado(_ activo: Bool) -> some View {
        if activo {
            self.accessibilityAddTraits(.isSelected)
        } else {
            self
        }
    }

    // Skip descarta sin avisar los modificadores envueltos en un #if en medio de la cadena.
    // Por eso cada diferencia entre plataformas vive en su propia función, con el #if adentro.

    /// Pestañas que se pasan deslizando el dedo. macOS (donde corren los tests) no las tiene.
    func deslizable() -> some View {
        #if SKIP || os(iOS)
        return tabViewStyle(.page(indexDisplayMode: .never))
        #else
        return self
        #endif
    }

    func sinBarraDeNavegacion() -> some View {
        #if SKIP || os(iOS)
        return toolbar(.hidden, for: .navigationBar)
        #else
        return self
        #endif
    }

    func tituloChico() -> some View {
        #if SKIP || os(iOS)
        return navigationBarTitleDisplayMode(.inline)
        #else
        return self
        #endif
    }

    /// Teclado de mail, sin mayúsculas ni correcciones.
    func campoMail() -> some View {
        #if SKIP || os(iOS)
        return keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
        #else
        return self
        #endif
    }

    /// Hace que también respondan al toque los huecos vacíos de una fila. En Android ya es así.
    func tocableEntero() -> some View {
        #if SKIP
        return self
        #else
        return contentShape(Rectangle())
        #endif
    }
}

/// Baja el teclado sin importar qué campo se estaba escribiendo.
@MainActor func cerrarTeclado() {
    #if SKIP
    cerrarTecladoAndroid()
    #elseif os(iOS)
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    #endif
}
