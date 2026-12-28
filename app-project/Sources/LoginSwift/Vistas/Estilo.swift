// CÓMO LEER LAS PANTALLAS. Estas piezas se repiten en todas, por eso se explican una sola vez acá.
// VStack apila de arriba a abajo, HStack de izquierda a derecha y ZStack una cosa encima de otra.
// Spacer ocupa el lugar que sobra. ScrollView permite deslizar. ForEach repite una vista por cada elemento.
// Text es un texto, Image un dibujo y Button un botón: primero lo que hace y, en label, cómo se ve.
// Lo que empieza con punto modifica a la vista de arriba, y el orden importa:
//   .font letra, .foregroundStyle color, .background fondo, .padding margen interno,
//   .frame tamaño, .clipShape recorta con una forma, .buttonStyle(.plain) saca el estilo del sistema,
//   .lineLimit cantidad de renglones, .accessibilityLabel lo que lee el lector de pantalla.
// @State es un dato propio de la pantalla: al cambiar, se redibuja. $dato deja que otra vista lo cambie.
// @Environment recibe algo compartido, como la Tienda. @Binding es un dato que pertenece a otra vista.
// some View quiere decir "devuelve alguna vista".
import SwiftUI

// Colores y tamaños de la app. Cambiar uno acá lo cambia en todas las pantallas.
enum Tema {
    // Verde del fondo. Cada color mezcla rojo, verde y azul, de 0 a 1.
    static let fondo = Color(red: 0.055, green: 0.231, blue: 0.165)
    // Verde de las tarjetas y los campos.
    static let panel = Color(red: 0.082, green: 0.314, blue: 0.227)
    // Verde más oscuro: barra de abajo y texto sobre lima.
    static let barra = Color(red: 0.039, green: 0.173, blue: 0.122)
    // Líneas separadoras.
    static let linea = Color(red: 0.231, green: 0.447, blue: 0.349)
    // Las dos franjas del pasto.
    static let cesped = Color(red: 0.110, green: 0.420, blue: 0.290)
    static let cespedClaro = Color(red: 0.125, green: 0.463, blue: 0.325)
    // Color de lo importante y lo elegido.
    static let lima = Color(red: 0.847, green: 0.953, blue: 0.306)
    /// Premio de la carta dorada (Embajador).
    static let dorado = Color(red: 0.95, green: 0.77, blue: 0.25)
    // Texto secundario.
    static let tenue = Color(red: 0.788, green: 0.871, blue: 0.827)
    // Errores y avisos.
    static let aviso = Color(red: 1.0, green: 0.72, blue: 0.67)

    /// El campo de texto de Android trae más margen propio: con 50 cortaba las letras con cola.
    static var altoCampo: CGFloat {
        #if SKIP
        return 58
        #else
        return 50
        #endif
    }

    // Letra de los títulos.
    static func titular(_ tamano: CGFloat) -> Font {
        #if SKIP
        // Android no tiene la versión angosta: la achica un poco.
        return Font.system(size: tamano * 0.88, weight: .heavy)
        #else
        // iPhone usa la versión angosta.
        return Font.system(size: tamano, weight: .heavy).width(.condensed)
        #endif
    }
}

// Botón grande color lima.
/// Estilo de los botones grandes: al apretar se achica un poquito y vuelve con resorte. Se siente más vivo.
struct Apretable: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct BotonPrincipal: View {
    // Lo que dice.
    let texto: String
    // Si es false se ve apagado y no se puede tocar.
    var activo: Bool = true
    // Lo que hace al tocarlo.
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            Text(texto)
                .font(.headline)
                .foregroundStyle(activo ? Tema.barra : Tema.tenue)
                // infinity: ocupa todo el ancho disponible.
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(activo ? Tema.lima : Tema.panel)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(Apretable())
        .disabled(!activo)
    }
}

