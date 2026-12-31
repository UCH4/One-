import Testing
import Foundation
@testable import LoginSwift

@MainActor @Suite struct LoginSwiftTests {

    private func tienda() -> Tienda {
        Tienda(almacen: AlmacenEnMemoria())
    }

    @Test func noMuestraPartidosPropiosNiPedidos() throws {
        let t = tienda()
        t.filtros = Filtros()
        let ids = t.disponibles().map { $0.id }
        #expect(!ids.contains("p1"))
        #expect(!ids.contains("p2"))
        #expect(!ids.contains("p7"))
        #expect(ids.contains("p3"))
        #expect(ids.count == 4)
    }

    @Test func filtraPorFormatoPosicionPuestoYHorario() throws {
        let t = tienda()
        t.filtros = Filtros(formato: Formato.once)
        #expect(t.disponibles().map { $0.id } == ["p5"])
        t.filtros = Filtros(posicion: Posicion.arquero)
        #expect(t.disponibles().allSatisfy { t.libres($0, Posicion.arquero) > 0 })
        #expect(!t.disponibles().isEmpty)
        t.filtros = Filtros(franja: FiltroFranja.manana)
        #expect(t.disponibles().map { $0.id } == ["p5"])
        t.filtros = Filtros(dia: FiltroDia.manana)
        #expect(t.disponibles().map { $0.id } == ["p3", "p4"])
        t.filtros = Filtros(paraMi: true)
        #expect(t.disponibles().isEmpty)
        t.tocarPuesto(Formato.cinco, Posicion.arquero)
        #expect(t.disponibles().map { $0.id } == ["p3"])
    }

    @Test func elMapaMuestraTodoDesdeElLugarElegido() throws {
        let t = tienda()
        let ids = t.enMapa().map { $0.id }
        #expect(ids.count == 7)
        #expect(ids.contains("p7"))
        t.filtros.lugar = Lugar(nombre: "Núñez", detalle: "", zona: "Núñez", punto: Coordenada(latitud: -34.5453, longitud: -58.4634))
        #expect(t.enMapa().first?.id == "p5")
    }

    @Test func lasPosicionesDependenDelFormato() throws {
        #expect(Posicion.buscar("", en: Formato.cinco) == Formato.cinco.posiciones)
        #expect(Posicion.buscar("", en: Formato.once) == Formato.once.posiciones)
        // "Defensor" quedó de una versión vieja: no está en ningún formato y no tiene que aparecer.
        #expect(!Posicion.buscar("", en: nil).contains(Posicion.defensor))
        #expect(Posicion.buscar("", en: nil).contains(Posicion.enganche))
        // Coincide sin acentos ni mayúsculas, y no inventa opciones.
        #expect(Posicion.buscar("LATERAL", en: Formato.once) == [Posicion.lateralDerecho, Posicion.lateralIzquierdo])
        #expect(Posicion.buscar("lateral", en: Formato.cinco).isEmpty)
        #expect(Posicion.arquero.formatos == "Fútbol 5, 7 y 11")
        #expect(Posicion.pivot.formatos == "Fútbol 5")
        // Al cambiar de formato se va el puesto que no existe ahí, y queda el que sí.
        let t = tienda()
        t.filtros.posicion = Posicion.enganche
        t.filtrarFormato(Formato.cinco)
        #expect(t.filtros.posicion == nil)
        t.filtros.posicion = Posicion.arquero
        t.filtrarFormato(Formato.once)
        #expect(t.filtros.posicion == Posicion.arquero)
    }

    @Test func laListaDeLocalidadesSeFiltraEscribiendo() throws {
        #expect(Localidades.partidos(de: "Buenos Aires", con: "almirante") == ["Almirante Brown"])
        #expect(Localidades.partidos(de: "Buenos Aires", con: "zzqq").isEmpty)
        #expect(Localidades.de("Almirante Brown", en: "Buenos Aires", con: "burz").map { $0.nombre } == ["Burzaco"])
        #expect(Localidades.de("Almirante Brown", en: "Buenos Aires", con: "palermo").isEmpty)
    }

    @Test func sinConexionSoloSePuedeMirar() throws {
        let t = tienda()
        let creados = t.creados.count
        let unidos = t.unidos.count
        let libre = try #require(t.disponibles().first)
        let puesto = try #require(t.posicionesLibres(libre).first)
        let pedido = try #require(t.pedidosPorResponder.first)
        t.cambiarConexion(false)
        t.crear(formato: Formato.cinco, direccion: "Cancha", zona: "Centro", lugar: Coordenada.inicial, fecha: Date().addingTimeInterval(3600.0), cupos: [Cupo(posicion: Posicion.ala, cantidad: 1)], precio: 0, nota: "", semanas: 1, puesto: nil, privado: false, equipos: [String](), grupoId: "", reservados: [:], invitados: [:], nivel: Nivel.intermedio, tipo: TipoPartido.abierto, alias: "", esperaAutomatica: false, fijo: false)
        t.pedirLugar(libre.id, posicion: puesto)
        #expect(!t.responder(pedido.id, aceptar: true))
        #expect(!t.aviso.isEmpty)
        // Los creados y los unidos se siguen viendo, sin cambios.
        #expect(t.creados.count == creados)
        #expect(t.unidos.count == unidos)
        // Al volver, se puede de nuevo.
        t.cambiarConexion(true)
        t.pedirLugar(libre.id, posicion: puesto)
        #expect(t.unidos.count == unidos + 1)
    }

    @Test func cadaFormatoTieneSusPuestos() throws {
        #expect(Formato.cinco.posiciones.count == 4)
        #expect(Formato.siete.posiciones.count == 6)
        #expect(Formato.once.posiciones.count == 11)
        var puestos = Puestos.tocar([:], Formato.cinco, Posicion.arquero)
        puestos = Puestos.tocar(puestos, Formato.once, Posicion.delantero)
        #expect(Puestos.leer(puestos, Formato.cinco) == Posicion.arquero)
        #expect(Puestos.leer(puestos, Formato.once) == Posicion.delantero)
        #expect(Puestos.leer(puestos, Formato.siete) == nil)
        #expect(Puestos.leer(Puestos.tocar(puestos, Formato.cinco, Posicion.arquero), Formato.cinco) == nil)
    }

    @Test func leeLosPerfilesViejos() throws {
        let viejo = try #require(Fichas.perfil("x", ["nombre": "Ana", "posicion": "mediocampista", "zona": "Palermo"]))
        #expect(viejo.puesto(Formato.cinco) == Posicion.ala)
        #expect(viejo.puesto(Formato.once) == Posicion.volanteCentral)
        #expect(viejo.punto == Coordenada.inicial)
    }

    @Test func estaTodaLaProvincia() throws {
        // Todo el país: la Ciudad y Buenos Aires primero, y las 24 jurisdicciones.
        #expect(Localidades.provincias.count == 24)
        #expect(Localidades.provincias.first == "Ciudad de Buenos Aires")
        #expect(Localidades.partidos(de: "Buenos Aires").count == 135)
        #expect(Localidades.buscar("villa carlos paz").first?.provincia == "Córdoba")
        #expect(Localidades.buscar("llavallol").first?.partido == "Lomas de Zamora")
        #expect(Localidades.buscar("turde").first?.nombre == "Turdera")
        #expect(Localidades.buscar("nunez").first?.nombre == "Núñez")
        #expect(Localidades.de("Lomas de Zamora", en: "Buenos Aires").contains(where: { $0.nombre == "Banfield" }))
        #expect(Localidades.buscar("x").isEmpty)
        let adrogue = Coordenada(latitud: -34.7985, longitud: -58.3920)
        #expect(Localidades.precisar("Almirante Brown", en: adrogue) == "Adrogué")
        #expect(Localidades.precisar("Palermo", en: adrogue) == "Palermo")
        #expect(Localidades.precisar("Gran Buenos Aires", en: adrogue) == "Adrogué")
        // Ahora también hay localidades de Córdoba: ya no queda vacío.
        #expect(!Localidades.precisar("", en: Coordenada(latitud: -31.4, longitud: -64.2)).isEmpty)
        #expect(Localidades.precisar("Malvinas Argentinas", en: adrogue) == "Malvinas Argentinas")
    }

    @Test func leeEnlacesDeGoogleMaps() throws {
        let cancha = Coordenada(latitud: -34.5768, longitud: -58.4205)
        let largo = "https://www.google.com/maps/place/Cancha+del+Parque/@-34.6,-58.5,17z/data=!3m1!8m2!3d-34.5768!4d-58.4205!16s"
        #expect(EnlaceMapa.punto(largo) == cancha)
        #expect(EnlaceMapa.nombre(largo) == "Cancha del Parque")
        #expect(EnlaceMapa.punto("https://www.google.com/maps/@-34.5768,-58.4205,17z") == cancha)
        #expect(EnlaceMapa.punto("https://maps.google.com/?q=-34.5768%2C-58.4205") == cancha)
        #expect(EnlaceMapa.punto("-34.5768, -58.4205") == cancha)
        #expect(EnlaceMapa.punto("Cabildo 2040, Belgrano") == nil)
        #expect(EnlaceMapa.punto("Mitre 100, 200") == nil)
        #expect(EnlaceMapa.enlace("Mirá: https://maps.app.goo.gl/abc123")?.absoluteString == "https://maps.app.goo.gl/abc123")
        #expect(EnlaceMapa.enlace("https://otro-sitio.com/maps") == nil)
    }

    @Test func noAceptaMasJugadoresQueLugares() throws {
        let t = tienda()
        #expect(t.pedidosPorResponder.count == 2)
        #expect(t.responder("s3", aceptar: true))
        let partido = try #require(t.partido("p7"))
        #expect(t.libres(partido, Posicion.arquero) == 0)
        #expect(t.libres(partido, Posicion.cierre) == 1)
        #expect(!t.responder("s3", aceptar: true))
        #expect(!t.responder("s1", aceptar: true))
    }

    @Test func rechazaSiElLugarYaSeOcupo() throws {
        var datos = DatosDePrueba.crear()
        datos.solicitudes.append(Solicitud(id: "extra", partidoId: "p7", organizadorId: "yo", jugadorId: "otro", jugadorNombre: "Otro", posicion: Posicion.arquero, estado: EstadoSolicitud.pendiente))
        let t = Tienda(almacen: AlmacenEnMemoria(datos: datos))
        #expect(t.responder("s3", aceptar: true))
        #expect(!t.responder("extra", aceptar: true))
        #expect(t.responder("extra", aceptar: false))
    }

    @Test func pedirLugarYBajarse() throws {
        let t = tienda()
        t.pedirLugar("p3", posicion: Posicion.arquero)
        t.pedirLugar("p3", posicion: Posicion.arquero)
        #expect(t.unidos.map { $0.id } == ["p3", "p1", "p2"])
        #expect(t.miSolicitud("p3")?.estado == EstadoSolicitud.pendiente)
        let partido = try #require(t.partido("p3"))
        #expect(!t.puedeChatear(partido))
        t.bajarme("p3")
        #expect(t.miSolicitud("p3") == nil)
    }

    @Test func guardaYVuelveACargar() throws {
        let almacen = AlmacenLocal(nombre: "prueba-\(UUID().uuidString).json")
        let t = Tienda(almacen: almacen)
        let lugar = Coordenada(latitud: -34.6, longitud: -58.4)
        t.crear(formato: Formato.siete, direccion: "Cancha nueva", zona: "Almagro", lugar: lugar, fecha: Date().addingTimeInterval(7200.0), cupos: [Cupo(posicion: Posicion.arquero, cantidad: 1), Cupo(posicion: Posicion.defensor, cantidad: 0)], precio: 0, nota: "", semanas: 1, puesto: nil, privado: false, equipos: [String](), grupoId: "", reservados: [:], invitados: [:], nivel: Nivel.intermedio, tipo: TipoPartido.abierto, alias: "", esperaAutomatica: false, fijo: false)
        t.enviar("  hola  ", a: "p1")
        let otra = Tienda(almacen: almacen)
        let creado = try #require(otra.creados.first(where: { $0.direccion == "Cancha nueva" }))
        #expect(creado.cupos.count == 1)
        #expect(creado.formato == Formato.siete)
        #expect(otra.mensajes("p1").last?.texto == "hola")
    }

