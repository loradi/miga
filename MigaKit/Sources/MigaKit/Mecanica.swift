import Foundation

/// Lo que pasó al cuidar a Miga, para elegir su reacción.
public enum ResultadoAccion: Equatable, Sendable {
    case comio
    case seEmpacho
    case sigueEmpachada
    case mimada
    case mimadaSinCarino
}

extension EstadoMiga {
    /// El estado después de que pasa el tiempo hasta `ahora`.
    /// No necesita que la app corra en segundo plano: se calcula al abrirla.
    public func avanzado(hasta ahora: Date) -> EstadoMiga {
        guard ahora > actualizado else { return self }
        var e = self
        let horas = ahora.timeIntervalSince(actualizado) / 3600

        e.hambre = min(100, hambre + horas * Reglas.hambrePorHora)

        // Horas de este tramo que pasó con mucha hambre.
        let horasHastaUmbral = max(0, (Reglas.umbralHambre - hambre) / Reglas.hambrePorHora)
        let horasConHambre = max(0, horas - horasHastaUmbral)
        e.animo = max(0, animo - horas * Reglas.animoPorHora - horasConHambre * Reglas.animoExtraConHambre)

        if let fin = empachadaHasta, ahora >= fin {
            e.empachadaHasta = nil
        }
        e.actualizado = ahora
        return e
    }

    public func estaEmpachada(ahora: Date) -> Bool {
        if let fin = empachadaHasta { return ahora < fin }
        return false
    }

    /// Registra que abriste la app. Un día nuevo suma cariño, más si es una racha.
    /// Devuelve los puntos de cariño ganados (0 si ya la visitaste hoy).
    @discardableResult
    public mutating func registrarVisita(ahora: Date, calendario: Calendar = .current) -> Int {
        if calendario.isDate(ultimaVisita, inSameDayAs: ahora) || ahora < ultimaVisita {
            return 0
        }
        let ayer = calendario.date(byAdding: .day, value: -1, to: ahora) ?? ahora
        if calendario.isDate(ultimaVisita, inSameDayAs: ayer) {
            diasSeguidos += 1
        } else {
            diasSeguidos = 1
        }
        ultimaVisita = ahora
        let ganados = Reglas.carinoPorVisita + min(diasSeguidos - 1, Reglas.maxBonoRacha)
        puntosCarino += ganados
        return ganados
    }

    /// Darle de comer. Más de 3 comidas seguidas la empachan un rato.
    public mutating func comer(ahora: Date) -> ResultadoAccion {
        self = avanzado(hasta: ahora)

        if estaEmpachada(ahora: ahora) {
            return .sigueEmpachada
        }

        if let ultima = ultimaComida, ahora.timeIntervalSince(ultima) < Reglas.ventanaComidaSeguida {
            comidasSeguidas += 1
        } else {
            comidasSeguidas = 1
        }
        ultimaComida = ahora

        if comidasSeguidas > Reglas.maxComidasSeguidas {
            empachadaHasta = ahora.addingTimeInterval(Reglas.duracionEmpacho)
            animo = max(0, animo - Reglas.empachoAnimo)
            comidasSeguidas = 0
            return .seEmpacho
        }

        let teniaHambre = hambre >= Reglas.hambreParaCarino
        hambre = max(0, hambre - Reglas.comidaBaja)
        animo = min(100, animo + Reglas.comidaAnimo)
        if teniaHambre {
            puntosCarino += 1
        }
        return .comio
    }

    /// Hacerle mimos. Siempre sube el ánimo; el cariño por mimos tiene un tope diario.
    public mutating func mimar(ahora: Date, calendario: Calendar = .current) -> ResultadoAccion {
        self = avanzado(hasta: ahora)
        animo = min(100, animo + Reglas.mimoAnimo)

        if !calendario.isDate(diaDeMimos, inSameDayAs: ahora) {
            diaDeMimos = ahora
            carinoPorMimosHoy = 0
        }
        if carinoPorMimosHoy < Reglas.maxCarinoMimosDia {
            carinoPorMimosHoy += 1
            puntosCarino += 1
            return .mimada
        }
        return .mimadaSinCarino
    }
}
