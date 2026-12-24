import SwiftUI

/// Decide qué mostrar según la cuenta: ingreso, perfil inicial o la app.
struct EntradaView: View {
    // Se crea una vez y dura mientras la app está abierta.
    @State private var sesion = Sesion()

    var body: some View {
        contenido
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Tema.fondo, ignoresSafeAreaEdges: .all)
            // Comparte la sesión con todas las pantallas.
            .environment(sesion)
            // Fechas y números en español de Argentina.
            .environment(\.locale, Locale(identifier: "es_AR"))
            // Color de los controles del sistema.
            .tint(Tema.lima)
            // Siempre en modo oscuro, aunque el teléfono esté en claro.
            .preferredColorScheme(.dark)
            // Al abrir, revisa si ya hay una cuenta.
            .task { sesion.empezar() }
            // Un enlace de invitación (onefutbol://amigo/CODIGO) abrió la app.
            .onOpenURL { enlace in sesion.recibirEnlace(enlace.absoluteString) }
    }

    // @ViewBuilder permite devolver vistas distintas según el caso.
    @ViewBuilder private var contenido: some View {
        switch sesion.estado {
        // Esperando a Firebase: ruedita.
        case .cargando:
            ProgressView()
        // Sin cuenta: ingreso.
        case .fuera:
            CuentaView()
        // Con cuenta, pero sin perfil.
        case .sinPerfil:
            PrimerPerfilView()
        // No hubo conexión.
        case .sinConexion:
            VStack(spacing: 14) {
                Vacio(titulo: "No pudimos cargar tu perfil", detalle: "Revisá tu conexión a internet.")
                BotonPrincipal(texto: "Reintentar") { Task { await sesion.cargarPerfil() } }
                BotonSecundario(texto: "Cerrar sesión") { sesion.salir() }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        // Todo listo: la app.
        case .dentro:
            if let tienda = sesion.tienda { RaizView(tienda: tienda) }
        }
    }
}

/// Entrar o crear la cuenta con mail y contraseña.
struct CuentaView: View {
    @Environment(Sesion.self) var sesion
    // 0 es "Entrar" y 1 es "Crear cuenta".
    @State private var solapa: Int = 0
    // Lo que se va escribiendo.
    @State private var mail: String = ""
    @State private var clave: String = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    // Nombre de la app.
                    Text("One").font(Tema.titular(56)).foregroundStyle(Tema.lima)
                    Text("Encontrá un partido cerca o los jugadores que te faltan.").foregroundStyle(Tema.tenue)
                }
                .padding(.top, 48)
                Solapas(nombres: ["Entrar", "Crear cuenta"], elegida: $solapa)
                VStack(spacing: 10) {
                    // prompt es el texto gris de ejemplo.
                    TextField("Mail", text: $mail, prompt: Text("Mail").foregroundStyle(Tema.tenue))
                        .campoMail()
                        .textFieldStyle(.plain)
                        .enCampo()
                    // SecureField tapa lo que se escribe.
                    SecureField("Contraseña", text: $clave, prompt: Text("Contraseña").foregroundStyle(Tema.tenue))
                        .textFieldStyle(.plain)
                        // La tecla de confirmar hace lo mismo que el botón.
                        .onSubmit { confirmar() }
                        .enCampo()
                }
                // La ayuda solo se ve al crear la cuenta.
                if solapa == 1 {
                    Text("La contraseña tiene que tener al menos 6 caracteres.").font(.footnote).foregroundStyle(Tema.tenue)
                }
                // Errores de Firebase, si hay.
                MensajeSesion()
                BotonPrincipal(texto: solapa == 0 ? "Entrar" : "Crear cuenta") { confirmar() }
                    // No se puede tocar mientras espera.
                    .disabled(sesion.ocupada)
                // Google: sirve para entrar y para crear la cuenta.
                HStack(spacing: 10) {
                    Rectangle().fill(Tema.linea).frame(height: 1)
                    Text("o").font(.footnote).foregroundStyle(Tema.tenue)
                    Rectangle().fill(Tema.linea).frame(height: 1)
                }
                BotonGoogle { Task { await sesion.entrarConGoogle() } }
                    .disabled(sesion.ocupada)
                // Para curiosear antes de crear la cuenta (o al llegar por el link de un partido).
                Button {
                    Task { await sesion.mirarSinCuenta() }
                } label: {
                    Text("Mirar partidos sin cuenta").fontWeight(.semibold).foregroundStyle(Tema.lima)
                        .frame(maxWidth: .infinity).frame(height: 44)
                }
                .buttonStyle(.plain)
                .disabled(sesion.ocupada)
                if solapa == 0 {
                    Button {
                        // Para cambiar la contraseña hace falta el mail.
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
        // Al cambiar de solapa, borra el mensaje anterior.
        .onChange(of: solapa) { _, _ in sesion.mensaje = "" }
    }

    // Revisa los campos y llama a Firebase.
    private func confirmar() {
        // ! es "no". Los dos tienen que tener algo escrito.
        guard !mail.isEmpty, !clave.isEmpty else {
            sesion.mensaje = "Completá el mail y la contraseña."
            return
        }
        Task {
            // Según la solapa, entra o crea la cuenta.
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
    // Lo que va completando la persona.
    @State private var nombre: String = ""
    @State private var puestos: [String: String] = [:]
    @State private var lugar: Lugar? = nil
    // true abre la ventana para elegir la zona.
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
                // $0 y $1 son lo que manda la vista: el formato y el puesto.
                PuestosView(puestos: puestos) { puestos = Puestos.tocar(puestos, $0, $1) }
                // Botón que abre la elección de zona.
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
                // Las reglas de convivencia, que piden las tiendas antes de dejar publicar.
                Text("Al empezar confirmás que tenés 13 años o más y aceptás las reglas de One: nada de insultos, acoso, discriminación ni contenido ofensivo. Podés reportar o bloquear a cualquiera, y revisamos los reportes en menos de 24 horas. Quien no cumple pierde la cuenta.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                HStack(spacing: 16) {
                    if let url = URL(string: Tienda.terminos) { Link("Términos", destination: url) }
                    if let url = URL(string: Tienda.privacidad) { Link("Privacidad", destination: url) }
                }
                .font(.footnote)
                .foregroundStyle(Tema.lima)
                MensajeSesion()
                // Revisa que no falte nada y guarda.
                BotonPrincipal(texto: "Empezar") {
                    if nombre.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        sesion.mensaje = "Escribí tu nombre o apodo."
                    } else if Moderacion.ofensivo(nombre) {
                        sesion.mensaje = Moderacion.aviso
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
        // sheet es la ventana que sube desde abajo.
        .sheet(isPresented: $elegirZona) {
            ElegirZonaView(actual: lugar) { lugar = $0 }
        }
    }

    // Texto de la zona elegida.
    private var zona: String {
        guard let lugar else { return "Elegir" }
        return lugar.zona.isEmpty ? "Zona marcada" : lugar.zona
    }
}

// Mensaje de la cuenta, en rojo claro.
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
    /// Dentro de un recuadro (Tema.panel), con fondo: Tema.fondo.
    func enCampo(fondo: Color = Tema.panel) -> some View {
        return padding(.horizontal, 14)
            .frame(maxWidth: .infinity)
            .frame(height: Tema.altoCampo)
            .background(fondo)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