    @Test func cancelarAvisaAQuienSeSumo() throws {
        var datos = DatosDePrueba.crear()
        let t = Tienda(almacen: AlmacenEnMemoria(datos: datos))
        t.cancelar("p7")
        #expect(t.creados.isEmpty)
        #expect(t.pedidosPorResponder.isEmpty)
        let indice = try #require(datos.partidos.firstIndex(where: { $0.id == "p1" }))
        datos.partidos[indice].cancelado = true
        let otra = Tienda(almacen: AlmacenEnMemoria(datos: datos))
        #expect(otra.cancelados.map { $0.id } == ["p1"])
        #expect(!otra.puedeChatear(datos.partidos[indice]))
    }

    @Test func bajarseLiberaElLugar() throws {
        let t = tienda()
        t.bajarme("p1")
        let partido = try #require(t.partido("p1"))
        #expect(t.libres(partido, Posicion.ala) == 1)
    }

    @Test func unPartidoVsAvisaUnaSolaVez() throws {
        var uno = try #require(DatosDePrueba.crear().partidos.first)
        uno.id = "vs1"
        uno.organizadorId = "yo"
        uno.fecha = Date().addingTimeInterval(5.0 * 3600.0)
        var otro = uno
        otro.id = "vs2"
        let avisos = Recordatorios.para([uno, otro], yo: "yo")
        #expect(avisos.filter { $0.titulo.hasPrefix("En una hora") }.count == 1)
    }

    @Test func elReemplazoPagoSeGuardaSoloSiHay() throws {
        var partido = try #require(DatosDePrueba.crear().partidos.first)
        #expect(Fichas.datos(partido)["pagoJugador"] == nil)
        partido.pagoJugador = 4000
        #expect(partido.textoAlquiler == "Refuerzo $4000")
        #expect(partido.textoPago == "")
        #expect(Fichas.partido(partido.id, Fichas.datos(partido))?.pagoJugador == 4000)
    }

    @Test func elPedidoDeAlquilerSeGuardaYVaPrimero() throws {
        var pedido = Solicitud(id: "p1_yo", partidoId: "p1", organizadorId: "o", jugadorId: "yo", jugadorNombre: "Yo", posicion: Posicion.arquero, estado: EstadoSolicitud.pendiente)
        #expect(Fichas.datos(pedido)["alquilado"] == nil)
        pedido.alquilado = true
        #expect(Fichas.solicitud(pedido.id, Fichas.datos(pedido))?.alquilado == true)
        #expect(Busqueda.normalizar("Martín Ñandú") == "martin nandu")
    }

    @Test func elPagoSeDistingue() throws {
        var partido = try #require(DatosDePrueba.crear().partidos.first)
        partido.precio = 0
        #expect(partido.textoPago == "")
        partido.precio = 3000
        #expect(partido.textoPago == "$3000 c/u")
        partido.precio = 0
        partido.gratis = true
        #expect(partido.textoPago == "Gratis")
        // Gratis solo se guarda en true, y vuelve igual.
        #expect(Fichas.datos(partido)["gratis"] as? Bool == true)
        #expect(Fichas.partido(partido.id, Fichas.datos(partido))?.gratis == true)
        partido.gratis = false
        #expect(Fichas.datos(partido)["gratis"] == nil)
        #expect(Fichas.partido(partido.id, Fichas.datos(partido))?.gratis == false)
    }

    @Test func losDocumentosVanYVuelvenIguales() throws {
        let datos = DatosDePrueba.crear()
        for partido in datos.partidos {
            #expect(Fichas.partido(partido.id, Fichas.datos(partido))?.aceptados == partido.aceptados)
            #expect(Fichas.partido(partido.id, Fichas.datos(partido))?.fecha == partido.fecha)
        }
        var publicado = datos.perfil
        publicado.punto = datos.perfil.punto.aproximada
        #expect(Fichas.perfil("yo", Fichas.datos(datos.perfil)) == publicado)
        #expect(Fichas.solicitud("s1", Fichas.datos(datos.solicitudes[0])) == datos.solicitudes[0])
        #expect(Fichas.partido("x", ["direccion": "Incompleto"]) == nil)
    }

    @Test func elFixtureEnfrentaATodosUnaVez() throws {
        for cantidad in 3...8 {
            let ids = (1...cantidad).map { "e\($0)" }
            let partidos = Fixture.armar(ids)
            #expect(partidos.count == cantidad * (cantidad - 1) / 2)
            // Cada par aparece una sola vez.
            let pares = Set(partidos.map { [$0.local, $0.visitante].sorted().joined(separator: "-") })
            #expect(pares.count == partidos.count)
            // Nadie juega dos veces en la misma fecha.
            for ronda in Set(partidos.map { $0.ronda }) {
                let equipos = partidos.filter { $0.ronda == ronda }.flatMap { [$0.local, $0.visitante] }
                #expect(Set(equipos).count == equipos.count)
            }
        }
    }

    @Test func laTablaOrdenaPorPuntosYDiferencia() throws {
        let equipos = [Equipo(id: "a", torneoId: "t", nombre: "Atlas"), Equipo(id: "b", torneoId: "t", nombre: "Boca"), Equipo(id: "c", torneoId: "t", nombre: "Cruz")]
        let partidos = [
            PartidoTorneo(id: "1", ronda: 1, local: "a", visitante: "b", golesLocal: 2, golesVisitante: 0),
            PartidoTorneo(id: "2", ronda: 2, local: "b", visitante: "c", golesLocal: 1, golesVisitante: 1),
            PartidoTorneo(id: "3", ronda: 3, local: "c", visitante: "a", golesLocal: 3, golesVisitante: 0),
            PartidoTorneo(id: "4", ronda: 3, local: "c", visitante: "b")
        ]
        let tabla = Fixture.tabla(equipos, partidos)
        #expect(tabla.map { $0.id } == ["c", "a", "b"])
        #expect(tabla[0].puntos == 4)
        #expect(tabla[1].puntos == 3)
        #expect(tabla[2].jugados == 2)
        #expect(tabla[1].diferencia == -1)
    }

    @Test func elRankingCuentaPartidosJugados() throws {
        let ahora = Date()
        let antes = ahora.addingTimeInterval(-3600)
        let partidos = [
            Partido(id: "1", formato: Formato.cinco, direccion: "", zona: "", lugar: Coordenada.inicial, fecha: antes, organizadorId: "ana", organizadorNombre: "Ana", cupos: [], aceptados: ["beto": "arquero", "caro": "ala"]),
            Partido(id: "2", formato: Formato.cinco, direccion: "", zona: "", lugar: Coordenada.inicial, fecha: antes, organizadorId: "beto", organizadorNombre: "Beto", cupos: [], aceptados: ["caro": "ala"]),
            // No cuentan: futuro y cancelado.
            Partido(id: "3", formato: Formato.cinco, direccion: "", zona: "", lugar: Coordenada.inicial, fecha: ahora.addingTimeInterval(3600), organizadorId: "ana", organizadorNombre: "Ana", cupos: [], aceptados: ["caro": "ala"]),
            Partido(id: "4", formato: Formato.cinco, direccion: "", zona: "", lugar: Coordenada.inicial, fecha: antes, organizadorId: "ana", organizadorNombre: "Ana", cupos: [], aceptados: ["caro": "ala"], cancelado: true)
        ]
        let perfiles = [FichaRanking(id: "ana", nombre: "Ana", zona: "Burzaco"), FichaRanking(id: "beto", nombre: "Beto", zona: "Palermo"), FichaRanking(id: "caro", nombre: "Caro", zona: "Palermo")]
        let ranking = Ranking.calcular(partidos: partidos, perfiles: perfiles, noVinieron: Set<String>(), ahora: ahora)
        #expect(ranking.map { $0.id } == ["beto", "caro", "ana"])
        #expect(ranking.map { $0.partidos } == [2, 2, 1])
        #expect(ranking.first(where: { $0.id == "caro" })?.posicion == Posicion.ala)
        #expect(ranking.first(where: { $0.id == "ana" })?.posicion == nil)
        #expect(Ranking.municipio("Burzaco") == "Almirante Brown")
    }

    @Test func losTorneosVanYVuelvenIguales() throws {
        var torneo = Torneo(id: "t", nombre: "Copa", formato: Formato.siete, zona: "Palermo", lugar: Coordenada.inicial.aproximada, fecha: Date(timeIntervalSince1970: 1_900_000_000), organizadorId: "ana", organizadorNombre: "Ana", maxEquipos: 4)
        torneo.partidos = Fixture.armar(["a", "b", "c", "d"])
        torneo.partidos[0].golesLocal = 2
        torneo.partidos[0].golesVisitante = 1
        torneo.estado = EstadoTorneo.jugando
        let vuelta = Fichas.torneo("t", Fichas.datos(torneo))
        #expect(vuelta == torneo)
        // Amigos y bloqueados van en el documento privado, no en el perfil.
        var perfil = DatosDePrueba.crear().perfil
        perfil.amigos = ["beto": "Beto"]
        perfil.bloqueados = ["caro": "Caro"]
        perfil.codigo = "K7P2QX"
        #expect(Fichas.datos(perfil)["amigos"] == nil)
        // El código ya no va en el perfil público: va en lo privado.
        #expect(Fichas.datos(perfil)["codigo"] == nil)
        var sinCodigo = perfil
        sinCodigo.codigo = ""
        #expect(Fichas.conPrivado(Fichas.privado(perfil), sinCodigo).codigo == "K7P2QX")
        let leido = Fichas.conPrivado(Fichas.privado(perfil), perfil)
        #expect(leido.amigos == ["beto": "Beto"])
        // Los amigos viejos eran una lista de ids sin nombre.
        #expect(Fichas.conPrivado(["amigos": ["beto"]], perfil).amigos == ["beto": ""])
        #expect(leido.bloqueados == ["caro": "Caro"])
    }

    @Test func laCanchaPatrocinadaSeMuestraSoloCercaYMientrasEstaPaga() throws {
        let t = Tienda(almacen: AlmacenEnMemoria(datos: DatosDePrueba.crear()))
        let aca = t.centro
        let manana = Date().addingTimeInterval(86400.0)
        let cerca = Patrocinio(id: "cerca", nombre: "Cancha Cerca", texto: "", direccion: "", lugar: Coordenada(latitud: aca.latitud + 0.01, longitud: aca.longitud), alcanceKm: 10.0, enlace: "", hasta: manana)
        let lejos = Patrocinio(id: "lejos", nombre: "Cancha Lejos", texto: "", direccion: "", lugar: Coordenada(latitud: aca.latitud + 1.0, longitud: aca.longitud), alcanceKm: 10.0, enlace: "", hasta: manana)
        let vencida = Patrocinio(id: "vencida", nombre: "Cancha Vencida", texto: "", direccion: "", lugar: aca, alcanceKm: 10.0, enlace: "", hasta: Date().addingTimeInterval(-60.0))
        t.recibir(Novedad.patrocinios([lejos, vencida]))
        #expect(t.patrocinioCerca() == nil)
        t.recibir(Novedad.patrocinios([lejos, vencida, cerca]))
        #expect(t.patrocinioCerca()?.id == "cerca")
        // Un enlace que no es https no se acepta.
        #expect(Fichas.patrocinio("x", ["nombre": "X", "latitud": 1.0, "longitud": 1.0, "hasta": 9999999999.0, "enlace": "http://x.com"]) == nil)
        #expect(Fichas.patrocinio("x", ["nombre": "X", "latitud": 1.0, "longitud": 1.0, "hasta": 9999999999.0, "enlace": "https://wa.me/54911"])?.alcanceKm == 10.0)
    }

