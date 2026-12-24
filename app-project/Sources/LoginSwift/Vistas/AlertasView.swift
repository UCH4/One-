import SwiftUI

/// Mis alertas guardadas y el armado de una nueva.
struct AlertasView: View {
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) private var cerrar
    /// La que se está armando o editando. nil: se ve la lista.
    @State private var editando: Alerta? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let alerta = editando {
                        FormularioAlerta(alerta: alerta) { lista in
                            if let lista { tienda.guardarAlerta(lista) }
                            editando = nil
                        }
                    } else {
                        lista
                    }
                }
                .foregroundStyle(Color.white)
                .padding(16)
            }
            .background(Tema.fondo)
            .navigationTitle(editando == nil ? "Alertas" : "Nueva alerta")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Listo") { cerrar() } }
            }
        }
        // Si no tiene ninguna, arranca directo con una nueva armada con los filtros del mapa.
        .onAppear { if tienda.alertas.isEmpty { editando = tienda.alertaDesdeFiltros() } }
    }

    @ViewBuilder private var lista: some View {
        Text("Te avisamos apenas alguien arma un partido así en la zona, a unos 5 km. Hasta \(Alertas.maximo) alertas.")
            .font(.footnote).foregroundStyle(Tema.tenue)
        ForEach(tienda.alertas) { alerta in
            HStack(alignment: .top, spacing: 12) {
                Icono(nombre: "bell.fill", tamano: 20.0, color: Tema.lima)
                VStack(alignment: .leading, spacing: 4) {
                    Text(Alertas.descripcion(alerta)).fontWeight(.semibold)
                    Text("Cerca de \(alerta.zona)").font(.footnote).foregroundStyle(Tema.tenue)
                }
                Spacer()
                Button { tienda.borrarAlerta(alerta.id) } label: {
                    Image(systemName: "trash").foregroundStyle(Tema.aviso).frame(width: 36, height: 36)
                }
                .accessibilityLabel("Borrar alerta")
            }
            .padding(12)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .onTapGesture { editando = alerta }
        }
        if tienda.alertas.count < Alertas.maximo {
            BotonPrincipal(texto: "Nueva alerta") { editando = tienda.alertaDesdeFiltros() }
        }
    }
}

/// Elegir formato, días, horario y puesto. listo(nil) es cancelar.
struct FormularioAlerta: View {
    @State var alerta: Alerta
    let listo: (Alerta?) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Cerca de \(alerta.zona.isEmpty ? "tu zona" : alerta.zona) (unos 5 km). Para otra zona, buscala en el mapa antes de crear la alerta.")
                .font(.footnote).foregroundStyle(Tema.tenue)
            grupo("Formato") {
                chip("Cualquiera", alerta.formato == nil) { alerta.formato = nil; alerta.puesto = nil }
                ForEach(Formato.allCases) { formato in
                    chip("F\(formato.rawValue)", alerta.formato == formato.rawValue) {
                        alerta.formato = formato.rawValue
                        // El puesto tiene que existir en ese formato.
                        if let puesto = alerta.puesto, let p = Posicion(rawValue: puesto), !formato.posiciones.contains(p) { alerta.puesto = nil }
                    }
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Días").font(.headline)
                HStack(spacing: 6) {
                    ForEach(Alertas.ordenDias, id: \.self) { dia in
                        chip(String(Alertas.nombresDias[dia].prefix(2)), alerta.dias.contains(dia)) {
                            if alerta.dias.contains(dia) { alerta.dias.removeAll { $0 == dia } } else { alerta.dias.append(dia) }
                        }
                    }
                }
                Text(alerta.dias.isEmpty ? "Sin marcar: cualquier día." : "Solo los días marcados.").font(.caption).foregroundStyle(Tema.tenue)
            }
            grupo("Horario") {
                chip("Cualquiera", alerta.franja == nil) { alerta.franja = nil }
                chip("Mañana", alerta.franja == "m") { alerta.franja = "m" }
                chip("Tarde", alerta.franja == "t") { alerta.franja = "t" }
                chip("Noche", alerta.franja == "n") { alerta.franja = "n" }
            }
            if let numero = alerta.formato, let formato = Formato(rawValue: numero) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Que busque").font(.headline)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            chip("Cualquier puesto", alerta.puesto == nil) { alerta.puesto = nil }
                            ForEach(formato.posiciones) { posicion in
                                chip(posicion.nombre, alerta.puesto == posicion.rawValue) { alerta.puesto = posicion.rawValue }
                            }
                        }
                    }
                }
            }
            Text(Alertas.descripcion(alerta)).font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
            BotonPrincipal(texto: "Guardar alerta") { listo(alerta) }
            Button("Cancelar") { listo(nil) }.foregroundStyle(Tema.tenue).frame(maxWidth: .infinity)
        }
    }

    private func grupo<Contenido: View>(_ titulo: String, @ViewBuilder _ contenido: () -> Contenido) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titulo).font(.headline)
            HStack(spacing: 6) { contenido() }
        }
    }

    private func chip(_ texto: String, _ elegido: Bool, _ accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Text(texto)
                .font(.footnote).fontWeight(.semibold)
                .foregroundStyle(elegido ? Tema.barra : Color.white)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(elegido ? Tema.lima : Tema.panel)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
