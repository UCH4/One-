import SwiftUI

/// Explica qué se borra y pide la contraseña para confirmarlo.
struct BorrarCuentaView: View {
    @Environment(Tienda.self) var tienda
    @Environment(Sesion.self) var sesion
    @Environment(\.dismiss) var dismiss
    @State private var clave: String = ""

    // Hace falta internet y la contraseña, y que no se esté borrando ya.
    private var listo: Bool { !clave.isEmpty && !sesion.ocupada && !tienda.sinConexion }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Borrar mi cuenta").font(Tema.titular(28))
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Text("Cerrar").fontWeight(.semibold).foregroundStyle(Tema.lima).frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    // No se puede cerrar a mitad del borrado.
                    .disabled(sesion.ocupada)
                }
                Text("Se borran tu perfil, tus pedidos y tus mensajes. Dejás los partidos a los que te uniste, y los que creaste se cancelan.")
                Text("No se puede deshacer.").fontWeight(.semibold).foregroundStyle(Tema.aviso)
                Text("Para confirmar, escribí la contraseña de \(sesion.mail).").foregroundStyle(Tema.tenue)
                SecureField("Contraseña", text: $clave, prompt: Text("Contraseña").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .enCampo()
                if tienda.sinConexion {
                    Text("Necesitás internet para borrar la cuenta.").font(.footnote).foregroundStyle(Tema.aviso)
                }
                // Contraseña equivocada u otro problema.
                MensajeSesion()
                BotonSecundario(texto: sesion.ocupada ? "Borrando..." : "Borrar definitivamente", color: Tema.aviso) {
                    cerrarTeclado()
                    Task { await sesion.borrarCuenta(clave: clave) }
                }
                .disabled(!listo)
                .opacity(listo ? 1.0 : 0.5)
            }
            .padding(20)
        }
        .foregroundStyle(Color.white)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        // Evita cerrarla deslizando mientras borra.
        .interactiveDismissDisabled(sesion.ocupada)
    }
}