    @Test func elEquipoDeLaSemanaSonLosQueMasJugaronEnElBarrio() throws {
        let ahora = Date()
        var partidos = Array(DatosDePrueba.crear().partidos.filter { !$0.privado && $0.grupoId.isEmpty }.prefix(3))
        try #require(partidos.count == 3)
        for i in 0..<3 {
            partidos[i].cancelado = false
            partidos[i].organizadorId = "org"
            partidos[i].aceptados = ["ana": "arquero"]
            partidos[i].fecha = ahora.addingTimeInterval(-Double(i + 1) * 86400.0)
        }
        // Uno de hace 10 días no cuenta para la semana.
        partidos[2].fecha = ahora.addingTimeInterval(-10.0 * 86400.0)
        partidos[1].aceptados["beto"] = "pivot"
        let gente = [FichaRanking(id: "ana", nombre: "Ana", zona: "Palermo"), FichaRanking(id: "beto", nombre: "Beto", zona: "Palermo"), FichaRanking(id: "org", nombre: "Org", zona: "Burzaco")]
        let equipo = Ranking.semana(partidos: partidos, perfiles: gente, noVinieron: Set<String>(), municipio: Ranking.municipio("Palermo"), ahora: ahora)
        #expect(equipo.map { $0.id } == ["ana", "beto"])
        #expect(equipo.first?.partidos == 2)
        #expect(equipo.first?.posicion == Posicion.arquero)
    }

    @Test func elDirectorioJuntaCanchasYPonePrimeroLasPatrocinadas() throws {
        let ahora = Date()
        var partidos = Array(DatosDePrueba.crear().partidos.filter { !$0.privado && $0.grupoId.isEmpty && !$0.cancelado }.prefix(3))
        try #require(partidos.count == 3)
        let centro = partidos[0].lugar
        for i in 0..<3 {
            partidos[i].lugar = centro
            partidos[i].fecha = ahora.addingTimeInterval(Double(i + 1) * 3600.0)
        }
        partidos[0].direccion = "Cancha del Parque"
        partidos[1].direccion = " cancha del parque "
        partidos[2].direccion = "Club del Barrio"
        let sinPatrocinio = Canchas.armar(partidos, patrocinios: [], centro: centro, ahora: ahora)
        #expect(sinPatrocinio.count == 2)
        #expect(sinPatrocinio.first?.nombre == "Cancha del Parque")
        #expect(sinPatrocinio.first?.proximos == 2)
        let patrocinio = Patrocinio(id: "x", nombre: "Club del Barrio", texto: "2x1 los martes", direccion: "Palermo", lugar: centro, alcanceKm: 10.0, enlace: "https://wa.me/1", hasta: ahora.addingTimeInterval(86400.0))
        let conPatrocinio = Canchas.armar(partidos, patrocinios: [patrocinio], centro: centro, ahora: ahora)
        #expect(conPatrocinio.first?.nombre == "Club del Barrio")
        #expect(conPatrocinio.first?.patrocinio != nil)
        // Los privados no publican su cancha.
        partidos[2].privado = true
        #expect(Canchas.armar(partidos, patrocinios: [], centro: centro, ahora: ahora).count == 1)
    }

    @Test func soloSePideFotoDeUsuariosConCuenta() {
        #expect(Fotos.tieneCuenta("aB3xYz9QwErT"))
        #expect(!Fotos.tieneCuenta("ext:Juan"))
        #expect(!Fotos.tieneCuenta(""))
        #expect(Fotos.direccion("ext:Juan") == nil)
    }

    @Test func losTemasDeAlertaDanIgualQueEnElServidor() {
        // Mismo punto que la prueba del servidor (servidor-avisos/prueba.mjs).
        let alerta = Alerta(id: "a", formato: 5, dias: [2], franja: "n", puesto: "arquero", latitud: -34.6037, longitud: -58.3816, zona: "Palermo")
        let temas = Alertas.temas(alerta)
        #expect(temas.count == 9)
        #expect(temas.contains("al_1107_2432_5_2_n_arquero"))
        // Sin elegir nada: un tema "cualquiera" por casilla.
        let todo = Alerta(id: "b", formato: nil, dias: [], franja: nil, puesto: nil, latitud: -34.6037, longitud: -58.3816, zona: "Palermo")
        #expect(Alertas.temas(todo).contains("al_1107_2432_x_x_x_x"))
        // Dos días: el doble de temas.
        var dosDias = alerta
        dosDias.dias = [2, 4]
        #expect(Alertas.temas(dosDias).count == 18)
        #expect(Alertas.descripcion(dosDias) == "Fútbol 5 · Mar y Jue · de noche · busca arquero")
    }

    @Test func losLogrosSeLlenanConLoQueJugo() {
        var e = Estadisticas()
        e.jugados = 12
        e.organizados = 1
        e.puestosDistintos = 2
        let lista = Logros.calcular(e, amigos: 0, puntosFaltas: 0)
        let porId = Dictionary(uniqueKeysWithValues: lista.map { ($0.id, $0) })
        #expect(porId["debut"]?.completo == true)
        #expect(porId["habitue"]?.completo == true)
        #expect(porId["leyenda"]?.cuenta == "12/50")
        #expect(porId["todoterreno"]?.progreso == 2.0 / 3.0)
        #expect(porId["palabra"]?.completo == true)
        // Debut 10 + organizador 10 + habitué 25 + palabra 50.
        #expect(Logros.puntaje(lista) == 95)
        // Con faltas vigentes, Palabra de honor vuelve a cero.
        let conFaltas = Logros.calcular(e, amigos: 0, puntosFaltas: 4)
        #expect(conFaltas.first(where: { $0.id == "palabra" })?.actual == 0)
        // Lo próximo: el más avanzado primero.
        #expect(Logros.proximos(lista).first?.id == "todoterreno")
        #expect(Logros.nuevos(lista, vistos: Set<String>(["debut"])).count == 3)
    }

    @Test func elColorDelMapaDependeDeCuandoEmpieza() throws {
        let t = tienda()
        var p = try #require(t.datos.partidos.first)
        // Mediodía fijo, así "hoy" no depende de la hora en que corre la prueba.
        let mediodia = try #require(Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date()))
        p.fecha = mediodia.addingTimeInterval(3600.0)
        #expect(t.cercania(p, ahora: mediodia) == 0)
        p.fecha = mediodia.addingTimeInterval(6.0 * 3600.0)
        #expect(t.cercania(p, ahora: mediodia) == 1)
        p.fecha = mediodia.addingTimeInterval(30.0 * 3600.0)
        #expect(t.cercania(p, ahora: mediodia) == 2)
    }

    @Test func laCartaSubeJugandoYBajaConFaltas() throws {
        let nuevo = Carta.calcular(Estadisticas(), puntosFaltas: 0)
        #expect(nuevo.media == 50)
        #expect(nuevo.nivel == NivelCarta.debut)
        #expect(nuevo.rep == 99)
        var e = Estadisticas()
        e.jugados = 30
        e.organizados = 6
        e.votosFigura = 5
        let crack = Carta.calcular(e, puntosFaltas: 0)
        #expect(crack.media == 99)
        #expect(crack.nivel == NivelCarta.crack)
        let faltador = Carta.calcular(e, puntosFaltas: 12)
        #expect(faltador.media == 85)
        #expect(faltador.rep == 63)
        e.jugados = 10
        e.organizados = 1
        e.votosFigura = 0
        #expect(Carta.calcular(e, puntosFaltas: 0).nivel == NivelCarta.titular)
    }

    @Test func elFiltroDeAmigosMiraQuienArmaYQuienJuega() throws {
        var datos = DatosDePrueba.crear()
        datos.perfil.amigos = ["amiga": "Ana"]
        var arma = datos.partidos[0]
        arma.organizadorId = "amiga"
        var juega = datos.partidos[1]
        juega.organizadorId = "otro"
        juega.aceptados = ["amiga": "ala"]
        var ninguno = datos.partidos[2]
        ninguno.organizadorId = "otro"
        ninguno.aceptados = [:]
        ninguno.reservados = [:]
        let t = Tienda(almacen: AlmacenEnMemoria(datos: datos))
        #expect(t.pasaAmigos(arma, FiltroAmigos.organiza))
        #expect(!t.pasaAmigos(juega, FiltroAmigos.organiza))
        #expect(t.pasaAmigos(juega, FiltroAmigos.juega))
        #expect(t.pasaAmigos(arma, FiltroAmigos.cualquiera) && t.pasaAmigos(juega, FiltroAmigos.cualquiera))
        #expect(!t.pasaAmigos(ninguno, FiltroAmigos.cualquiera))
    }

    @Test func elFiltroFrenaInsultosYNoPalabrasComunes() throws {
        #expect(Moderacion.ofensivo("Sos un pelotudo"))
        #expect(Moderacion.ofensivo("PUTOS"))
        #expect(Moderacion.ofensivo("hijo de puta"))
        #expect(Moderacion.ofensivo("p3l0tudo"))
        #expect(!Moderacion.ofensivo("La computadora de la cancha"))
        #expect(!Moderacion.ofensivo("Disputa del título"))
        #expect(!Moderacion.ofensivo("Cancha Los Pumas"))
        #expect(!Moderacion.ofensivo(""))
        // Glosario argentino y frases.
        #expect(Moderacion.ofensivo("Andá a la concha de tu madre"))
        #expect(Moderacion.ofensivo("culiado"))
        #expect(Moderacion.ofensivo("LPM llegué tarde"))
        #expect(Moderacion.ofensivo("sos un cagón"))
        #expect(!Moderacion.ofensivo("Che boludo, traé la pelota"))
        #expect(!Moderacion.ofensivo("Traer paraguas por las dudas"))
        #expect(!Moderacion.ofensivo("Cancha La Concha Acústica"))
    }

    @Test func bloquearOcultaSusPartidos() throws {
        let t = tienda()
        t.filtros = Filtros()
        let partido = try #require(t.disponibles().first)
        t.bloquear(partido.organizadorId, nombre: partido.organizadorNombre)
        #expect(t.bloqueado(partido.organizadorId))
        #expect(!t.disponibles().contains(where: { $0.organizadorId == partido.organizadorId }))
        #expect(t.bloqueados.map { $0.nombre } == [partido.organizadorNombre])
        t.desbloquear(partido.organizadorId)
        #expect(t.disponibles().contains(where: { $0.id == partido.id }))
    }

    @Test func elCodigoDeAmigoEsLegible() throws {
        let codigo = Tienda.nuevoCodigo()
        #expect(codigo.count == 6)
        #expect(!codigo.contains("O") && !codigo.contains("0") && !codigo.contains("I") && !codigo.contains("1"))
    }

    @Test func lasIdeasMasVotadasVanPrimero() throws {
        let t = tienda()
        #expect(t.publicarIdea(TipoIdea.idea, "Modo oscuro"))
        #expect(t.publicarIdea(TipoIdea.error, "No carga el mapa"))
        #expect(!t.publicarIdea(TipoIdea.queja, "sos un pelotudo"))
        let segunda = try #require(t.ideasVisibles.first(where: { $0.texto == "Modo oscuro" }))
        t.votar(segunda.id)
        #expect(t.ideasVisibles.first?.texto == "Modo oscuro")
        t.votar(segunda.id)
        #expect(t.ideasVisibles.first?.votos.isEmpty == true)
    }

