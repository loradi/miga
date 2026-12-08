import Foundation

/// Números que definen cómo vive Miga. Cambiarlos aquí ajusta todo el juego.
public enum Reglas {
    /// Cuánto sube el hambre por hora: llega de 0 a 100 en unas 24 horas.
    public static let hambrePorHora = 100.0 / 24.0
    /// Cuánto baja el ánimo por hora sin que pase nada.
    public static let animoPorHora = 2.0
    /// Cuánto baja el ánimo por hora, además, mientras tiene mucha hambre.
    public static let animoExtraConHambre = 3.0
    /// Desde este nivel de hambre Miga se ve hambrienta y se pone triste más rápido.
    public static let umbralHambre = 70.0

    /// Cuánto baja el hambre con cada comida.
    public static let comidaBaja = 30.0
    /// Cuánto sube el ánimo con cada comida.
    public static let comidaAnimo = 5.0
    /// Desde este nivel de hambre, comer cuenta como cuidarla y suma cariño.
    public static let hambreParaCarino = 20.0
    /// Dos comidas dentro de esta ventana cuentan como "seguidas".
    public static let ventanaComidaSeguida: TimeInterval = 60 * 60
    /// Más de estas comidas seguidas la empachan.
    public static let maxComidasSeguidas = 3
    /// Cuánto dura el empacho.
    public static let duracionEmpacho: TimeInterval = 60 * 60
    /// Cuánto baja el ánimo al empacharse.
    public static let empachoAnimo = 10.0

    /// Cuánto sube el ánimo con cada mimo.
    public static let mimoAnimo = 8.0
    /// Máximo de puntos de cariño que dan los mimos en un día.
    public static let maxCarinoMimosDia = 10

    /// Puntos de cariño por volver un día nuevo, y tope del bono por racha.
    public static let carinoPorVisita = 1
    public static let maxBonoRacha = 5
}
