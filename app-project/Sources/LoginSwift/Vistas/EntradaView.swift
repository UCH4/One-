import SwiftUI

/// Decide qué mostrar según la cuenta: ingreso, perfil inicial o la app.
struct EntradaView: View {
    @State private var sesion = Sesion()

    var body: some View {
        contenido
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Tema.fondo, ignoresSafeAreaEdges: .all)
            .environment(sesion)
            .environment(\.locale, Locale(identifier: "es_AR"))
            .tint(Tema.lima)
            .preferredColorScheme(.dark)
            .task { sesion.empezar() }
    }

    @ViewBuilder private var contenido: some View {
        switch sesion.estado {
        case .cargando:
            ProgressView()
        case .fuera:
            CuentaView()
        case .sinPerfil:
            PrimerPerfilView()
        case .sinConexion:
            VStack(spacing: 14) {
                Vacio(titulo: "No pudimos cargar tu perfil", detalle: "Revisá tu conexión a internet.")
                BotonPrincipal(texto: "Reintentar") { Task { await sesion.cargarPerfil() } }
                BotonSecundario(texto: "Cerrar sesión") { sesion.salir() }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        case .dentro:
            if let tienda = sesion.tienda { RaizView(tienda: tienda) }
        }
    }
}

/// Entrar o crear la cuenta con mail y contraseña.
struct CuentaView: View {
    @Environment(Sesion.self) var sesion
    @State private var solapa: Int = 0
    @State private var mail: String = ""
    @State private var clave: String = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("One").font(Tema.titular(56)).foregroundStyle(Tema.lima)
                    Text("Encontrá un partido cerca o los jugadores que te faltan.").foregroundStyle(Tema.tenue)
                }
                .padding(.top, 48)
                Solapas(nombres: ["Entrar", "Crear cuenta"], elegida: $solapa)
                VStack(spacing: 10) {
                    TextField("Mail", text: $mail, prompt: Text("Mail").foregroundStyle(Tema.tenue))
                        .campoMail()
                        .textFieldStyle(.plain)
                        .enCampo()
                    SecureField("Contraseña", text: $clave, prompt: Text("Contraseña").foregroundStyle(Tema.tenue))
                        .textFieldStyle(.plain)
                        .onSubmit { confirmar() }
                        .enCampo()
                }
                if solapa == 1 {
                    Text("La contraseña tiene que tener al menos 6 caracteres.").font(.footnote).foregroundStyle(Tema.tenue)
                }
                MensajeSesion()
                BotonPrincipal(texto: solapa == 0 ? "Entrar" : "Crear cuenta") { confirmar() }
                    .disabled(sesion.ocupada)
                if solapa == 0 {
                    Button {
                        if mail.isEmpty {
                            sesion.mensaje = "Escribí tu mail arriba y tocá de nuevo."
                        } else {
                            Task { await sesion.recuperarClave(mail: mail) }
                        }
                    } label: {
                        Text("Olvidé mi contraseña").fontWeight(.semibold).foregroundStyle(Tema.lima)
                            .frame(maxWidth: .infinity).frame(height: 44)
                    }
                    .buttonStyle(.plain)
                }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .onChange(of: solapa) { _, _ in sesion.mensaje = "" }
    }

    private func confirmar() {
        guard !mail.isEmpty, !clave.isEmpty else {
            sesion.mensaje = "Completá el mail y la contraseña."
            return
        }
        Task {
            if solapa == 0 {
                await sesion.entrar(mail: mail, clave: clave)
            } else {
                await sesion.crearCuenta(mail: mail, clave: clave)
            }
        }
    }
}

/// Lo mínimo para empezar, la primera vez que se entra.
struct PrimerPerfilView: View {
    @Environment(Sesion.self) var sesion
    @State private var nombre: String = ""
    @State private var puestos: [String: String] = [:]
    @State private var lugar: Lugar? = nil
    @State private var elegirZona: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Armá tu perfil").font(Tema.titular(36))
                    Text("Es lo que ven los demás cuando pedís sumarte.").foregroundStyle(Tema.tenue)
                }
                TextField("Nombre o apodo", text: $nombre, prompt: Text("Nombre o apodo").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .enCampo()
                PuestosView(puestos: puestos) { puestos = Puestos.tocar(puestos, $0, $1) }
                Button {
                    elegirZona = true
                } label: {
                    HStack {
                        Text("Tu zona").foregroundStyle(Color.white)
                        Spacer()
                        Text(zona).lineLimit(1).fontWeight(.semibold).foregroundStyle(Tema.lima)
                    }
                    .enCampo()
                }
                .buttonStyle(.plain)
                MensajeSesion()
                BotonPrincipal(texto: "Empezar") {
                    if nombre.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        sesion.mensaje = "Escribí tu nombre o apodo."
                    } else if lugar == nil {
                        sesion.mensaje = "Elegí por dónde jugás, así te mostramos partidos cerca."
                    } else {
                        Task { await sesion.completarPerfil(nombre: nombre, puestos: puestos, lugar: lugar) }
                    }
                }
                .disabled(sesion.ocupada)
                BotonSecundario(texto: "Cerrar sesión") { sesion.salir() }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .sheet(isPresented: $elegirZona) {
            ElegirZonaView(actual: lugar) { lugar = $0 }
        }
    }

    private var zona: String {
        guard let lugar else { return "Elegir" }
        return lugar.zona.isEmpty ? "Zona marcada" : lugar.zona
    }
}

struct MensajeSesion: View {
    @Environment(Sesion.self) var sesion

    var body: some View {
        if !sesion.mensaje.isEmpty {
            Text(sesion.mensaje).font(.subheadline).foregroundStyle(Tema.aviso)
        }
    }
}

extension View {
    /// Caja de los campos para escribir.
    func enCampo() -> some View {
        return padding(.horizontal, 14)
            .frame(maxWidth: .infinity)
            .frame(height: Tema.altoCampo)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