    @Test func bajarseTieneLimiteDeHoras() throws {
        // p1: estoy aceptado. Lo muevo a 2 y media horas.
        var datos = DatosDePrueba.crear()
        let i = try #require(datos.partidos.firstIndex(where: { $0.id == "p1" }))
        datos.partidos[i].fecha = Date().addingTimeInterval(2.5 * 3600.0)
        let t = Tienda(almacen: AlmacenEnMemoria(datos: datos))
        let partido = try #require(t.partido("p1"))
        #expect(t.baja(partido) == Tienda.Baja.conFalta(TipoFalta.tarde))
        #expect(t.baja(partido, ahora: Date().addingTimeInterval(3600.0)) == Tienda.Baja.cerrada)
        #expect(t.baja(partido, ahora: Date().addingTimeInterval(-22.0 * 3600.0)) == Tienda.Baja.libre)
        t.bajarme("p1")
        #expect(t.miSolicitud("p1") == nil)
        #expect(t.reputacion("yo")?.tarde == 1)
        #expect(t.reputacion("yo")?.titulo == "Cumple casi siempre")
    }

    @Test func conMenosDeDosHorasNoSePuedeBajar() throws {
        var datos = DatosDePrueba.crear()
        let i = try #require(datos.partidos.firstIndex(where: { $0.id == "p1" }))
        datos.partidos[i].fecha = Date().addingTimeInterval(3600.0)
        let t = Tienda(almacen: AlmacenEnMemoria(datos: datos))
        t.bajarme("p1")
        #expect(t.miSolicitud("p1")?.estado == EstadoSolicitud.aceptada)
        #expect(!t.aviso.isEmpty)
    }

    @Test func elOrganizadorSacaEditaYMarcaFaltas() throws {
        let t = tienda()
        #expect(t.responder("s3", aceptar: true))
        // Más de 3 horas antes: lo puede sacar.
        t.sacar("p7", jugadorId: "bruno")
        #expect(t.partido("p7")?.aceptados["bruno"] == nil)
        #expect(t.solicitud("s3")?.estado == EstadoSolicitud.rechazada)
        // Con Sofi aceptada de cierre, no puede dejar el cierre sin lugar.
        #expect(t.responder("s4", aceptar: true))
        let partido = try #require(t.partido("p7"))
        #expect(!t.editar("p7", fecha: partido.fecha, direccion: "Otra", cupos: [Cupo(posicion: Posicion.arquero, cantidad: 1)], precio: 0, nota: "", nivel: Nivel.intermedio, tipo: TipoPartido.abierto, alias: "", esperaAutomatica: false, fijo: false))
        #expect(t.editar("p7", fecha: partido.fecha, direccion: "Otra", cupos: [Cupo(posicion: Posicion.cierre, cantidad: 2)], precio: 3500, nota: "Remera blanca", nivel: Nivel.intermedio, tipo: TipoPartido.abierto, alias: "", esperaAutomatica: false, fijo: false))
        #expect(t.partido("p7")?.precio == 3500)
        #expect(t.textoParaCompartir(try #require(t.partido("p7"))).contains("$3500"))
    }

    @Test func repetirCreaUnPartidoPorSemana() throws {
        let t = tienda()
        let antes = t.creados.count
        let fecha = Date().addingTimeInterval(86400.0)
        t.crear(formato: Formato.cinco, direccion: "Los Martes", zona: "Centro", lugar: Coordenada.inicial, fecha: fecha, cupos: [Cupo(posicion: Posicion.ala, cantidad: 1)], precio: 0, nota: "", semanas: 3, puesto: nil, privado: false, equipos: [String](), grupoId: "", reservados: [:], invitados: [:], nivel: Nivel.intermedio, tipo: TipoPartido.abierto, alias: "", esperaAutomatica: false, fijo: false)
        let nuevos = t.creados.filter { $0.direccion == "Los Martes" }
        #expect(t.creados.count == antes + 3)
        #expect(abs(nuevos[2].fecha.timeIntervalSince(nuevos[0].fecha) - 14.0 * 86400.0) < 1.0)
    }

    @Test func leeElClimaDeOpenMeteo() throws {
        let json = "{\"hourly\":{\"time\":[\"2026-12-24T21:00\"],\"temperature_2m\":[28.8],\"uv_index\":[8.5],\"cloud_cover\":[20],\"precipitation_probability\":[10],\"is_day\":[1]}}"
        let clima = try #require(Clima.leer(Data(json.utf8)))
        #expect(clima.grados == "29°")
        #expect(clima.sol == "Sol muy fuerte: llevá agua y protector")
        var noche = clima
        noche.esDeDia = false
        #expect(noche.sol == "De noche: sin sol")
        #expect(Clima.leer(Data("{}".utf8)) == nil)
        // La hora va en hora de Greenwich: 18 h en Buenos Aires son las 21.
        let fecha = Date(timeIntervalSince1970: 1_798_146_000)
        #expect(Clima.enlace(Coordenada.inicial, fecha)?.absoluteString.contains("start_hour=2026-12-24T21:00") == true)
        #expect(!Clima.hayPronostico(Date().addingTimeInterval(30.0 * 86400.0)))
    }

    @Test func losRecordatoriosAvisanAntesDeCadaCorteYUnaHoraAntes() throws {
        let ahora = Date()
        var datos = DatosDePrueba.crear()
        // p1: juego. p7: organizo. Los dos dentro de 6 horas.
        for id in ["p1", "p7"] {
            let i = try #require(datos.partidos.firstIndex(where: { $0.id == id }))
            datos.partidos[i].fecha = ahora.addingTimeInterval(6.0 * 3600.0)
            datos.partidos[i].confirmados = [:]
        }
        let lista = Recordatorios.para(datos.partidos, yo: "yo", ahora: ahora)
        let deP1 = lista.filter { $0.id.hasPrefix("p1-") }
        let deP7 = lista.filter { $0.id.hasPrefix("p7-") }
        // Jugador: el del corte de 4 h (4 h 15 antes, o sea en 1 h 45) y el de una hora antes.
        #expect(deP1.map { $0.id } == ["p1-vas-4", "p1-hora", "p1-llegada"])
        #expect(abs(deP1[0].fecha.timeIntervalSince(ahora) - 1.75 * 3600.0) < 1.0)
        // Organizador: el de una hora antes y el de 10 minutos (quién llegó).
        #expect(deP7.count == 2)
        // A 2 horas del partido ya pasaron todos los cortes.
        let tarde = Recordatorios.para(datos.partidos, yo: "yo", ahora: ahora.addingTimeInterval(4.0 * 3600.0))
        #expect(tarde.filter { $0.id.hasPrefix("p1-") }.map { $0.id } == ["p1-hora", "p1-llegada"])
    }

    @Test func elAvisoDeLaSemanaSaleElJuevesSiNoTengoPartido() {
        // Lunes 4/1/2027 a las 10 (Argentina): el jueves 7 a las 12 avisa.
        let lunes = Date(timeIntervalSince1970: 1799067600.0 + 10.0 * 3600.0)
        let aviso = Recordatorios.semana(cerca: 3, partidos: [Partido](), yo: "yo", ahora: lunes)
        #expect(aviso != nil)
        #expect(aviso?.texto.contains("3 partidos") == true)
        if let aviso {
            let horas = aviso.fecha.timeIntervalSince(lunes) / 3600.0
            let enRango: Bool = horas > 60.0 && horas < 90.0
            #expect(enRango)
        }
        // Sin partidos cerca, no molesta.
        #expect(Recordatorios.semana(cerca: 0, partidos: [Partido](), yo: "yo", ahora: lunes) == nil)
    }

    @Test func laCanchaFavoritaSeGuardaSinAcentosNiMayusculas() {
        #expect(Tienda.claveCancha("La Canchita Ñuñoa") == Tienda.claveCancha("la canchita ñuñoa"))
        #expect(Tienda.claveCancha("Complejo Belgrano") != Tienda.claveCancha("Complejo Palermo"))
    }

    @Test func elEnlaceDeInvitacionTraeElCodigo() {
        #expect(Tienda.codigoDeEnlace("https://one-avisos.almacena-gemini.workers.dev/amigo/k7p2qx") == "K7P2QX")
        #expect(Tienda.codigoDeEnlace("onefutbol://amigo/K7P2QX") == "K7P2QX")
        #expect(Tienda.codigoDeEnlace("onefutbol://otra/cosa") == nil)
        #expect(Nube.charla("beto", "ana") == "ana_beto")
    }

    @Test func elPartidoVsCreaDosEquiposEnlazados() {
        let t = tienda()
        let antes = t.datos.partidos.count
        t.crear(formato: Formato.cinco, direccion: "Cancha", zona: "Centro", lugar: Coordenada.inicial, fecha: Date().addingTimeInterval(86400.0), cupos: [Cupo(posicion: Posicion.ala, cantidad: 2)], precio: 0, nota: "", semanas: 1, puesto: Posicion.arquero, privado: false, equipos: ["Los Pibes", ""], grupoId: "", reservados: [:], invitados: [:], nivel: Nivel.intermedio, tipo: TipoPartido.abierto, alias: "", esperaAutomatica: false, fijo: false)
        let nuevos = Array(t.datos.partidos.suffix(t.datos.partidos.count - antes))
        #expect(nuevos.count == 2)
        #expect(nuevos[0].vsId == nuevos[1].id)
        #expect(nuevos[1].vsId == nuevos[0].id)
        #expect(nuevos[0].equipo == "Los Pibes")
        #expect(nuevos[1].equipo == "Equipo 2")
        // Juego solo en el primero.
        #expect(nuevos[0].puestoOrganizador == "arquero")
        #expect(nuevos[1].puestoOrganizador == "")
        #expect(t.rival(nuevos[0])?.id == nuevos[1].id)
        // Cancelar uno cancela los dos.
        t.cancelar(nuevos[0].id)
        #expect(t.partido(nuevos[1].id)?.cancelado == true)
    }

    @Test func alCrearSeBuscaTodoElEquipoMenosYo() {
        let cinco = Formato.cinco.faltan(equipos: 2, sinContar: Posicion.arquero)
        #expect(cinco[Posicion.arquero] == 1)
        #expect(cinco[Posicion.ala] == 4)
        #expect(cinco.values.reduce(0, +) == 9)
        // Cada alineación es un equipo justo.
        for formato in Formato.allCases {
            #expect(formato.alineacion.values.reduce(0, +) == formato.rawValue)
            #expect(formato.alineacion.keys.allSatisfy { formato.posiciones.contains($0) })
        }
    }

    @Test func equiposParejosReparteArquerosYLineas() {
        let jugadores: [String: String] = ["a1": "arquero", "a2": "arquero", "d1": "cierre", "d2": "cierre", "m1": "ala", "m2": "ala", "m3": "ala", "m4": "ala", "p1": "pivot", "p2": "pivot"]
        let equipos = EquiposParejos.armar(jugadores, puntos: ["m1": 3, "m2": 2])
        #expect(equipos.count == 10)
        // Un arquero en cada equipo, y cinco por lado.
        #expect(equipos["a1"] != equipos["a2"])
        #expect(equipos.values.filter { $0 == 0 }.count == 5)
        // Los dos más votados quedan separados.
        #expect(equipos["m1"] != equipos["m2"])
    }

