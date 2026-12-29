import SwiftUI
#if !SKIP && canImport(PhotosUI)
import PhotosUI
#endif

/// En el partido: el álbum de fotos. Lo ven y lo llenan solo los que jugaron, desde que empieza hasta 7 días después.
struct AlbumPartidoView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda
    @State private var subiendo: Bool = false
    @State private var mensaje: String = ""
    @State private var abierta: FotoPartido? = nil
    #if !SKIP && canImport(UIKit)
    @State private var elegida: PhotosPickerItem? = nil
    #endif

    var body: some View {
        let fotos = tienda.fotos(partido.id)
        let puedeSubir = FotoPartido.puedeSubir(partido)
        if tienda.jugue(partido) && (puedeSubir || !fotos.isEmpty) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Fotos del partido").font(.headline)
                    Spacer()
                    if !fotos.isEmpty { Text("\(fotos.count)").font(.footnote).foregroundStyle(Tema.tenue) }
                }
                if fotos.isEmpty {
                    Text("Subí las fotos del partido: las ven solo los que jugaron.").font(.footnote).foregroundStyle(Tema.tenue)
                } else {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                        ForEach(fotos) { foto in
                            Button { abierta = foto } label: {
                                AsyncImage(url: URL(string: foto.direccion)) { imagen in
                                    imagen.resizable().scaledToFill()
                                } placeholder: {
                                    Rectangle().fill(Tema.fondo)
                                }
                                .frame(height: 104)
                                .frame(maxWidth: .infinity)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                if puedeSubir { botonSubir }
                if subiendo {
                    Text("Revisando la foto…").font(.footnote).foregroundStyle(Tema.tenue)
                } else if !mensaje.isEmpty {
                    Text(mensaje).font(.footnote).foregroundStyle(Tema.aviso)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .animation(.easeInOut(duration: 0.2), value: fotos.count)
            .sheet(item: $abierta) { foto in
                FotoGrandeView(foto: foto, partido: partido)
            }
        }
    }

    @ViewBuilder private var botonSubir: some View {
        #if SKIP
        BotonSecundario(texto: "Subir una foto", fondo: Tema.fondo) {
            elegirFotoAndroid { ruta in
                guard let ruta else { return }
                if let datos = try? Data(contentsOf: URL(fileURLWithPath: ruta)) { subir(datos) }
            }
        }
        .disabled(subiendo)
        #elseif canImport(UIKit)
        PhotosPicker(selection: $elegida, matching: .images) {
            Text("Subir una foto")
                .font(.headline)
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Tema.fondo)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .disabled(subiendo)
        .onChange(of: elegida) { _, nueva in
            guard let nueva else { return }
            Task {
                if let crudo = try? await nueva.loadTransferable(type: Data.self), let datos = Fotos.achicar(crudo) {
                    subir(datos)
                } else {
                    mensaje = "No se pudo leer esa foto. Probá con otra."
                }
                elegida = nil
            }
        }
        #else
        EmptyView()
        #endif
    }

    private func subir(_ datos: Data) {
        subiendo = true
        mensaje = ""
        Task { @MainActor in
            mensaje = await tienda.subirFoto(datos, a: partido) ?? ""
            subiendo = false
        }
    }
}

/// Una foto en grande: compartir, borrar (si es mía o organizo) o reportar.
struct FotoGrandeView: View {
    let foto: FotoPartido
    let partido: Partido
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var cerrar

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                AsyncImage(url: URL(string: foto.direccion)) { imagen in
                    imagen.resizable().scaledToFit()
                } placeholder: {
                    Esqueleto(filas: 1)
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
                Text("Subida por \(foto.autorNombre)").font(.footnote).foregroundStyle(Tema.tenue)
                if let url = URL(string: foto.direccion) {
                    ShareLink(item: url) {
                        Text("Compartir").font(.headline).foregroundStyle(Tema.barra)
                            .frame(maxWidth: .infinity).frame(height: 50)
                            .background(Tema.lima).clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                if foto.autorId == tienda.perfil.id || tienda.esMio(partido) {
                    BotonSecundario(texto: "Borrar foto", color: Tema.aviso) {
                        Task { @MainActor in
                            await tienda.borrarFoto(foto, de: partido)
                            cerrar()
                        }
                    }
                } else {
                    BotonSecundario(texto: "Reportar foto", color: Tema.aviso) {
                        tienda.reportarFoto(foto, de: partido)
                        cerrar()
                    }
                }
                Spacer()
            }
            .padding(20)
            .foregroundStyle(Color.white)
            .background(Tema.fondo, ignoresSafeAreaEdges: .all)
            .navigationTitle("Foto")
            .tituloChico()
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cerrar") { cerrar() } } }
        }
    }
}

/// Modo demo: 4 "fotos" dibujadas y guardadas en el teléfono. Devuelve sus direcciones.
@MainActor func imagenesDemo() -> [String] {
    var urls: [String] = []
    #if !SKIP && canImport(UIKit)
    let colores: [[Color]] = [[Tema.lima, Tema.panel], [Tema.panel, Tema.barra], [Color.orange, Tema.fondo], [Tema.fondo, Tema.lima]]
    let emojis: [String] = ["⚽", "🥅", "🏆", "🙌"]
    for i in 0..<colores.count {
        let vista = ZStack {
            LinearGradient(colors: colores[i], startPoint: .topLeading, endPoint: .bottomTrailing)
            Text(emojis[i]).font(.system(size: 140))
        }.frame(width: 512, height: 512)
        let renderer = ImageRenderer(content: vista)
        renderer.scale = 1.0
        if let datos = renderer.uiImage?.jpegData(compressionQuality: 0.8) {
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("demo-foto-\(i).jpg")
            try? datos.write(to: url)
            urls.append(url.absoluteString)
        }
    }
    #endif
    return urls
}
