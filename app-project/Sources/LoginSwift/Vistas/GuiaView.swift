import SwiftUI

/// Guía interactiva: en cada paso se prueba lo que hace la app, con datos de ejemplo que no se guardan.
/// Sale la primera vez y se vuelve a abrir desde Configurar.
struct BienvenidaView: View {
    let cerrar: () -> Void
    @State private var paso: Int = 0
    // Lo que va tocando la persona en cada demo.
    @State private var puestoPedido: Posicion? = nil
    @State private var soloYo: Bool = false
    @State private var amigo: Int = 0
    @State private var venis: Int = 0
    @State private var votado: Int = -1
    @State private var validado: Bool = false

    private let total = 6

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Paso \(paso + 1) de \(total)").font(.footnote).foregroundStyle(Tema.tenue)
                Spacer()
                if paso < total - 1 {
                    Button("Saltear") { cerrar() }.foregroundStyle(Tema.tenue)
                }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    contenido
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            HStack(spacing: 8) {
                ForEach(0..<total, id: \.self) { i in
                    Capsule().fill(i <= paso ? Tema.lima : Tema.panel).frame(height: 4)
                }
            }
            HStack(spacing: 8) {
                if paso > 0 {
                    BotonSecundario(texto: "Atrás") { paso -= 1 }
                }
                BotonPrincipal(texto: paso < total - 1 ? "Siguiente" : "Empezar a jugar") {
                    if paso < total - 1 { paso += 1 } else { cerrar() }
                }
            }
        }
        .foregroundStyle(Color.white)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
    }

    @ViewBuilder private var contenido: some View {
        switch paso {
        case 0: buscar
        case 1: crear
        case 2: amigos
        case 3: confirmar
        case 4: despues
        default: comunidad
        }
    }

    private func encabezado(_ icono: String, _ titulo: String, _ texto: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Icono(nombre: icono, tamano: 40.0, color: Tema.lima)
            Text(titulo).font(Tema.titular(30))
            Text(texto).foregroundStyle(Tema.tenue)
        }
    }

    /// Recuadro con la respuesta de la demo.
    private func respuesta(_ texto: String, ok: Bool = true) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: ok ? "checkmark.circle.fill" : "info.circle.fill").foregroundStyle(ok ? Tema.lima : Tema.tenue)
            Text(texto).font(.subheadline)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func probalo(_ texto: String) -> some View {
        Text("Probalo: " + texto).font(.subheadline).fontWeight(.semibold).foregroundStyle(Tema.lima)
    }

    // 1. Buscar y pedir lugar.
    @ViewBuilder private var buscar: some View {
        encabezado("map.fill", "Encontrá un partido", "En el Mapa ves los partidos de tu zona a los que les falta gente. Entrás a uno y pedís lugar en el puesto que jugás.")
        probalo("tocá un puesto de la cancha.")
        CanchaView(formato: .cinco, elegida: puestoPedido) { puestoPedido = $0 }
            .frame(height: 230)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        if let puestoPedido {
            respuesta("Pediste lugar de \(puestoPedido.nombre.lowercased()). Te avisamos cuando el organizador te acepte. Si el puesto está lleno, quedás de suplente.")
        }
    }

    // 2. Crear un partido.
    @ViewBuilder private var crear: some View {
        encabezado("plus.circle.fill", "¿Te falta gente? Publicalo", "En Crear elegís cancha, día y qué puestos buscás. Vos ocupás tu puesto y te llegan los pedidos.")
        probalo("prendé \"Estoy solo yo\".")
        VStack(alignment: .leading, spacing: 8) {
            Toggle("Estoy solo yo", isOn: $soloYo).tint(Tema.lima)
            let faltan = soloYo ? Formato.cinco.faltan(equipos: 2, sinContar: .ala) : [Posicion: Int]()
            ForEach(Formato.cinco.posiciones) { posicion in
                HStack {
                    Text(posicion.nombre)
                    Spacer()
                    Text("\(faltan[posicion] ?? 0)").font(.headline).foregroundStyle((faltan[posicion] ?? 0) > 0 ? Tema.lima : Tema.tenue)
                }
            }
        }
        .padding(12)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        respuesta(soloYo ? "Se busca el equipo entero menos tu puesto (acá, ala). Bajá lo que ya tengas cubierto." : "Arranca todo en 0: sumá solo lo que te falta.", ok: soloYo)
    }

    // 3. Amigos.
    @ViewBuilder private var amigos: some View {
        encabezado("person.2.fill", "Sumá a tus amigos", "Al crear, elegís un puesto y a quién: si ya juega le guardás el lugar; si lo invitás, le llega primero el aviso.")
        probalo("elegí qué hacer con Juan, que ataja.")
        HStack(spacing: 8) {
            BotonSecundario(texto: "Ya juega", color: amigo == 1 ? Tema.lima : Color.white) { amigo = 1 }
            BotonSecundario(texto: "Invitar", color: amigo == 2 ? Tema.lima : Color.white) { amigo = 2 }
            BotonSecundario(texto: "Sin la app", color: amigo == 3 ? Tema.lima : Color.white) { amigo = 3 }
        }
        if amigo == 1 {
            respuesta("El arco queda guardado para Juan. Le llega el partido a su cuenta y lo confirma con un toque.")
        } else if amigo == 2 {
            respuesta("A Juan le llega el aviso antes que a nadie, pero el arco sigue abierto: si tarda, lo puede tomar otro.")
        } else if amigo == 3 {
            respuesta("Lo anotás con su nombre: ocupa el arco y no le llega nada. Cuando se baje la app, pasale tu enlace de amigo.")
        }
    }

    // 4. ¿Venís?
    @ViewBuilder private var confirmar: some View {
        encabezado("bell.fill", "¿Venís?", "Un día antes te preguntamos si vas. El organizador ve quién confirmó. Bajarte a último momento baja tu reputación.")
        probalo("respondé.")
        HStack(spacing: 8) {
            BotonPrincipal(texto: "Voy") { venis = 1 }
            BotonSecundario(texto: "No puedo", color: Tema.aviso) { venis = 2 }
        }
        if venis == 1 {
            respuesta("Listo: aparecés con una tilde en la lista de los que juegan.")
        } else if venis == 2 {
            respuesta("Te bajás y tu lugar queda libre para un suplente. Avisá con tiempo: con menos de 3 horas queda anotado.", ok: false)
        }
    }

    // 5. Después del partido.
    @ViewBuilder private var despues: some View {
        encabezado(Icono.trofeo, "Después del partido", "El organizador carga el resultado y los goles. Los que jugaron lo validan: así nadie inventa. Y todos votan a la figura.")
        probalo("votá a la figura y validá el 5 a 3.")
        VStack(alignment: .leading, spacing: 4) {
            ForEach(0..<3, id: \.self) { i in
                Button {
                    votado = i
                } label: {
                    HStack {
                        Text(["Juan", "Caro", "Nico"][i]).foregroundStyle(Color.white)
                        Spacer()
                        Image(systemName: votado == i ? "star.fill" : "star").foregroundStyle(Tema.lima)
                    }
                    .frame(minHeight: 40)
                    .tocableEntero()
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        HStack(spacing: 10) {
            Text("Claros  5 - 3  Oscuros").font(.headline)
            Spacer()
            Button(validado ? "Validado" : "Es correcto") { validado = true }
                .foregroundStyle(Tema.lima)
                .fontWeight(.semibold)
        }
        if votado >= 0 || validado {
            respuesta("Queda en tu historial: cancha, goles, quiénes jugaron y la figura. Cuenta cuando lo validan dos de los que fueron.")
        }
    }

    // 6. Grupos, torneos y más.
    @ViewBuilder private var comunidad: some View {
        encabezado("person.crop.circle.fill", "Los de siempre", "Armá un grupo con tu gente: chat propio y partidos que solo ven ustedes. También hay torneos, equipos parejos automáticos y quién pagó.")
        respuesta("Podés volver a ver esta guía cuando quieras desde Perfil, Configurar.")
    }
}

/// Qué hay de nuevo en esta versión. Sale una vez, al abrir la app después de actualizar.
struct NovedadesView: View {
    let novedades: [LoNuevo]
    let verGuia: () -> Void
    let cerrar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Novedades").font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
            Text("Lo nuevo de One").font(Tema.titular(34))
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(novedades, id: \.self) { novedad in
                        HStack(alignment: .top, spacing: 14) {
                            Icono(nombre: novedad.icono, tamano: 24.0, color: Tema.lima)
                                .frame(width: 44, height: 44)
                                .background(Tema.panel)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(novedad.titulo).font(.headline)
                                Text(novedad.texto).font(.subheadline).foregroundStyle(Tema.tenue)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            BotonPrincipal(texto: "¡Vamos!") { cerrar() }
            BotonSecundario(texto: "Probarlo en la guía") { verGuia() }
        }
        .foregroundStyle(Color.white)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
    }
}