    @Test func estadisticasCuentanLoJugado() {
        let ahora = Date()
        var datos = DatosDePrueba.crear()
        for i in datos.partidos.indices { datos.partidos[i].fecha = ahora.addingTimeInterval(-86400.0) }
        let e = Estadisticas.calcular(datos.partidos, yo: "yo", ahora: ahora)
        let jugados = datos.partidos.filter { !$0.cancelado && ($0.aceptados["yo"] != nil || ($0.organizadorId == "yo" && !$0.puestoOrganizador.isEmpty)) }.count
        #expect(e.jugados == jugados)
        #expect(e.organizados == datos.partidos.filter { !$0.cancelado && $0.organizadorId == "yo" }.count)
    }

    @Test func elResultadoNecesitaValidacionesDeLaVersionActual() {
        let r = Resultado(partidoId: "p", golesA: 3, golesB: 2, goles: [:], comentario: "", version: 2)
        var cargado = ResultadoCargado(resultado: r, validaciones: [Validacion(jugadorId: "a", deAcuerdo: true, version: 1), Validacion(jugadorId: "b", deAcuerdo: true, version: 2)])
        #expect(!cargado.validado)
        cargado.validaciones.append(Validacion(jugadorId: "c", deAcuerdo: true, version: 2))
        #expect(cargado.validado)
        cargado.validaciones.append(Validacion(jugadorId: "d", deAcuerdo: false, version: 2))
        #expect(cargado.enContra == 1)
    }

    @Test func losLugaresGuardadosOcupanYLlenoDejaSerSuplente() throws {
        var datos = DatosDePrueba.crear()
        let i = try #require(datos.partidos.firstIndex(where: { $0.organizadorId != "yo" && !$0.cancelado && $0.fecha > Date() && $0.aceptados["yo"] == nil }))
        let cupo = try #require(datos.partidos[i].cupos.first(where: { $0.cantidad > 0 }))
        // Todo el puesto guardado para amigos: no queda libre.
        var guardados: [String: String] = [:]
        for n in 0..<cupo.cantidad { guardados["amigo\(n)"] = cupo.posicion.rawValue }
        datos.partidos[i].reservados = guardados
        datos.partidos[i].aceptados = [:]
        let id = datos.partidos[i].id
        datos.solicitudes.removeAll(where: { $0.partidoId == id })
        let t = Tienda(almacen: AlmacenEnMemoria(datos: datos))
        let partido = try #require(t.partido(id))
        #expect(t.libres(partido, cupo.posicion) == 0)
        // Igual puedo anotarme: queda de suplente.
        t.pedirLugar(id, posicion: cupo.posicion)
        let pedido = try #require(t.miSolicitud(id))
        #expect(t.esSuplente(pedido))
    }

    @Test func vasSePreguntaEnLosTresCortesSiNoConfirmo() throws {
        let ahora = Date()
        var datos = DatosDePrueba.crear()
        let i = try #require(datos.partidos.firstIndex(where: { $0.id == "p1" }))
        datos.partidos[i].fecha = ahora.addingTimeInterval(30.0 * 3600.0)
        datos.partidos[i].confirmados = [:]
        let ids = Recordatorios.para(datos.partidos, yo: "yo", ahora: ahora).map { $0.id }
        #expect(ids.contains("p1-vas-24"))
        #expect(ids.contains("p1-vas-12"))
        #expect(ids.contains("p1-vas-4"))
        // Si ya confirmó, solo queda el último aviso.
        datos.partidos[i].confirmados = ["yo": true]
        let confirmado = Recordatorios.para(datos.partidos, yo: "yo", ahora: ahora).map { $0.id }
        #expect(!confirmado.contains("p1-vas-24"))
        #expect(confirmado.contains("p1-vas-4"))
    }

    @Test func bajarseCuestaMasCuantoMasCercaDelPartido() throws {
        let t = tienda()
        let ahora = Date()
        let mio = try #require(t.datos.solicitudes.first(where: { $0.jugadorId == "yo" && $0.estado == EstadoSolicitud.aceptada }))
        var partido = try #require(t.partido(mio.partidoId))
        partido.fecha = ahora.addingTimeInterval(30.0 * 3600.0)
        #expect(t.baja(partido, ahora: ahora) == Tienda.Baja.libre)
        partido.fecha = ahora.addingTimeInterval(20.0 * 3600.0)
        #expect(t.baja(partido, ahora: ahora) == Tienda.Baja.conFalta(TipoFalta.aviso24))
        partido.fecha = ahora.addingTimeInterval(8.0 * 3600.0)
        #expect(t.baja(partido, ahora: ahora) == Tienda.Baja.conFalta(TipoFalta.aviso12))
        partido.fecha = ahora.addingTimeInterval(3.0 * 3600.0)
        #expect(t.baja(partido, ahora: ahora) == Tienda.Baja.conFalta(TipoFalta.tarde))
        partido.fecha = ahora.addingTimeInterval(1.0 * 3600.0)
        #expect(t.baja(partido, ahora: ahora) == Tienda.Baja.cerrada)
        // La reputación suma lo que pesa cada falta.
        let faltas = [Falta(partidoId: "a", jugadorId: "yo", tipo: TipoFalta.aviso24, fecha: ahora), Falta(partidoId: "b", jugadorId: "yo", tipo: TipoFalta.noVino, fecha: ahora)]
        #expect(Reputacion(faltas).puntos == 9)
        #expect(Reputacion(faltas).rep == 72)
        #expect(Reputacion(faltas).titulo == "A veces falla")
        // Dos bajas tarde no te hunden, y a los 60 días ya no cuentan.
        let dosTarde = [Falta(partidoId: "c", jugadorId: "yo", tipo: TipoFalta.tarde, fecha: ahora), Falta(partidoId: "d", jugadorId: "yo", tipo: TipoFalta.tarde, fecha: ahora)]
        #expect(Reputacion(dosTarde).titulo == "A veces falla")
        #expect(Reputacion(dosTarde, ahora: ahora.addingTimeInterval(61.0 * 24.0 * 3600.0)).puntos == 0)
        #expect(Reputacion(dosTarde, ahora: ahora.addingTimeInterval(61.0 * 24.0 * 3600.0)).titulo == "Siempre cumple")
    }

    @Test func novedadesSoloLasQueNoVio() {
        #expect(Novedades.desde(13, hasta: 14).count == Novedades.lista.filter { $0.version == 14 }.count)
        #expect(Novedades.desde(14, hasta: 14).isEmpty)
        #expect(Novedades.desde(14, hasta: 15).count == 2)
        // Si todavía tiene la 13 instalada, no ve lo de la 14.
        #expect(Novedades.desde(12, hasta: 13).isEmpty)
    }

    @Test func nivelTipoAliasYEsperaVanYVuelven() throws {
        var partido = try #require(DatosDePrueba.crear().partidos.first)
        partido.nivel = Nivel.competitivo
        partido.tipo = TipoPartido.femenino
        partido.alias = "ana.futbol.mp"
        partido.esperaAutomatica = true
        let vuelta = try #require(Fichas.partido(partido.id, Fichas.datos(partido)))
        #expect(vuelta.nivel == Nivel.competitivo)
        #expect(vuelta.tipo == TipoPartido.femenino)
        #expect(vuelta.alias == "ana.futbol.mp")
        #expect(vuelta.esperaAutomatica)
        #expect(vuelta.etiqueta == "Competitivo · Femenino")
        // Los partidos de antes no tienen estos datos: quedan intermedio, abierto y sin lista automática.
        var viejo = Fichas.datos(partido)
        viejo.removeValue(forKey: "nivel")
        viejo.removeValue(forKey: "tipo")
        viejo.removeValue(forKey: "alias")
        viejo.removeValue(forKey: "esperaAutomatica")
        let antes = try #require(Fichas.partido(partido.id, viejo))
        #expect(antes.nivel == Nivel.intermedio)
        #expect(antes.tipo == TipoPartido.abierto)
        #expect(antes.alias.isEmpty)
        #expect(!antes.esperaAutomatica)
        #expect(antes.etiqueta == "Intermedio")
    }

    @Test func filtraPorNivelYQuienesJuegan() throws {
        var datos = DatosDePrueba.crear()
        let i = try #require(datos.partidos.firstIndex(where: { $0.id == "p3" }))
        datos.partidos[i].nivel = Nivel.tranqui
        datos.partidos[i].tipo = TipoPartido.mixto
        let t = Tienda(almacen: AlmacenEnMemoria(datos: datos))
        t.filtros = Filtros(nivel: Nivel.tranqui)
        #expect(t.disponibles().map { $0.id } == ["p3"])
        t.filtros = Filtros(tipo: TipoPartido.mixto)
        #expect(t.disponibles().map { $0.id } == ["p3"])
        t.filtros = Filtros(tipo: TipoPartido.femenino)
        #expect(t.disponibles().isEmpty)
    }

    @Test func liberarUnLugarAvisaALaListaDeEspera() throws {
        var s = try #require(DatosDePrueba.crear().solicitudes.first)
        s.estado = EstadoSolicitud.aceptada
        let sacar = Nube.eventos(Cambio.sacar(s), uid: "yo")
        #expect(sacar.count == 2)
        #expect(sacar[0]["tipo"] == "sacar")
        #expect(sacar[1]["tipo"] == "lugarLibre")
        #expect(sacar[1]["partidoId"] == s.partidoId)
        #expect(sacar[1]["posicion"] == s.posicion.rawValue)
        #expect(Nube.eventos(Cambio.baja(s), uid: "yo").count == 1)
        // Si todavía no lo habían aceptado, no se libera ningún lugar.
        s.estado = EstadoSolicitud.pendiente
        #expect(Nube.eventos(Cambio.baja(s), uid: "yo").isEmpty)
        let pago = Nube.eventos(Cambio.yaPague("p1"), uid: "yo")
        #expect(pago.count == 1)
        #expect(pago[0]["tipo"] == "yaPague")
        #expect(pago[0]["partidoId"] == "p1")
    }

    @Test func avisarPagoUnaSolaVez() throws {
        var datos = DatosDePrueba.crear()
        let i = try #require(datos.partidos.firstIndex(where: { $0.aceptados["yo"] != nil && $0.organizadorId != "yo" && !$0.cancelado }))
        datos.partidos[i].precio = 3000
        datos.partidos[i].pagaron = [:]
        let id = datos.partidos[i].id
        let t = Tienda(almacen: AlmacenEnMemoria(datos: datos))
        let partido = try #require(t.partido(id))
        #expect(t.puedoAvisarPago(partido))
        t.avisarPago(id)
        #expect(t.pagosAvisados.contains(id))
        // Si ya figura como pago, no hay nada que avisar.
        var pagado = partido
        pagado.pagaron = ["yo": true]
        #expect(!t.puedoAvisarPago(pagado))
    }

    @Test func reportarUnProblemaPideTexto() {
        let t = tienda()
        #expect(!t.reportarProblema("   "))
        #expect(t.reportarProblema("No carga el mapa"))
    }

    @Test func elEnlaceDePartidoTraeElId() {
        #expect(Tienda.partidoDeEnlace("https://one-avisos.almacena-gemini.workers.dev/p/abc-123") == "abc-123")
        #expect(Tienda.partidoDeEnlace("https://uchalabs.pages.dev/p/abc-123") == "abc-123")
        #expect(Tienda.codigoDeEnlace("https://uchalabs.pages.dev/amigo/k7p2qx") == "K7P2QX")
        #expect(Tienda.partidoDeEnlace("onefutbol://partido/abc_123") == "abc_123")
        #expect(Tienda.partidoDeEnlace("onefutbol://amigo/K7P2QX") == nil)
        #expect(Tienda.partidoDeEnlace("https://x.dev/p/ma%20lo") == nil)
    }

