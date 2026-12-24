import SwiftUI
#if !SKIP && canImport(UIKit)
import PhotosUI
#endif

/// Círculo con la foto de alguien, o sus iniciales si no tiene (o mientras carga).
struct Avatar: View {
    let uid: String
    let nombre: String
    var tamano: CGFloat = 56.0
    var version: Double = 0.0
    var borde: Color = Tema.lima

    var body: some View {
        AsyncImage(url: Fotos.direccion(uid, version: version)) { imagen in
            imagen.resizable().scaledToFill()
        } placeholder: {
            Text(iniciales)
                .font(Tema.titular(tamano * 0.4))
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Tema.panel)
        }
        .frame(width: tamano, height: tamano)
        .clipShape(Circle())
        .overlay(Circle().stroke(borde, lineWidth: 2))
    }

    private var iniciales: String {
        nombre.split(separator: " ").prefix(2).map { String($0.prefix(1)) }.joined().uppercased()
    }
}

/// En Configurar: elegir, cambiar o sacar la foto de perfil.
struct ElegirFotoView: View {
    @Environment(Tienda.self) var tienda
    @State private var mensaje: String = ""
    @State private var ocupada: Bool = false
    // El último mensaje fue bueno (se ve en lima) o un problema (en rojo).
    @State private var bien: Bool = false
    #if !SKIP && canImport(UIKit)
    @State private var elegida: PhotosPickerItem? = nil
    #endif

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 14) {
                Avatar(uid: tienda.perfil.id, nombre: tienda.perfil.nombre, tamano: 64.0, version: tienda.versionFoto)
                VStack(alignment: .leading, spacing: 6) {
                    botonElegir
                    Button("Sacar foto") { cambiar(nil) }.foregroundStyle(Tema.tenue).disabled(ocupada)
                }
            }
            Text(ocupada ? "Revisando la foto…" : (mensaje.isEmpty ? "La revisamos antes de mostrarla: nada de desnudos, violencia ni contenido ofensivo." : mensaje))
                .font(.footnote)
                .foregroundStyle(mensaje.isEmpty || ocupada ? Tema.tenue : (bien ? Tema.lima : Tema.aviso))
        }
    }

    @ViewBuilder private var botonElegir: some View {
        #if SKIP
        Button("Elegir foto") {
            elegirFotoAndroid { ruta in
                guard let ruta else { return }
                if let datos = try? Data(contentsOf: URL(fileURLWithPath: ruta)) { cambiar(datos) }
            }
        }
        .foregroundStyle(Tema.lima)
        .disabled(ocupada)
        #elseif canImport(UIKit)
        PhotosPicker(selection: $elegida, matching: .images) {
            Text("Elegir foto").foregroundStyle(Tema.lima)
        }
        .disabled(ocupada)
        .onChange(of: elegida) { _, nueva in
            guard let nueva else { return }
            Task {
                if let crudo = try? await nueva.loadTransferable(type: Data.self), let datos = Fotos.achicar(crudo) {
                    cambiar(datos)
                } else {
                    bien = false
                    mensaje = "No se pudo leer esa foto. Probá con otra."
                }
                elegida = nil
            }
        }
        #else
        EmptyView()
        #endif
    }

    /// nil saca la foto.
    private func cambiar(_ datos: Data?) {
        ocupada = true
        mensaje = ""
        Task {
            let problema: String? = datos == nil ? await tienda.sacarFoto() : await tienda.cambiarFoto(datos!)
            ocupada = false
            bien = problema == nil
            mensaje = problema ?? (datos == nil ? "Listo, sacamos tu foto." : "¡Listo! Ya se ve tu foto.")
        }
    }
}
