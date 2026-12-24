import SwiftUI

/// Menú para agregar de amigo, reportar o bloquear a alguien. Para uno mismo no aparece.
struct MenuModeracion: View {
    // A quién.
    let usuarioId: String
    let nombre: String
    // Dónde se lo vio: "partido:ID", "chat:ID" o "torneo:ID".
    let contexto: String
    // Texto del botón. Vacío muestra tres puntos.
    var etiqueta: String = ""
    /// Ofrece "Ver perfil" (no, si ya se está en su perfil).
    var conVerPerfil: Bool = true
    @Environment(Tienda.self) var tienda
    @State private var reportando: Bool = false
    @State private var confirmarBloqueo: Bool = false

    var body: some View {
        if !usuarioId.isEmpty && usuarioId != tienda.perfil.id {
            Menu {
                if conVerPerfil { Button("Ver perfil de \(nombre)") { tienda.verJugador(usuarioId, nombre: nombre) } }
                Button(tienda.esAmigo(usuarioId) ? "Sacar de amigos" : "Agregar a amigos") { tienda.alternarAmigo(usuarioId, nombre: nombre) }
                Button("Reportar a \(nombre)") { reportando = true }
                if tienda.bloqueado(usuarioId) {
                    Button("Desbloquear a \(nombre)") { tienda.desbloquear(usuarioId) }
                } else {
                    Button("Bloquear a \(nombre)", role: .destructive) { confirmarBloqueo = true }
                }
            } label: {
                if etiqueta.isEmpty {
                    Image(systemName: "ellipsis")
                        .foregroundStyle(Tema.tenue)
                        .frame(width: 40, height: 40)
                } else {
                    Text(etiqueta).font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
                }
            }
            .accessibilityLabel("Opciones para \(nombre)")
            .sheet(isPresented: $reportando) {
                ReportarView(usuarioId: usuarioId, nombre: nombre, contexto: contexto)
            }
            .confirmationDialog("¿Bloquear a \(nombre)?", isPresented: $confirmarBloqueo, titleVisibility: .visible) {
                Button("Bloquear", role: .destructive) { tienda.bloquear(usuarioId, nombre: nombre) }
                Button("Volver", role: .cancel) { }
            } message: {
                Text("Dejás de ver sus partidos, torneos y mensajes, y no puede pedirte lugar. No se le avisa.")
            }
        }
    }
}

/// Ventana para contar qué pasó.
struct ReportarView: View {
    let usuarioId: String
    let nombre: String
    let contexto: String
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var dismiss
    @State private var motivo: MotivoReporte? = nil
    @State private var detalle: String = ""
    @State private var bloquearTambien: Bool = true
    // true después de mandarlo: muestra el agradecimiento.
    @State private var enviado: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if enviado {
                    Text("Gracias").font(Tema.titular(32))
                    Text("Revisamos cada reporte en menos de 24 horas. Si no cumple las reglas, se le saca la cuenta.")
                        .foregroundStyle(Tema.tenue)
                    BotonPrincipal(texto: "Listo") { dismiss() }
                } else {
                    formulario
                }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
    }

    @ViewBuilder private var formulario: some View {
        Text("Reportar a \(nombre)").font(Tema.titular(32))
        Text("No se le avisa quién lo reportó.").foregroundStyle(Tema.tenue)
        Text("¿Qué pasó?").font(.headline)
        // Una fila por motivo; la elegida lleva la tilde.
        ForEach(MotivoReporte.allCases) { opcion in
            Button {
                motivo = opcion
            } label: {
                HStack {
                    Text(opcion.nombre).foregroundStyle(Color.white)
                    Spacer()
                    if motivo == opcion {
                        Image(systemName: "checkmark").foregroundStyle(Tema.lima)
                    }
                }
                .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
        }
        TextField("Contanos más (opcional)", text: $detalle, prompt: Text("Contanos más (opcional)").foregroundStyle(Tema.tenue))
            .textFieldStyle(.plain)
            .enCampo()
        Toggle("Bloquear también", isOn: $bloquearTambien)
            .tint(Tema.lima)
        BotonPrincipal(texto: "Enviar reporte", activo: motivo != nil && !tienda.sinConexion) {
            guard let motivo else { return }
            tienda.reportar(usuarioId, nombre: nombre, motivo: motivo, detalle: detalle, contexto: contexto)
            if bloquearTambien && !tienda.bloqueado(usuarioId) { tienda.bloquear(usuarioId, nombre: nombre) }
            enviado = true
        }
        BotonSecundario(texto: "Volver") { dismiss() }
    }
}
