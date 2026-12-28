import SwiftUI

/// Anillo de progreso de un logro, con su ícono en el medio. Completo: lleno y en lima.
struct AnilloLogro: View {
    let logro: Logro
    var tamano: Double = 64.0

    var body: some View {
        let grosor = tamano * 0.09
        ZStack {
            Circle().fill(logro.completo ? Tema.lima.opacity(0.18) : Tema.barra)
            Circle().stroke(Tema.linea, lineWidth: grosor)
            Circle()
                .trim(from: 0.0, to: logro.progreso)
                .stroke(Tema.lima, style: StrokeStyle(lineWidth: grosor, lineCap: .round))
                .rotationEffect(.degrees(-90.0))
            Icono(nombre: logro.icono, tamano: tamano * 0.36, color: logro.completo ? Tema.lima : Tema.tenue)
        }
        // El trazo va mitad afuera del círculo: el margen evita que se corte.
        .padding(grosor * 0.5)
        .frame(width: tamano, height: tamano)
        .accessibilityLabel("\(logro.nombre): \(logro.cuenta)")
    }
}

/// Anillo grande con el total: cuántos logros completó y su puntaje.
struct AnilloTotal: View {
    let completos: Int
    let total: Int
    let puntaje: Int

    var body: some View {
        ZStack {
            Circle().stroke(Tema.linea, lineWidth: 8.0)
            Circle()
                .trim(from: 0.0, to: total == 0 ? 0.0 : Double(completos) / Double(total))
                .stroke(Tema.lima, style: StrokeStyle(lineWidth: 8.0, lineCap: .round))
                .rotationEffect(.degrees(-90.0))
            VStack(spacing: 0) {
                Text("\(completos)/\(total)").font(Tema.titular(22)).foregroundStyle(Color.white)
                Text("\(puntaje) pts").font(.caption2).fontWeight(.bold).foregroundStyle(Tema.lima)
            }
        }
        .padding(4.0)
        .frame(width: 84.0, height: 84.0)
    }
}

/// En el perfil: el total y los tres logros más cerca de completarse.
struct ResumenLogros: View {
    @Environment(Tienda.self) var tienda
    @State private var viendoTodos: Bool = false

    var body: some View {
        let lista = tienda.logros
        let completos = lista.filter { $0.completo }.count
        let nuevos = Logros.nuevos(lista, vistos: tienda.logrosVistos)
        // Botón (y no onTapGesture): en Android el toque genérico se quedaba con el dedo y trababa el scroll del perfil.
        Button { viendoTodos = true } label: {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Logros").font(.headline)
                Spacer()
                Text("Ver todos").font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
            }
            if let nuevo = nuevos.first {
                HStack(spacing: 8) {
                    Icono(nombre: Icono.trofeo, tamano: 16.0, color: Tema.barra)
                    Text(nuevos.count == 1 ? "¡Desbloqueaste \(nuevo.nombre)! +\(nuevo.puntos) pts" : "¡Desbloqueaste \(nuevos.count) logros!")
                        .font(.footnote).fontWeight(.bold).foregroundStyle(Tema.barra)
                    Spacer()
                }
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Tema.lima)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            HStack(spacing: 14) {
                AnilloTotal(completos: completos, total: lista.count, puntaje: Logros.puntaje(lista))
                ForEach(Array(Logros.proximos(lista).prefix(3))) { logro in
                    VStack(spacing: 4) {
                        AnilloLogro(logro: logro, tamano: 52.0)
                        Text(logro.cuenta).font(.caption2).foregroundStyle(Tema.tenue)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(14)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .foregroundStyle(Color.white)
        }
        .buttonStyle(.plain)
        // Al salir del perfil, los nuevos quedan festejados.
        .onDisappear { tienda.festejarLogros() }
        .task { await tienda.actualizarTraidos() }
        .sheet(isPresented: $viendoTodos) { LogrosView() }
    }
}

/// Todos los logros en grilla, cada uno con su anillo.
struct LogrosView: View {
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) private var cerrar

    var body: some View {
        let lista = tienda.logros
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    AnilloTotal(completos: lista.filter { $0.completo }.count, total: lista.count, puntaje: Logros.puntaje(lista))
                        .padding(.top, 8)
                    let filas = Logros.enFilas(lista, de: 3)
                    ForEach(0..<filas.count, id: \.self) { i in
                        HStack(alignment: .top, spacing: 10) {
                            ForEach(filas[i]) { logro in celda(logro) }
                            // Relleno para que la última fila quede alineada con las demás.
                            ForEach(0..<(3 - filas[i].count), id: \.self) { _ in Color.clear.frame(height: 1.0).frame(maxWidth: .infinity) }
                        }
                    }
                }
                .padding(16)
            }
            .background(Tema.fondo)
            .navigationTitle("Logros")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Listo") { cerrar() } }
            }
        }
    }

    private func celda(_ logro: Logro) -> some View {
        VStack(spacing: 6) {
            AnilloLogro(logro: logro, tamano: 68.0)
            Text(logro.nombre).font(.footnote).fontWeight(.semibold).foregroundStyle(Color.white).multilineTextAlignment(.center)
            Text(logro.texto).font(.caption2).foregroundStyle(Tema.tenue).multilineTextAlignment(.center).lineLimit(3)
            Text(logro.completo ? "+\(logro.puntos) pts" : "\(logro.cuenta) · \(logro.puntos) pts")
                .font(.caption2).fontWeight(.bold).foregroundStyle(logro.completo ? Tema.lima : Tema.tenue)
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }
}
