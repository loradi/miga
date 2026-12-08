import XCTest
@testable import MigaKit

final class MigaKitTests: XCTestCase {
    private var calendario: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }()

    /// 8 de diciembre de 2026, 10:00 UTC.
    private let inicio = Date(timeIntervalSince1970: 1_796_724_000)

    private func horas(_ h: Double) -> TimeInterval { h * 3600 }

    // MARK: Paso del tiempo

    func testHambreLlegaAlMaximoEnUnDia() {
        var e = EstadoMiga.nueva(ahora: inicio)
        e.hambre = 0
        let despues = e.avanzado(hasta: inicio + horas(24))
        XCTAssertEqual(despues.hambre, 100, accuracy: 0.001)
        let muchoDespues = e.avanzado(hasta: inicio + horas(72))
        XCTAssertEqual(muchoDespues.hambre, 100, accuracy: 0.001)
    }

    func testElTiempoHaciaAtrasNoCambiaNada() {
        let e = EstadoMiga.nueva(ahora: inicio)
        XCTAssertEqual(e.avanzado(hasta: inicio - horas(1)), e)
    }

    func testAnimoBajaMasRapidoConHambre() {
        var llena = EstadoMiga.nueva(ahora: inicio)
        llena.hambre = 0
        llena.animo = 80
        var hambrienta = llena
        hambrienta.hambre = 80

        let a = llena.avanzado(hasta: inicio + horas(2)).animo
        let b = hambrienta.avanzado(hasta: inicio + horas(2)).animo
        XCTAssertEqual(a, 80 - 2 * Reglas.animoPorHora, accuracy: 0.001)
        XCTAssertEqual(b, 80 - 2 * (Reglas.animoPorHora + Reglas.animoExtraConHambre), accuracy: 0.001)
    }

    func testAnimoNuncaBajaDeCero() {
        var e = EstadoMiga.nueva(ahora: inicio)
        e.animo = 5
        XCTAssertEqual(e.avanzado(hasta: inicio + horas(100)).animo, 0)
    }

    // MARK: Comer

    func testComerBajaElHambreYSumaCarinoSiTeniaHambre() {
        var e = EstadoMiga.nueva(ahora: inicio)
        e.hambre = 50
        let r = e.comer(ahora: inicio)
        XCTAssertEqual(r, .comio)
        XCTAssertEqual(e.hambre, 20, accuracy: 0.001)
        XCTAssertEqual(e.puntosCarino, 1)
    }

    func testComerSinHambreNoSumaCarino() {
        var e = EstadoMiga.nueva(ahora: inicio)
        e.hambre = 10
        _ = e.comer(ahora: inicio)
        XCTAssertEqual(e.hambre, 0)
        XCTAssertEqual(e.puntosCarino, 0)
    }

    func testCuatroComidasSeguidasLaEmpachan() {
        var e = EstadoMiga.nueva(ahora: inicio)
        e.hambre = 100
        for i in 0..<3 {
            XCTAssertEqual(e.comer(ahora: inicio + Double(i) * 60), .comio)
        }
        XCTAssertEqual(e.comer(ahora: inicio + 180), .seEmpacho)
        XCTAssertTrue(e.estaEmpachada(ahora: inicio + 200))
        XCTAssertEqual(e.expresion(ahora: inicio + 200), .empachada)
        XCTAssertEqual(e.comer(ahora: inicio + 240), .sigueEmpachada)
    }

    func testElEmpachoSePasa() {
        var e = EstadoMiga.nueva(ahora: inicio)
        e.empachadaHasta = inicio + horas(1)
        XCTAssertEqual(e.comer(ahora: inicio + horas(1.5)), .comio)
        XCTAssertNil(e.empachadaHasta)
    }

    func testComidasSeparadasNoCuentanComoSeguidas() {
        var e = EstadoMiga.nueva(ahora: inicio)
        for i in 0..<6 {
            XCTAssertEqual(e.comer(ahora: inicio + horas(2 * Double(i))), .comio)
        }
    }

    // MARK: Mimos

    func testMimosTienenTopeDiarioDeCarino() {
        var e = EstadoMiga.nueva(ahora: inicio)
        for _ in 0..<Reglas.maxCarinoMimosDia {
            XCTAssertEqual(e.mimar(ahora: inicio, calendario: calendario), .mimada)
        }
        XCTAssertEqual(e.mimar(ahora: inicio, calendario: calendario), .mimadaSinCarino)
        XCTAssertEqual(e.puntosCarino, Reglas.maxCarinoMimosDia)

        // Al día siguiente vuelve a contar.
        XCTAssertEqual(e.mimar(ahora: inicio + horas(24), calendario: calendario), .mimada)
        XCTAssertEqual(e.puntosCarino, Reglas.maxCarinoMimosDia + 1)
    }

    func testMimarSubeElAnimoHastaCien() {
        var e = EstadoMiga.nueva(ahora: inicio)
        e.animo = 97
        _ = e.mimar(ahora: inicio, calendario: calendario)
        XCTAssertEqual(e.animo, 100)
    }

    // MARK: Visitas

    func testVisitasDelMismoDiaNoSuman() {
        var e = EstadoMiga.nueva(ahora: inicio)
        XCTAssertEqual(e.registrarVisita(ahora: inicio + horas(5), calendario: calendario), 0)
    }

    func testRachaDeDiasSumaMasCarino() {
        var e = EstadoMiga.nueva(ahora: inicio)
        XCTAssertEqual(e.registrarVisita(ahora: inicio + horas(24), calendario: calendario), 2)
        XCTAssertEqual(e.diasSeguidos, 2)
        XCTAssertEqual(e.registrarVisita(ahora: inicio + horas(48), calendario: calendario), 3)
        XCTAssertEqual(e.diasSeguidos, 3)

        // Se salta un día: la racha vuelve a empezar.
        XCTAssertEqual(e.registrarVisita(ahora: inicio + horas(96), calendario: calendario), 1)
        XCTAssertEqual(e.diasSeguidos, 1)
        XCTAssertEqual(e.puntosCarino, 6)
    }

    // MARK: Cariño y aspecto

    func testNiveles() {
        XCTAssertEqual(NivelCarino.para(puntos: 0), .desconocidos)
        XCTAssertEqual(NivelCarino.para(puntos: 19), .desconocidos)
        XCTAssertEqual(NivelCarino.para(puntos: 20), .conocidos)
        XCTAssertEqual(NivelCarino.para(puntos: 60), .amigos)
        XCTAssertEqual(NivelCarino.para(puntos: 150), .mejoresAmigos)
        XCTAssertEqual(NivelCarino.para(puntos: 1000), .familia)
        XCTAssertNil(NivelCarino.familia.siguiente)
    }

    func testProgresoAlSiguienteNivel() {
        var e = EstadoMiga.nueva(ahora: inicio)
        e.puntosCarino = 40 // a mitad de conocidos (20) y amigos (60)
        XCTAssertEqual(e.progresoAlSiguienteNivel, 0.5, accuracy: 0.001)
        e.puntosCarino = 500
        XCTAssertEqual(e.progresoAlSiguienteNivel, 1)
    }

    func testExpresiones() {
        var e = EstadoMiga.nueva(ahora: inicio)
        e.hambre = 10
        e.animo = 90
        XCTAssertEqual(e.expresion(ahora: inicio), .feliz)
        e.animo = 50
        XCTAssertEqual(e.expresion(ahora: inicio), .tranquila)
        e.animo = 10
        XCTAssertEqual(e.expresion(ahora: inicio), .triste)
        e.hambre = 80
        XCTAssertEqual(e.expresion(ahora: inicio), .hambrienta)
    }

    func testAdelgazaConHambreYNuncaMuere() {
        var e = EstadoMiga.nueva(ahora: inicio)
        e.hambre = 50
        XCTAssertEqual(e.delgadez, 0)
        e.hambre = 80
        XCTAssertEqual(e.delgadez, 0.5, accuracy: 0.001)
        let abandonada = e.avanzado(hasta: inicio + horas(24 * 30))
        XCTAssertEqual(abandonada.delgadez, 1)
        var recuperada = abandonada
        _ = recuperada.comer(ahora: inicio + horas(24 * 30))
        XCTAssertLessThan(recuperada.delgadez, 1)
    }

    func testSeGuardaYSeRecuperaComoJSON() throws {
        var e = EstadoMiga.nueva(ahora: inicio)
        _ = e.comer(ahora: inicio)
        let data = try JSONEncoder().encode(e)
        XCTAssertEqual(try JSONDecoder().decode(EstadoMiga.self, from: data), e)
    }

    func testHayFrasesParaTodo() {
        for x in Expresion.allCases {
            XCTAssertFalse(Frases.saludo(x).isEmpty)
        }
        for r in [ResultadoAccion.comio, .seEmpacho, .sigueEmpachada, .mimada, .mimadaSinCarino] {
            XCTAssertFalse(Frases.reaccion(a: r).isEmpty)
        }
    }
}
