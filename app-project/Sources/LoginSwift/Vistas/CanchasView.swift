import SwiftUI

/// Directorio de canchas de la zona que se mira en el mapa.
struct CanchasView: View {
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) private var cerrar
    @Environment(\.openURL) private var abrirEnlace
    @State private var cargando: Cancha?

    var body: some View {
        let lista = tienda.canchas
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Canchas donde se juega cerca de \(tienda.filtros.lugar?.zona ?? tienda.perfil.zona), según los partidos que se arman en One.")
                        .font(.footnote).foregroundStyle(Tema.tenue)
                    if lista.isEmpty {
                        Vacio(titulo: "Todavía no hay canchas", detalle: "Cuando se armen partidos en la zona, sus canchas aparecen acá.")
                    }
                    ForEach(lista) { cancha in fila(cancha) }
                }
                .foregroundStyle(Color.white)
                .padding(16)
            }
            .background(Tema.fondo)
            .navigationTitle("Canchas")
            .task(id: lista.map { $0.id }.joined(separator: ",")) { await tienda.cargarDatosCanchas(lista) }
            .sheet(item: $cargando) { cancha in CargarDatosCancha(cancha: cancha, datos: tienda.datosCanchas[Canchas.idDatos(cancha.nombre)]) }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Listo") { cerrar() } }
            }
        }
    }

    private func fila(_ cancha: Cancha) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if cancha.patrocinio != nil {
                Text("PATROCINADO").font(.caption2).fontWeight(.bold).foregroundStyle(Tema.barra)
                    .padding(.horizontal, 8).padding(.vertical, 3).background(Tema.lima).clipShape(Capsule())
            }
            Text(cancha.nombre).font(.headline)
            Text("\(cancha.zona.isEmpty ? "" : cancha.zona + " · ")a \(distancia(cancha))").font(.footnote).foregroundStyle(Tema.tenue)
            if let patrocinio = cancha.patrocinio, !patrocinio.texto.isEmpty {
                Text(patrocinio.texto).font(.footnote)
            }
            datos(cancha)
            Text(resumen(cancha)).font(.footnote).fontWeight(.semibold).foregroundStyle(cancha.proximos > 0 ? Tema.lima : Tema.tenue)
            HStack(spacing: 10) {
                if cancha.proximos > 0 {
                    Button("Ver en el mapa") {
                        tienda.mirarEn(Lugar(nombre: cancha.nombre, detalle: "", zona: cancha.zona, punto: cancha.lugar))
                        cerrar()
                    }
                    .font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
                }
                Spacer()
                if let patrocinio = cancha.patrocinio, let url = URL(string: patrocinio.enlace) {
                    Button("Reservar") {
                        tienda.tocoPatrocinio(patrocinio)
                        abrirEnlace(url)
                    }
                    .font(.footnote).fontWeight(.bold).foregroundStyle(Tema.barra)
                    .padding(.horizontal, 14).padding(.vertical, 8).background(Tema.lima).clipShape(Capsule())
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .onAppear { if let patrocinio = cancha.patrocinio { tienda.vioPatrocinio(patrocinio) } }
    }

    @ViewBuilder
    private func datos(_ cancha: Cancha) -> some View {
        if let d = tienda.datosCanchas[Canchas.idDatos(cancha.nombre)] {
            VStack(alignment: .leading, spacing: 6) {
                if d.precioHora > 0 {
                    Text(Canchas.textoPrecio(d.precioHora)).font(.subheadline).fontWeight(.bold)
                }
                Text("Dato de la comunidad, actualizado \(Canchas.haceCuanto(d.actualizado))\(Canchas.viejos(d) ? " (puede estar viejo)" : "")")
                    .font(.caption).foregroundStyle(Tema.tenue)
                HStack(spacing: 10) {
                    if !d.telefono.isEmpty, let whatsapp = URL(string: "https://wa.me/\(d.telefono)"), let llamar = URL(string: "tel:+\(d.telefono)") {
                        Button("WhatsApp") { abrirEnlace(whatsapp) }
                            .font(.footnote).fontWeight(.bold).foregroundStyle(Tema.barra)
                            .padding(.horizontal, 12).padding(.vertical, 6).background(Tema.lima).clipShape(Capsule())
                        Button("Llamar") { abrirEnlace(llamar) }
                            .font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
                    }
                    Spacer()
                    Button("Corregir") { cargando = cancha }
                        .font(.caption).foregroundStyle(Tema.tenue)
                }
            }
        } else {
            Button("Sin teléfono ni precio todavía. ¿Lo sabés?") { cargando = cancha }
                .font(.footnote).foregroundStyle(Tema.lima)
        }
    }

    private func distancia(_ cancha: Cancha) -> String {
        let km = tienda.centro.distancia(a: cancha.lugar)
        return km < 1.0 ? "\(Int(km * 1000.0)) m" : "\(Int(km.rounded())) km"
    }

    private func resumen(_ cancha: Cancha) -> String {
        if cancha.proximos > 0 { return cancha.proximos == 1 ? "1 partido próximo" : "\(cancha.proximos) partidos próximos" }
        if cancha.jugados > 0 { return cancha.jugados == 1 ? "Se jugó 1 partido" : "Se jugaron \(cancha.jugados) partidos" }
        return "Todavía sin partidos en One"
    }
}

/// Hoja para cargar o corregir teléfono y precio de una cancha.
struct CargarDatosCancha: View {
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) private var cerrar
    let cancha: Cancha
    let datos: DatosCancha?
    @State private var telefono = ""
    @State private var precio = ""
    @State private var guardando = false
    @State private var error = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Teléfono o WhatsApp (ej. 11 5555 4444)", text: $telefono)
                        .campoNumero()
                    TextField("Precio por hora en pesos (ej. 30000)", text: $precio)
                        .campoNumero()
                } header: {
                    Text(cancha.nombre)
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        if !error.isEmpty { Text(error).foregroundStyle(Color.orange) }
                        Text("Lo ven todos los que usan One. Cargá solo datos reales; podés corregir una vez por semana.")
                    }
                }
            }
            .navigationTitle("Datos de la cancha")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { cerrar() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        guardando = true
                        Task {
                            let numero = Int(precio.filter { "0123456789".contains($0) }) ?? 0
                            let listo = await tienda.guardarDatosCancha(cancha, telefono: telefono, precio: numero)
                            guardando = false
                            if listo { cerrar() } else { error = tienda.aviso }
                        }
                    }
                    .disabled(guardando || (telefono.isEmpty && precio.isEmpty))
                }
            }
            .onAppear {
                if let datos {
                    telefono = datos.telefono
                    precio = datos.precioHora > 0 ? String(datos.precioHora) : ""
                }
            }
        }
    }
}
