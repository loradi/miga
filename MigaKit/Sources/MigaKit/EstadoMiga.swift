import Foundation

/// Todo lo que hay que guardar de Miga. Es un valor simple: se guarda como JSON
/// y el estado actual se calcula según el tiempo que pasó desde `actualizado`.
public struct EstadoMiga: Codable, Equatable, Sendable {
    /// 0 = llena, 100 = muerta de hambre (pero nunca se muere).
    public var hambre: Double
    /// 0 = muy triste, 100 = feliz.
    public var animo: Double
    /// Puntos de la relación. Solo suben.
    public var puntosCarino: Int

    /// Última vez que se calculó el estado.
    public var actualizado: Date

    public var ultimaComida: Date?
    public var comidasSeguidas: Int
    public var empachadaHasta: Date?

    public var ultimaVisita: Date
    public var diasSeguidos: Int

    public var carinoPorMimosHoy: Int
    public var diaDeMimos: Date

    public init(
        hambre: Double,
        animo: Double,
        puntosCarino: Int,
        actualizado: Date,
        ultimaComida: Date? = nil,
        comidasSeguidas: Int = 0,
        empachadaHasta: Date? = nil,
        ultimaVisita: Date,
        diasSeguidos: Int = 1,
        carinoPorMimosHoy: Int = 0,
        diaDeMimos: Date
    ) {
        self.hambre = hambre
        self.animo = animo
        self.puntosCarino = puntosCarino
        self.actualizado = actualizado
        self.ultimaComida = ultimaComida
        self.comidasSeguidas = comidasSeguidas
        self.empachadaHasta = empachadaHasta
        self.ultimaVisita = ultimaVisita
        self.diasSeguidos = diasSeguidos
        self.carinoPorMimosHoy = carinoPorMimosHoy
        self.diaDeMimos = diaDeMimos
    }

    /// Miga recién llegada: con un poco de hambre y de buen ánimo.
    public static func nueva(ahora: Date) -> EstadoMiga {
        EstadoMiga(
            hambre: 30,
            animo: 70,
            puntosCarino: 0,
            actualizado: ahora,
            ultimaVisita: ahora,
            diaDeMimos: ahora
        )
    }
}