    @Test func elPartidoFijoSeCreaDeAUnoYSeCorta() throws {
        let t = tienda()
        let fecha = Date().addingTimeInterval(86400.0)
        t.crear(formato: Formato.cinco, direccion: "Los Martes", zona: "Centro", lugar: Coordenada.inicial, fecha: fecha, cupos: [Cupo(posicion: Posicion.ala, cantidad: 1)], precio: 0, nota: "", semanas: 3, puesto: nil, privado: false, equipos: [String](), grupoId: "", reservados: [:], invitados: [:], nivel: Nivel.intermedio, tipo: TipoPartido.abierto, alias: "", esperaAutomatica: false, fijo: true)
        let fijos = t.creados.filter { $0.direccion == "Los Martes" }
        // Aunque pida 3 semanas, el fijo es uno solo: el servidor arma el siguiente.
        #expect(fijos.count == 1)
        let partido = try #require(fijos.first)
        #expect(partido.fijo)
        // Un vs no puede ser fijo.
        t.crear(formato: Formato.cinco, direccion: "El Clasico", zona: "Centro", lugar: Coordenada.inicial, fecha: fecha, cupos: [Cupo(posicion: Posicion.ala, cantidad: 1)], precio: 0, nota: "", semanas: 1, puesto: nil, privado: false, equipos: ["Rojos", "Azules"], grupoId: "", reservados: [:], invitados: [:], nivel: Nivel.intermedio, tipo: TipoPartido.abierto, alias: "", esperaAutomatica: false, fijo: true)
        #expect(t.creados.filter { $0.direccion == "El Clasico" }.allSatisfy { !$0.fijo })
        // Cancelar solo esta semana lo deja fijo; cancelar y cortar, no.
        t.cancelar(partido.id, cortarFijo: true)
        #expect(t.partido(partido.id)?.fijo == false)
        #expect(t.partido(partido.id)?.cancelado == true)
    }

    @Test func repetirGuardaElLugarDeLosQueJugaron() throws {
        let t = tienda()
        #expect(t.responder("s3", aceptar: true))
        let viejo = try #require(t.partido("p7"))
        let nuevoId = try #require(t.repetir("p7"))
        let nuevo = try #require(t.partido(nuevoId))
        #expect(abs(nuevo.fecha.timeIntervalSince(viejo.fecha) - 7.0 * 86400.0) < 1.0)
        #expect(nuevo.aceptados.isEmpty)
        #expect(nuevo.reservados["bruno"] == Posicion.arquero.rawValue)
        #expect(nuevo.cupos == viejo.cupos)
        #expect(!nuevo.fijo)
        // Bruno tiene su lugar guardado: el arquero ya no está libre.
        #expect(t.libres(nuevo, Posicion.arquero) == 0)
        // Si no viene, quien organiza libera su lugar y lo puede tomar otro.
        t.liberarGuardado(nuevoId, "bruno")
        #expect(t.partido(nuevoId)?.reservados["bruno"] == nil)
        #expect(t.libres(try #require(t.partido(nuevoId)), Posicion.arquero) == 1)
        // Un partido viejo se repite en la primera semana que todavía no pasó.
        var pasado = viejo
        pasado.fecha = Date().addingTimeInterval(-20.0 * 86400.0)
        #expect(t.proximaSemana(pasado) > Date())
        #expect(t.proximaSemana(pasado) < Date().addingTimeInterval(7.0 * 86400.0 + 3600.0))
    }

    @Test func elAvisoUrgenteSaleUnaVezPorPartido() throws {
        var datos = DatosDePrueba.crear()
        let i = try #require(datos.partidos.firstIndex(where: { $0.id == "p7" }))
        datos.partidos[i].fecha = Date().addingTimeInterval(5.0 * 3600.0)
        let t = Tienda(almacen: AlmacenEnMemoria(datos: datos))
        let partido = try #require(t.partido("p7"))
        #expect(t.puedeAvisarUrgente(partido))
        #expect(!t.yaAvisoUrgente(partido))
        t.avisarUrgente("p7")
        #expect(t.yaAvisoUrgente(try #require(t.partido("p7"))))
        // Lo que el servidor anota en el partido también cuenta.
        var anotado = partido
        anotado.urgente = 1800000000.0
        #expect(t.yaAvisoUrgente(anotado))
        // Privado, ajeno, lejano o completo: no se puede.
        var privado = partido
        privado.privado = true
        #expect(!t.puedeAvisarUrgente(privado))
        #expect(!t.puedeAvisarUrgente(try #require(t.partido("p3"))))
        var lejos = partido
        lejos.fecha = Date().addingTimeInterval(5.0 * 86400.0)
        #expect(!t.puedeAvisarUrgente(lejos))
        let evento = Nube.eventos(Cambio.urgente("p7", 3000), uid: "yo")
        #expect(evento.count == 1)
        #expect(evento[0]["tipo"] == "urgente")
        #expect(evento[0]["pago"] == "3000")
        #expect(evento[0]["partidoId"] == "p7")
    }

    @Test func faltaUnoCercaUsaLaCasillaYSusVecinas() {
        // La misma cuenta que el servidor: Obelisco, casilla 1107 x 2432.
        let temas = Cerca.temas(Coordenada(latitud: -34.6037, longitud: -58.3816))
        #expect(temas.count == 9)
        #expect(Set(temas).count == 9)
        #expect(temas.contains("cerca_1107_2432"))
        #expect(temas.contains("cerca_1106_2431"))
        #expect(temas.contains("cerca_1108_2433"))
    }

    @Test func elQueSeAnotoPorElLinkQuedaConSuLugar() throws {
        let t = tienda()
        let anotado = AnotadoWeb(id: "p7_juan", partidoId: "p7", organizadorId: "yo", nombre: "Juan", posicion: Posicion.arquero, fecha: Date())
        t.responderAnotado(anotado, aceptar: true)
        let partido = try #require(t.partido("p7"))
        #expect(partido.reservados["ext:Juan"] == Posicion.arquero.rawValue)
        #expect(t.libres(partido, Posicion.arquero) == 0)
        // Ya no hay lugar de arquero: el segundo queda esperando.
        let otro = AnotadoWeb(id: "p7_pedro", partidoId: "p7", organizadorId: "yo", nombre: "Pedro", posicion: Posicion.arquero, fecha: Date())
        t.responderAnotado(otro, aceptar: true)
        #expect(t.partido("p7")?.reservados["ext:Pedro"] == nil)
        #expect(!t.aviso.isEmpty)
        // Liberar un lugar guardado avisa al servidor (puede entrar el de la lista de espera).
        let libre = Nube.eventos(Cambio.guardados("p7", [:], "arquero"), uid: "yo")
        #expect(libre.count == 1)
        #expect(libre[0]["tipo"] == "lugarLibre")
        #expect(Nube.eventos(Cambio.guardados("p7", ["ext:Juan": "arquero"], ""), uid: "yo").isEmpty)
    }

    @Test func usuarioUnico() throws {
        #expect(Usuario.limpiar("Ucha Peñalosa!") == "uchapenalosa")
        #expect(Usuario.valido("ucha_12"))
        #expect(!Usuario.valido("ab"))
        #expect(!Usuario.valido("Ucha"))
        #expect(Usuario.propuesta("Ucha").hasPrefix("ucha"))
        #expect(Usuario.propuesta("Ucha").count == 8)
        #expect(Usuario.reservado("soporte"))
        #expect(!Usuario.reservado("picante"))
    }

    @Test func fixtureDeTorneo() throws {
        let r = Fixture.resumen(6)
        #expect(r.fechas == 5)
        #expect(r.partidos == 15)
        #expect(r.porEquipo == 5)
        #expect(Fixture.resumen(5).fechas == 5)
        let inicio = Date(timeIntervalSince1970: 0)
        #expect(Fixture.diaDeFecha(3, inicio: inicio).timeIntervalSince1970 == 14.0 * 86400.0)
    }

    @Test func faseFinalDeTorneo() throws {
        let equipos = ["a", "b", "c", "d"].map { Equipo(id: $0, torneoId: "t", nombre: $0.uppercased()) }
        var partidos = Fixture.armar(equipos.map { $0.id })
        // Gana siempre el de letra menor: tabla A, B, C, D.
        for i in partidos.indices {
            let localGana = partidos[i].local < partidos[i].visitante
            partidos[i].golesLocal = localGana ? 2 : 0
            partidos[i].golesVisitante = localGana ? 0 : 2
        }
        let tabla = Fixture.tabla(equipos, partidos)
        let semis = Fixture.faseFinal(tabla)
        #expect(semis.count == 2)
        #expect(semis[0].local == "a")
        #expect(semis[0].visitante == "d")
        #expect(semis[1].local == "b")
        #expect(semis[1].visitante == "c")
        partidos += semis
        #expect(Fixture.finalPendiente(partidos) == nil)
        partidos[partidos.count - 2].golesLocal = 1
        partidos[partidos.count - 2].golesVisitante = 3
        partidos[partidos.count - 1].golesLocal = 2
        partidos[partidos.count - 1].golesVisitante = 1
        let final = try #require(Fixture.finalPendiente(partidos))
        #expect(final.local == "d")
        #expect(final.visitante == "b")
        // La fase final no cambia la tabla.
        #expect(Fixture.tabla(equipos, partidos).first?.id == "a")
        partidos.append(final)
        #expect(Fixture.campeon(partidos) == nil)
        partidos[partidos.count - 1].golesLocal = 4
        partidos[partidos.count - 1].golesVisitante = 2
        #expect(Fixture.campeon(partidos) == "d")
        #expect(Fixture.nombreRonda(Fixture.rondaFinal) == "Final")
        // Con 3 equipos va directo a la final.
        #expect(Fixture.faseFinal(Array(tabla.prefix(3))).first?.ronda == Fixture.rondaFinal)
    }

    @Test @MainActor func checkInEnLaCancha() throws {
        var datos = DatosDePrueba.crear()
        var partido = try #require(datos.partidos.first)
        partido.aceptados[datos.perfil.id] = "ala"
        partido.organizadorId = "otro"
        partido.fecha = Date().addingTimeInterval(20 * 60)
        partido.cancelado = false
        partido.llegaron = [:]
        datos.partidos[0] = partido
        let tienda = Tienda(almacen: AlmacenEnMemoria(datos: datos))
        partido = try #require(tienda.datos.partidos.first(where: { $0.id == partido.id }))
        #expect(tienda.puedeLlegar(partido))
        // A 2 km no deja.
        let lejos = Coordenada(latitud: partido.lugar.latitud + 0.018, longitud: partido.lugar.longitud)
        #expect(tienda.llegue(partido.id, desde: lejos) != nil)
        #expect(tienda.partido(partido.id)?.llegaron[tienda.perfil.id] != true)
        // En la cancha, sí.
        #expect(tienda.llegue(partido.id, desde: partido.lugar) == nil)
        #expect(tienda.partido(partido.id)?.llegaron[tienda.perfil.id] == true)
        // Un día antes no aparece.
        partido.fecha = Date().addingTimeInterval(86400)
        partido.llegaron = [:]
        #expect(!tienda.puedeLlegar(partido))
    }


    @Test func capitanesCoinciden() throws {
        let partido = PartidoTorneo(id: "f1", ronda: 1, local: "a", visitante: "b")
        let r1 = ResultadoCapitan(torneoId: "t", partidoId: "f1", equipo: "a", golesLocal: 2, golesVisitante: 1)
        #expect(Fixture.coinciden(partido, [r1]) == nil)
        let distinto = ResultadoCapitan(torneoId: "t", partidoId: "f1", equipo: "b", golesLocal: 1, golesVisitante: 1)
        #expect(Fixture.coinciden(partido, [r1, distinto]) == nil)
        let igual = ResultadoCapitan(torneoId: "t", partidoId: "f1", equipo: "b", golesLocal: 2, golesVisitante: 1)
        let r = try #require(Fixture.coinciden(partido, [r1, igual]))
        #expect(r.0 == 2)
        #expect(r.1 == 1)
    }


