import Foundation

/// Lo que dice Miga. En la fase 1 son frases escritas a mano.
public enum Frases {
    public static func reaccion(a resultado: ResultadoAccion) -> [String] {
        switch resultado {
        case .comio:
            return ["¡Ñam! Qué rico.", "Mmm, gracias. Me siento mejor.", "¡Pancita feliz!"]
        case .seEmpacho:
            return ["Uy… comí demasiado. Necesito descansar un ratito.", "No más, por favor. Me duele la pancita."]
        case .sigueEmpachada:
            return ["Todavía estoy llena… luego, ¿sí?", "Ahorita no me cabe nada."]
        case .mimada:
            return ["Jiji, ¡cosquillas!", "Me encanta cuando haces eso.", "Más, más."]
        case .mimadaSinCarino:
            return ["Jiji. Hoy ya me diste muchos mimos.", "Hoy estoy muy consentida."]
        }
    }

    public static func saludo(_ expresion: Expresion) -> [String] {
        switch expresion {
        case .feliz:
            return ["¡Hola! Qué bueno verte.", "¡Volviste! Estaba pensando en ti."]
        case .tranquila:
            return ["Hola. ¿Cómo va tu día?", "Aquí estoy, tranquilita."]
        case .triste:
            return ["Te extrañé…", "Me sentía un poco sola."]
        case .hambrienta:
            return ["Tengo hambre… ¿me das algo?", "Mi pancita está haciendo ruidos."]
        case .empachada:
            return ["Comí demasiado… estoy descansando."]
        }
    }

    public static func racha(dias: Int) -> String {
        dias > 1 ? "¡Llevamos \(dias) días seguidos juntos!" : "¡Qué bueno que volviste!"
    }
}
