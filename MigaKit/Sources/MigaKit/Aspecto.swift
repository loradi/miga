import Foundation

/// La cara que pone Miga.
public enum Expresion: String, CaseIterable, Sendable {
    case feliz
    case tranquila
    case triste
    case hambrienta
    case empachada
}

extension EstadoMiga {
    public func expresion(ahora: Date) -> Expresion {
        if estaEmpachada(ahora: ahora) { return .empachada }
        if hambre >= Reglas.umbralHambre { return .hambrienta }
        if animo < 30 { return .triste }
        if animo >= 70 { return .feliz }
        return .tranquila
    }

    /// 0 = rellenita, 1 = muy delgada. Empieza a adelgazar cuando pasa hambre.
    public var delgadez: Double {
        let desde = 60.0
        guard hambre > desde else { return 0 }
        return min(1, (hambre - desde) / (100 - desde))
    }
}