    @Test func limitesAlCrear() throws {
        let ahora = Date()
        let cupos = [Cupo(posicion: Posicion.ala, cantidad: 1)]
        #expect(Tienda.problemaAlCrear(fecha: ahora.addingTimeInterval(3600), cupos: cupos, reservados: 0, invitados: 0, semanas: 1, fijo: false, ahora: ahora) == nil)
        #expect(Tienda.problemaAlCrear(fecha: ahora.addingTimeInterval(-3600), cupos: cupos, reservados: 0, invitados: 0, semanas: 1, fijo: false, ahora: ahora) != nil)
        #expect(Tienda.problemaAlCrear(fecha: ahora.addingTimeInterval(360 * 86400), cupos: cupos, reservados: 0, invitados: 0, semanas: 4, fijo: false, ahora: ahora) != nil)
        #expect(Tienda.problemaAlCrear(fecha: ahora.addingTimeInterval(3600), cupos: [], reservados: 0, invitados: 0, semanas: 1, fijo: false, ahora: ahora) != nil)
        #expect(Tienda.problemaAlCrear(fecha: ahora.addingTimeInterval(3600), cupos: cupos, reservados: 23, invitados: 0, semanas: 1, fijo: false, ahora: ahora) != nil)
    }


    @Test func goleadoresDelGrupo() throws {
        let r1 = Resultado(partidoId: "a", golesA: 3, golesB: 2, goles: ["juan": 2, "pedro": 1], comentario: "", version: 1)
        let r2 = Resultado(partidoId: "b", golesA: 1, golesB: 1, goles: ["pedro": 3], comentario: "", version: 1)
        let tabla = Goleadores.calcular([r1, r2])
        #expect(tabla.first?.id == "pedro")
        #expect(tabla.first?.goles == 4)
        #expect(tabla.count == 2)
    }


    @Test func avisosCercaPorPuesto() throws {
        let punto = Coordenada(latitud: -34.6, longitud: -58.4)
        #expect(Cerca.temas(punto, puestos: []).count == 9)
        let temas = Cerca.temas(punto, puestos: [Posicion.arquero, Posicion.pivot])
        #expect(temas.count == 18)
        #expect(temas.contains("cerca_1107_2432_arquero"))
    }


    @Test func recordatorioDeLlegada() throws {
        let ahora = Date()
        var p = Partido(id: "x", formato: Formato.cinco, direccion: "Cancha", zona: "", lugar: Coordenada(latitud: 0.0, longitud: 0.0), fecha: ahora.addingTimeInterval(7200.0), organizadorId: "yo", organizadorNombre: "Yo", cupos: [], aceptados: [:], cancelado: false)
        p.aceptados["otro"] = "ala"
        let mios = Recordatorios.para([p], yo: "yo", ahora: ahora)
        #expect(mios.contains(where: { $0.id == "x-llegada" && $0.titulo == "¿Llegaron todos?" }))
        let suyos = Recordatorios.para([p], yo: "otro", ahora: ahora)
        #expect(suyos.contains(where: { $0.id == "x-llegada" && $0.titulo == "¿Ya llegaste a la cancha?" }))
    }


    @Test func resumenDelMes() throws {
        let ahora = Date()
        var a = Partido(id: "a", formato: Formato.cinco, direccion: "Cancha 1", zona: "", lugar: Coordenada(latitud: 0.0, longitud: 0.0), fecha: ahora.addingTimeInterval(-86400.0), organizadorId: "org", organizadorNombre: "Org", cupos: [], aceptados: [:], cancelado: false)
        a.aceptados = ["yo": "ala", "juan": "pivot"]
        var b = a
        b.id = "b"
        b.direccion = "Cancha 2"
        var viejo = a
        viejo.id = "viejo"
        viejo.fecha = ahora.addingTimeInterval(-40.0 * 86400.0)
        let r = ResumenMes.calcular([a, b, viejo], goles: ["a": ["yo": 2], "b": ["yo": 1]], yo: "yo", ahora: ahora)
        #expect(r.jugados == 2)
        #expect(r.goles == 3)
        #expect(r.canchas == 2)
        #expect(r.companero == "juan")
    }


    @Test func encuestaValida() throws {
        #expect(Encuesta.valida(pregunta: "¿Quién va?", opciones: ["Voy", "No", "", ""]))
        #expect(!Encuesta.valida(pregunta: "¿Quién va?", opciones: ["Voy", "", "", ""]))
        #expect(!Encuesta.valida(pregunta: "", opciones: ["Voy", "No"]))
        #expect(!Encuesta.valida(pregunta: "¿Quién va?", opciones: ["Voy", "voy"]))
        var e = Encuesta(id: "e", grupoId: "g", autorId: "a", autorNombre: "A", pregunta: "¿?", opciones: ["Sí", "No"], fecha: Date())
        e.votos = ["a": 0, "b": 0, "c": 1]
        #expect(e.cuantos(0) == 2)
    }


    @Test func rachaDeSemanas() throws {
        let ahora = Date()
        let hoy = Estadisticas.semana(ahora)
        let r = Estadisticas.rachas(Set([hoy - 1, hoy - 2, hoy - 3, hoy - 6, hoy - 7]), ahora: ahora)
        #expect(r.actual == 3)
        #expect(r.mejor == 3)
        let corta = Estadisticas.rachas(Set([hoy - 2, hoy - 3]), ahora: ahora)
        #expect(corta.actual == 0)
        #expect(corta.mejor == 2)
    }


    @Test func senalesDeBot() throws {
        var bot = Perfil(id: "x", nombre: "xkqzrtw", puestos: [:], zona: "", punto: Coordenada(latitud: 0.0, longitud: 0.0), radioKm: 5, appMapas: AppMapas.sistema)
        #expect(Admin.sospechosa(bot))
        #expect(Admin.senales(bot).contains("nombre al azar"))
        bot.nombre = "Juan Pérez"
        bot.zona = "Palermo"
        bot.puestos = ["5": "ala"]
        bot.usuario = "juanp"
        bot.punto = Coordenada(latitud: -34.6, longitud: -58.4)
        #expect(!Admin.sospechosa(bot))
        #expect(Admin.senales(bot).isEmpty)
    }

    // "Buscar jugadores": muestra solo a los que sirven, del más cerca al más lejos, sin ubicación exacta.
    @Test func buscarJugadoresFiltraYOrdena() {
        let cancha = Coordenada(latitud: -34.60, longitud: -58.40)
        let partido = Partido(id: "p", formato: Formato.cinco, direccion: "", zona: "", lugar: cancha, fecha: Date().addingTimeInterval(86400.0), organizadorId: "ana", organizadorNombre: "Ana", cupos: [Cupo(posicion: Posicion.arquero, cantidad: 1), Cupo(posicion: Posicion.ala, cantidad: 2)], aceptados: ["beto": "ala"])
        func jugador(_ id: String, _ lat: Double, radio: Int = 10) -> Perfil {
            Perfil(id: id, nombre: id, puestos: [:], zona: "", punto: Coordenada(latitud: lat, longitud: -58.40), radioKm: radio, appMapas: AppMapas.sistema)
        }
        let perfiles: [Perfil] = [jugador("lejos", -34.65), jugador("cerca", -34.61), jugador("chico", -34.65, radio: 2), jugador("bloq", -34.61), jugador("beto", -34.61), jugador("pivot", -34.61), jugador("ana", -34.60)]
        let puestos: [String: [String]] = ["lejos": ["arquero"], "cerca": ["ala"], "chico": ["arquero"], "bloq": ["arquero"], "beto": ["ala"], "pivot": ["pivot"], "ana": ["arquero"]]
        let lista = Disponibles.filtrar(perfiles: perfiles, puestos: puestos, partido: partido, bloqueados: Set(["bloq"]))
        let ids: [String] = lista.map { $0.id }
        #expect(ids == ["cerca", "lejos"])
        #expect(lista[0].puesto == Posicion.ala)
        #expect(lista[0].km == 1)
        #expect(lista[1].km == 6)
    }

    @Test func buscarJugadoresNoRepiteInvitadosNiPuestosLlenos() {
        var partido = Partido(id: "p", formato: Formato.cinco, direccion: "", zona: "", lugar: Coordenada.inicial, fecha: Date(), organizadorId: "ana", organizadorNombre: "Ana", cupos: [Cupo(posicion: Posicion.arquero, cantidad: 1)], aceptados: [:])
        #expect(Disponibles.faltan(partido) == [Posicion.arquero])
        partido.invitados["gabi"] = "arquero"
        let gabi = Perfil(id: "gabi", nombre: "Gabi", puestos: [:], zona: "", punto: Coordenada.inicial, radioKm: 5, appMapas: AppMapas.sistema)
        let lista = Disponibles.filtrar(perfiles: [gabi], puestos: ["gabi": ["arquero"]], partido: partido, bloqueados: Set<String>())
        #expect(lista.isEmpty)
        partido.aceptados["caro"] = "arquero"
        #expect(Disponibles.faltan(partido).isEmpty)
        #expect(Disponibles.distanciaRedondeada(0.2) == 1)
        #expect(Disponibles.celdasAlrededor(Coordenada.inicial).count == 9)
        let celda: String = Disponibles.celda(Coordenada(latitud: -34.61, longitud: -58.41))
        #expect(celda == "1107_2431")
    }

    // Votación de día y hora: gana el más votado; si empatan, el que es antes.
    @Test func votacionDeHorarioEligeLaGanadora() {
        let jueves = Date().addingTimeInterval(86400.0)
        let viernes = Date().addingTimeInterval(172800.0)
        var e = Encuesta(id: "e", grupoId: "g", autorId: "ana", autorNombre: "Ana", pregunta: "¿Qué día jugamos?", opciones: ["jue", "vie"], fecha: Date())
        e.horarios = [jueves, viernes]
        #expect(e.esHorario)
        #expect(e.ganadora() == nil)
        e.votos = ["a": 1, "b": 1, "c": 0]
        #expect(e.ganadora() == 1)
        e.votos = ["a": 1, "c": 0]
        #expect(e.ganadora() == 0)
        #expect(Encuesta.horariosValidos([jueves, viernes]))
        #expect(!Encuesta.horariosValidos([jueves]))
        #expect(!Encuesta.horariosValidos([Date().addingTimeInterval(-60.0), viernes]))
    }

    // Feed: sin lo mío, sin bloqueados, sin lo viejo, lo más nuevo primero.
    @Test func feedDeAmigosFiltraYOrdena() {
        let ahora = Date()
        let lista: [Actividad] = [
            Actividad(id: "1", autorId: "nico", autorNombre: "Nico", tipo: "partido", texto: "armó", fecha: ahora.addingTimeInterval(-3600.0)),
            Actividad(id: "2", autorId: "sofi", autorNombre: "Sofi", tipo: "logro", texto: "logro", fecha: ahora.addingTimeInterval(-60.0)),
            Actividad(id: "3", autorId: "yo", autorNombre: "Yo", tipo: "sumo", texto: "mío", fecha: ahora),
            Actividad(id: "4", autorId: "malo", autorNombre: "Malo", tipo: "sumo", texto: "bloq", fecha: ahora),
            Actividad(id: "5", autorId: "nico", autorNombre: "Nico", tipo: "sumo", texto: "viejo", fecha: ahora.addingTimeInterval(-20.0 * 86400.0)),
        ]
        let feed = Actividad.feed(lista, yo: "yo", bloqueados: Set(["malo"]), ahora: ahora)
        let ids: [String] = feed.map { $0.id }
        #expect(ids == ["2", "1"])
        #expect(Actividad.hace(ahora.addingTimeInterval(-300.0), ahora: ahora) == "hace 5 min")
        #expect(Actividad.hace(ahora.addingTimeInterval(-90000.0), ahora: ahora) == "ayer")
    }

