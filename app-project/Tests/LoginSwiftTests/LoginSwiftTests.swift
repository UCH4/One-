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

    @Test func filtraPorFormatoLineaPuestoYHorario() throws {
        let t = tienda()
        t.filtros = Filtros(formato: Formato.once)
        #expect(t.disponibles().map { $0.id } == ["p5"])
        t.filtros = Filtros(linea: Linea.defensa)
        #expect(t.disponibles().map { $0.id } == ["p4", "p5"])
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
        #expect(Localidades.partidos.count == 136)
        #expect(Localidades.partidos.first == "Capital Federal")
        #expect(Localidades.buscar("llavallol").first?.partido == "Lomas de Zamora")
        #expect(Localidades.buscar("turde").first?.nombre == "Turdera")
        #expect(Localidades.buscar("nunez").first?.nombre == "Núñez")
        #expect(Localidades.de("Lomas de Zamora").contains(where: { $0.nombre == "Banfield" }))
        #expect(Localidades.buscar("x").isEmpty)
        let adrogue = Coordenada(latitud: -34.7985, longitud: -58.3920)
        #expect(Localidades.precisar("Almirante Brown", en: adrogue) == "Adrogué")
        #expect(Localidades.precisar("Palermo", en: adrogue) == "Palermo")
        #expect(Localidades.precisar("Gran Buenos Aires", en: adrogue) == "Adrogué")
        #expect(Localidades.precisar("", en: Coordenada(latitud: -31.4, longitud: -64.2)) == "")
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
        t.crear(formato: Formato.siete, direccion: "Cancha nueva", zona: "Almagro", lugar: lugar, fecha: Date().addingTimeInterval(7200.0), cupos: [Cupo(posicion: Posicion.arquero, cantidad: 1), Cupo(posicion: Posicion.defensor, cantidad: 0)])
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
}