// Campo para achicar una lista escribiendo. No agrega opciones: solo muestra las que coinciden.
struct CampoFiltro: View {
    let sugerencia: String
    // El texto es de la pantalla que tiene la lista.
    @Binding var texto: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Tema.tenue)
            TextField(sugerencia, text: $texto, prompt: Text(sugerencia).foregroundStyle(Tema.tenue))
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
                .submitLabel(.done)
            // La cruz aparece cuando hay algo escrito.
            if !texto.isEmpty {
                Button {
                    texto = ""
                } label: {
                    Image(systemName: "xmark").foregroundStyle(Tema.tenue).frame(width: 36, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Borrar texto")
            }
        }
        .padding(.horizontal, 14)
        .frame(height: Tema.altoCampo)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// Una opción de una lista para elegir.
struct FilaLista: View {
    let titulo: String
    // Segundo renglón. Vacío: no se muestra.
    var detalle: String = ""
    // Dibujo de la derecha. Vacío: ninguno.
    var icono: String = ""
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(titulo)
                        if !detalle.isEmpty { Text(detalle).font(.footnote).foregroundStyle(Tema.tenue) }
                    }
                    Spacer()
                    if !icono.isEmpty { Icono(nombre: icono, tamano: 16.0, color: Tema.lima) }
                }
                .frame(minHeight: 54)
                Rectangle().fill(Tema.linea).frame(height: 1)
            }
            .tocableEntero()
        }
        .buttonStyle(.plain)
    }
}

// Botón grande para acciones menos importantes.
// Dentro de un recuadro (Tema.panel) va con fondo: Tema.fondo, si no se pierde contra el recuadro.
struct BotonSecundario: View {
    let texto: String
    var color: Color = Color.white
    var fondo: Color = Tema.panel
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            Text(texto)
                .font(.headline)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(fondo)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(Apretable())
    }
}

/// Dos solapas con subrayado, como "Me uní" y "Creé".
struct Solapas: View {
    // Los nombres de las solapas.
    let nombres: [String]
    // Cuál está elegida. El dato es de la pantalla que la usa.
    @Binding var elegida: Int

    // Con 4 o más, más juntas y un poco más chicas; si igual no entran, se deslizan de costado (nunca se cortan).
    private var muchas: Bool { nombres.count >= 4 }

    var body: some View {
        VStack(spacing: 0) {
            if muchas {
                // Un degradé en el borde derecho avisa que hay más solapas deslizando.
                ScrollView(.horizontal, showsIndicators: false) { fila.padding(.trailing, 28) }
                    .overlay(alignment: .trailing) {
                        LinearGradient(colors: [Tema.fondo.opacity(0.0), Tema.fondo], startPoint: .leading, endPoint: .trailing)
                            .frame(width: 28)
                            .allowsHitTesting(false)
                    }
            } else {
                fila
            }
            // Línea a todo el ancho.
            Rectangle().fill(Tema.linea).frame(height: 1)
        }
    }

    private var fila: some View {
        HStack(spacing: muchas ? 16.0 : 24.0) {
            // Recorre los números de las solapas, empezando en 0.
            ForEach(0..<nombres.count, id: \.self) { indice in
                Button {
                    // Al tocarla, queda elegida. Con animación: el contenido cambia suave en vez de saltar.
                    withAnimation(.easeInOut(duration: 0.22)) { elegida = indice }
                } label: {
                    VStack(spacing: 0) {
                        Text(nombres[indice])
                            .font(muchas ? .subheadline.weight(.semibold) : .headline)
                            .lineLimit(1)
                            .fixedSize()
                            .foregroundStyle(elegida == indice ? Color.white : Tema.tenue)
                            .frame(height: 42)
                        // El subrayado: se ve solo en la elegida.
                        Rectangle()
                            .fill(elegida == indice ? Tema.lima : Color.clear)
                            .frame(width: 40, height: 3)
                    }
                }
                .buttonStyle(.plain)
                .seleccionado(elegida == indice)
            }
            if !muchas { Spacer() }
        }
    }
}

// Mensaje para cuando no hay nada que mostrar.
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

// Tarjeta de un partido en las listas.
struct FilaPartido: View {
    let partido: Partido
    let titulo: String
    let estado: String