    // Fotos del partido: se ocultan con 2 reportes o si las reporté yo; se suben de -30 min a +7 días.
    @Test func fotosDelPartidoVisibilidadYVentana() {
        var foto = FotoPartido(id: "beto_1", autorId: "beto", autorNombre: "Beto", fecha: Date())
        #expect(foto.visible(para: "ana"))
        foto.reportes = ["ana"]
        #expect(!foto.visible(para: "ana"))
        #expect(foto.visible(para: "caro"))
        foto.reportes = ["ana", "dani"]
        #expect(!foto.visible(para: "caro"))
        let ahora = Date()
        let partido = Partido(id: "p", formato: Formato.cinco, direccion: "", zona: "", lugar: Coordenada.inicial, fecha: ahora, organizadorId: "ana", organizadorNombre: "Ana", cupos: [], aceptados: [:])
        #expect(FotoPartido.puedeSubir(partido, ahora: ahora.addingTimeInterval(3600.0)))
        #expect(!FotoPartido.puedeSubir(partido, ahora: ahora.addingTimeInterval(-7200.0)))
        #expect(!FotoPartido.puedeSubir(partido, ahora: ahora.addingTimeInterval(8.0 * 86400.0)))
    }

    // Encuestas: un horario que pasó no sirve; se cierran solas o las cierra el autor.
    @Test func encuestasVencenYSeCierran() {
        let ahora = Date()
        var e = Encuesta(id: "e", grupoId: "g", autorId: "ana", autorNombre: "Ana", pregunta: "¿Cuándo?", opciones: ["a", "b"], fecha: ahora)
        e.horarios = [ahora.addingTimeInterval(-3600.0), ahora.addingTimeInterval(86400.0)]
        e.votos = ["x": 0, "y": 0, "z": 1]
        #expect(e.vencida(0, ahora: ahora))
        #expect(!e.vencida(1, ahora: ahora))
        #expect(e.abierta(ahora: ahora))
        #expect(e.ganadoraVigente(ahora: ahora) == nil)
        #expect(!e.abierta(ahora: ahora.addingTimeInterval(2.0 * 86400.0)))
        var comun = Encuesta(id: "c", grupoId: "g", autorId: "ana", autorNombre: "Ana", pregunta: "¿Pizza?", opciones: ["sí", "no"], fecha: ahora)
        #expect(comun.abierta(ahora: ahora))
        #expect(!comun.abierta(ahora: ahora.addingTimeInterval(8.0 * 86400.0)))
        comun.cerrada = true
        #expect(!comun.abierta(ahora: ahora))
    }

    // Widget: el próximo partido mío no cancelado; uno empezado hace menos de 2 h sigue.
    @Test func widgetEligeElProximoPartido() {
        let ahora = Date()
        func p(_ id: String, _ horas: Double, org: String, acept: [String: String] = [:], cancelado: Bool = false) -> Partido {
            var x = Partido(id: id, formato: Formato.cinco, direccion: "C", zona: "", lugar: Coordenada.inicial, fecha: ahora.addingTimeInterval(horas * 3600.0), organizadorId: org, organizadorNombre: "", cupos: [], aceptados: acept)
            x.cancelado = cancelado
            return x
        }
        let lista = [p("lejos", 48.0, org: "yo"), p("cancelado", 2.0, org: "yo", cancelado: true), p("ajeno", 1.0, org: "otro"), p("juego", 5.0, org: "otro", acept: ["yo": "ala"]), p("viejo", -3.0, org: "yo")]
        #expect(ResumenWidget.elegir(lista, yo: "yo", ahora: ahora)?.id == "juego")
        let empezado = [p("ya", -1.0, org: "yo"), p("despues", 5.0, org: "yo")]
        #expect(ResumenWidget.elegir(empezado, yo: "yo", ahora: ahora)?.id == "ya")
        #expect(ResumenWidget.elegir([], yo: "yo", ahora: ahora) == nil)
    }

    // Link de grupo: se lee el código de las dos formas y se rechaza lo que no es.
    @Test func linkDeGrupo() {
        #expect(Grupo.codigoDeEnlace("https://uchalabs.pages.dev/g/ABCDE23456") == "ABCDE23456")
        #expect(Grupo.codigoDeEnlace("onefutbol://grupo/abcde23456") == "ABCDE23456")
        #expect(Grupo.codigoDeEnlace("https://uchalabs.pages.dev/g/CORTO") == nil)
        #expect(Grupo.codigoDeEnlace("https://uchalabs.pages.dev/p/ABCDE23456") == nil)
        let c = Grupo.nuevoCodigo()
        #expect(c.count == 10)
        #expect(Grupo.codigoDeEnlace("onefutbol://grupo/" + c) == c)
    }

    @Test func climaDelWidget() {
        #expect(ResumenWidget.textoClima(nil) == "")
        #expect(ResumenWidget.textoClima(Clima(temperatura: 23.6, uv: 3.0, nubes: 10, lluvia: 40, esDeDia: true)) == "24° · 40 % de lluvia")
        #expect(ResumenWidget.textoClima(Clima(temperatura: 18.0, uv: 0.0, nubes: 0, lluvia: 5, esDeDia: false)) == "18° · sin lluvia")
    }

    // Widget: qué modo muestra según el momento (spec 018).
    @Test func widgetCambiaSegunElMomento() {
        let ahora = Date()
        func p(_ id: String, _ horas: Double, org: String) -> Partido {
            Partido(id: id, formato: Formato.cinco, direccion: "C", zona: "", lugar: Coordenada.inicial, fecha: ahora.addingTimeInterval(horas * 3600.0), organizadorId: org, organizadorNombre: "", cupos: [], aceptados: [:])
        }
        // Recién jugado: terminó hace poco (empezó hace 3 h), no si fue hace 2 días.
        #expect(ResumenWidget.recienJugado([p("ayer", -48.0, org: "yo"), p("recien", -3.0, org: "yo")], yo: "yo", ahora: ahora)?.id == "recien")
        #expect(ResumenWidget.recienJugado([p("jugando", -1.0, org: "yo")], yo: "yo", ahora: ahora) == nil)
        // Cerca: cuenta los que buscan gente hoy y elige el más cercano.
        let c = ResumenWidget.cerca([(partido: p("a", 3.0, org: "x"), km: 4.0, libres: 2), (partido: p("b", 5.0, org: "x"), km: 1.25, libres: 1), (partido: p("lleno", 2.0, org: "x"), km: 0.5, libres: 0), (partido: p("mañana", 30.0, org: "x"), km: 0.3, libres: 1)], ahora: ahora)
        #expect(c?.grande == "2")
        #expect(c?.id == "b")
        let textoCerca: String = c?.falta ?? ""
        #expect(textoCerca.hasPrefix("El más cerca: 1,"))
        #expect(textoCerca.hasSuffix("km · falta 1"))
        // Votación: la abierta en la que no voté.
        var e = Encuesta(id: "e", grupoId: "g", autorId: "x", autorNombre: "X", pregunta: "¿Cuándo?", opciones: ["Jue", "Vie"], fecha: ahora)
        e.votos = ["a": 1, "b": 1, "c": 0]
        let v = ResumenWidget.votacion([(grupoId: "g", grupo: "Los Pibes", encuesta: e)], yo: "yo", ahora: ahora)
        #expect(v?.opciones == ["Vie", "Jue"])
        #expect(v?.votos == [2, 1])
        e.votos["yo"] = 0
        #expect(ResumenWidget.votacion([(grupoId: "g", grupo: "Los Pibes", encuesta: e)], yo: "yo", ahora: ahora) == nil)
        // Prioridad: el partido de hoy gana; si es en días, antes va lo recién jugado.
        let hoy = ResumenWidget(id: "hoy", fecha: ahora.addingTimeInterval(3600.0), cancha: "", libres: 0)
        let enDias = ResumenWidget(id: "dias", fecha: ahora.addingTimeInterval(72.0 * 3600.0), cancha: "", libres: 0)
        let desp = ResumenWidget(modo: "despues", id: "d", fecha: ahora, cancha: "", libres: 0)
        #expect(ResumenWidget.decidir(proximo: hoy, despues: desp, votacion: v, cerca: c, ahora: ahora)?.id == "hoy")
        #expect(ResumenWidget.decidir(proximo: enDias, despues: desp, votacion: nil, cerca: c, ahora: ahora)?.id == "d")
        #expect(ResumenWidget.decidir(proximo: enDias, despues: nil, votacion: nil, cerca: c, ahora: ahora)?.id == "dias")
        #expect(ResumenWidget.decidir(proximo: nil, despues: nil, votacion: nil, cerca: c, ahora: ahora)?.modo == "cerca")
        // Spec 019: racha y preferencia.
        var est = Estadisticas()
        est.racha = 3
        est.mejorRacha = 5
        est.jugados = 12
        let r = ResumenWidget.racha(est, ahora: ahora)
        #expect(r.grande == "3 semanas")
        #expect(r.detalle == "Esta semana todavía no jugaste")
        #expect(r.falta == "Mejor: 5 · 12 partidos")
        #expect(ResumenWidget.racha(Estadisticas(), ahora: ahora).grande == "Arrancá tu racha")
        #expect(ResumenWidget.decidir(proximo: hoy, despues: nil, votacion: nil, cerca: c, racha: r, muestra: "racha", ahora: ahora)?.id == "hoy")
        #expect(ResumenWidget.decidir(proximo: enDias, despues: desp, votacion: v, cerca: c, racha: r, muestra: "racha", ahora: ahora)?.modo == "racha")
        #expect(ResumenWidget.decidir(proximo: nil, despues: desp, votacion: nil, cerca: c, racha: r, muestra: "cerca", ahora: ahora)?.modo == "cerca")
        #expect(ResumenWidget.decidir(proximo: nil, despues: nil, votacion: nil, cerca: nil, racha: r, muestra: "cerca", ahora: ahora)?.modo == "racha")
        #expect(ResumenWidget.decidir(proximo: nil, despues: nil, votacion: nil, cerca: nil, racha: r, ahora: ahora)?.modo == "racha")
    }

    @Test func datosDeCanchas() {
        #expect(Canchas.idDatos("Cancha del Parque ") == "cancha-del-parque")
        #expect(Canchas.idDatos("Fútbol 5 Ñandú / Sede 2") == "futbol-5-nandu-sede-2")
        #expect(Canchas.limpiarTelefono("11 5555-4444") == "5491155554444")
        #expect(Canchas.limpiarTelefono("011 5555 4444") == "5491155554444")
        #expect(Canchas.limpiarTelefono("+54 9 11 5555 4444") == "5491155554444")
        #expect(Canchas.limpiarTelefono("1234") == "")
        #expect(Canchas.textoPrecio(30000) == "$ 30.000 la hora")
        #expect(Canchas.textoPrecio(950) == "$ 950 la hora")
        #expect(Canchas.textoPrecio(1000000) == "$ 1.000.000 la hora")
        let ahora = Date(timeIntervalSince1970: 1_800_000_000.0)
        #expect(Canchas.haceCuanto(ahora.addingTimeInterval(-3600.0), ahora: ahora) == "hoy")
        #expect(Canchas.haceCuanto(ahora.addingTimeInterval(-5.0 * 86400.0), ahora: ahora) == "hace 5 días")
        let viejo = DatosCancha(telefono: "", precioHora: 1, actualizado: ahora.addingTimeInterval(-200.0 * 86400.0))
        #expect(Canchas.viejos(viejo, ahora: ahora))
    }

}
