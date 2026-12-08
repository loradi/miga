import Foundation

/// Niveles de la relación con Miga. Cada uno desbloquea cosas nuevas.
public enum NivelCarino: Int, CaseIterable, Comparable, Sendable {
    case desconocidos
    case conocidos
    case amigos
    case mejoresAmigos
    case familia

    public var puntosMinimos: Int {
        switch self {
        case .desconocidos: return 0
        case .conocidos: return 20
        case .amigos: return 60
        case .mejoresAmigos: return 150
        case .familia: return 300
        }
    }

    public var nombre: String {
        switch self {
        case .desconocidos: return "Desconocidos"
        case .conocidos: return "Conocidos"
        case .amigos: return "Amigos"
        case .mejoresAmigos: return "Mejores amigos"
        case .familia: return "Familia"
        }
    }

    public var siguiente: NivelCarino? {
        NivelCarino(rawValue: rawValue + 1)
    }

    public static func para(puntos: Int) -> NivelCarino {
        allCases.last { puntos >= $0.puntosMinimos } ?? .desconocidos
    }

    public static func < (a: NivelCarino, b: NivelCarino) -> Bool {
        a.rawValue < b.rawValue
    }
}

extension EstadoMiga {
    public var nivel: NivelCarino {
        NivelCarino.para(puntos: puntosCarino)
    }

    /// De 0 a 1: cuánto falta para el siguiente nivel (1 si ya es familia).
    public var progresoAlSiguienteNivel: Double {
        guard let siguiente = nivel.siguiente else { return 1 }
        let desde = nivel.puntosMinimos
        let tramo = Double(siguiente.puntosMinimos - desde)
        return min(1, max(0, Double(puntosCarino - desde) / tramo))
    }
}