    var body: some View {
        HStack(spacing: 14) {
            // A la izquierda, hora y día.
            VStack(spacing: 2) {
                Text(Fechas.hora(partido.fecha)).font(Tema.titular(24))
                Text(Fechas.dia(partido.fecha))
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
            }
            .frame(width: 72)
            // Al medio, nombre, formato y estado.
            VStack(alignment: .leading, spacing: 2) {
                Text(titulo).font(.headline)
                Text("\(partido.resumen) · \(partido.etiqueta)")
                    .font(.subheadline)
                    .foregroundStyle(Tema.tenue)
                Text(estado)
                    .font(.footnote)
                    .fontWeight(.semibold)
                    .foregroundStyle(Tema.lima)
            }
            Spacer()
            // Se paga o es gratis, de un vistazo.
            if !partido.textoPago.isEmpty { EtiquetaPago(texto: partido.textoPago, gratis: partido.gratis) }
            if !partido.textoAlquiler.isEmpty { EtiquetaAlquiler(texto: partido.textoAlquiler) }
            // Flecha que indica que se puede tocar.
            Image(systemName: "chevron.right").foregroundStyle(Tema.tenue)
        }
        .foregroundStyle(Color.white)
        .padding(12)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// Botón redondeado para elegir una opción: lima si está elegido.
struct ChipOpcion: View {
    let texto: String
    let elegido: Bool
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            Text(texto)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(elegido ? Tema.barra : Color.white)
                .padding(.horizontal, 14)
                .frame(height: 40)
                .background(elegido ? Tema.lima : Tema.panel)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .seleccionado(elegido)
    }
}

// extension agrega funciones a algo que ya existe. Estas sirven en cualquier vista.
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
        // Páginas sin los puntitos de abajo.
        return tabViewStyle(.page(indexDisplayMode: .never))
        #else
        return self
        #endif
    }

    // Esconde la barra de arriba.
    func sinBarraDeNavegacion() -> some View {
        #if SKIP || os(iOS)
        return toolbar(.hidden, for: .navigationBar)
        #else
        return self
        #endif
    }

    // Título chico en la barra de arriba.
    func tituloChico() -> some View {
        #if SKIP || os(iOS)
        return navigationBarTitleDisplayMode(.inline)
        #else
        return self
        #endif
    }

    /// Teclado de números, para precios.
    func campoNumero() -> some View {
        #if SKIP || os(iOS)
        return keyboardType(.numberPad)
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
    // La versión de Android está en TecladoAndroid.kt.
    cerrarTecladoAndroid()
    #elseif os(iOS)
    // En iPhone, pide al campo activo que deje de escribir.
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    #endif
}

/// "Continuar con Google": botón blanco, como pide Google, con su G dibujada en colores.
struct BotonGoogle: View {
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 10) {
                Text("G").font(.title3).fontWeight(.bold).foregroundStyle(Color(red: 0.26, green: 0.52, blue: 0.96))
                Text("Continuar con Google").fontWeight(.semibold).foregroundStyle(Color(red: 0.12, green: 0.12, blue: 0.12))
            }
            .frame(maxWidth: .infinity)
            .frame(height: Tema.altoCampo)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Continuar con Google")
    }
}

/// Mientras carga: filas grises que laten. Se siente más rápido que una ruedita girando.
struct Esqueleto: View {
    var filas: Int = 4
    @State private var claro: Bool = false

    var body: some View {
        VStack(spacing: 10) {
            ForEach(0..<filas, id: \.self) { _ in
                HStack(spacing: 12) {
                    Circle().fill(Tema.panel).frame(width: 44, height: 44)
                    VStack(alignment: .leading, spacing: 6) {
                        RoundedRectangle(cornerRadius: 4).fill(Tema.panel).frame(width: 140, height: 12)
                        RoundedRectangle(cornerRadius: 4).fill(Tema.panel).frame(width: 90, height: 10)
                    }
                    Spacer()
                }
                .padding(12)
                .background(Tema.panel.opacity(0.4))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .opacity(claro ? 1.0 : 0.5)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { claro = true }
        }
        .accessibilityLabel("Cargando")
    }
}
