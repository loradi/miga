import Foundation
import Observation
import MigaKit

/// Guarda el estado de Miga en el dispositivo y lo expone a las pantallas.
/// En el paso 5 el iPhone y el reloj se sincronizarán; por ahora cada uno guarda su propia Miga.
@MainActor
@Observable
final class MigaStore {
    private(set) var estado: EstadoMiga
    private(set) var mensaje: String

    @ObservationIgnored private let defaults: UserDefaults
    private static let clave = "estadoMiga.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let ahora = Date.now
        if let data = defaults.data(forKey: Self.clave),
           let guardado = try? JSONDecoder().decode(EstadoMiga.self, from: data) {
            estado = guardado
        } else {
            estado = .nueva(ahora: ahora)
        }
        mensaje = "¡Hola! Soy Miga."
        refrescar(saludar: true)
    }

    var expresion: Expresion {
        estado.expresion(ahora: .now)
    }

    /// Calcula el estado según el tiempo que pasó. Llamar al abrir la app y cada minuto.
    func refrescar(saludar: Bool = false) {
        let ahora = Date.now
        estado = estado.avanzado(hasta: ahora)
        let ganados = estado.registrarVisita(ahora: ahora)
        if ganados > 0 {
            mensaje = Frases.racha(dias: estado.diasSeguidos)
        } else if saludar {
            mensaje = Frases.saludo(expresion).randomElement() ?? mensaje
        }
        guardar()
    }

    func comer() {
        let resultado = estado.comer(ahora: .now)
        decir(resultado)
    }

    func mimar() {
        let resultado = estado.mimar(ahora: .now)
        decir(resultado)
    }

    private func decir(_ resultado: ResultadoAccion) {
        mensaje = Frases.reaccion(a: resultado).randomElement() ?? mensaje
        guardar()
    }

    private func guardar() {
        if let data = try? JSONEncoder().encode(estado) {
            defaults.set(data, forKey: Self.clave)
        }
    }
}
