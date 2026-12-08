import SwiftUI
import MigaKit

extension Color {
    static let migaCrema = Color(red: 0.98, green: 0.92, blue: 0.80)
    static let migaCremaClaro = Color(red: 1.00, green: 0.98, blue: 0.93)
    static let migaBrote = Color(red: 0.52, green: 0.74, blue: 0.44)
    static let migaCafe = Color(red: 0.33, green: 0.24, blue: 0.20)
    static let migaRosa = Color(red: 0.98, green: 0.65, blue: 0.68)
}

/// Miga dibujada con formas: una bolita tipo mochi color crema con dos brotes.
struct MigaView: View {
    var expresion: Expresion
    var delgadez: Double
    var nivel: NivelCarino = .desconocidos
    var tamano: CGFloat = 220

    @State private var respirando = false

    var body: some View {
        let ancho = tamano * (1 - 0.28 * delgadez)
        let alto = tamano * 0.80

        ZStack {
            brotes(alto: alto)

            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [.migaCremaClaro, .migaCrema],
                        center: UnitPoint(x: 0.4, y: 0.3),
                        startRadius: 0,
                        endRadius: tamano * 0.6
                    )
                )
                .frame(width: ancho, height: alto)
                .shadow(color: .black.opacity(0.10), radius: tamano * 0.04, y: tamano * 0.03)

            cachetes(ancho: ancho)
            CaraMiga(expresion: expresion, tamano: tamano)
        }
        .frame(width: tamano, height: tamano)
        .scaleEffect(
            x: respirando ? 1.03 : 0.98,
            y: respirando ? 0.97 : 1.02,
            anchor: .bottom
        )
        .animation(.easeInOut(duration: expresion == .triste ? 2.6 : 1.8).repeatForever(autoreverses: true), value: respirando)
        .animation(.spring(duration: 0.6), value: delgadez)
        .onAppear { respirando = true }
    }

    private func brotes(alto: CGFloat) -> some View {
        let hoja = CGSize(width: tamano * 0.14, height: tamano * 0.22)
        let arriba = -alto / 2 - hoja.height * 0.35
        let caidos = expresion == .triste || expresion == .hambrienta
        return ZStack {
            Brote()
                .fill(Color.migaBrote)
                .frame(width: hoja.width, height: hoja.height)
                .rotationEffect(.degrees(caidos ? -55 : -25), anchor: .bottom)
                .offset(x: -tamano * 0.05, y: arriba)
            Brote()
                .fill(Color.migaBrote)
                .frame(width: hoja.width, height: hoja.height)
                .rotationEffect(.degrees(caidos ? 55 : 25), anchor: .bottom)
                .offset(x: tamano * 0.05, y: arriba)
            if nivel >= .mejoresAmigos {
                // Brote nuevo que le sale al ser mejores amigos.
                Brote()
                    .fill(Color.migaBrote.opacity(0.85))
                    .frame(width: hoja.width * 0.7, height: hoja.height * 0.8)
                    .offset(y: arriba - hoja.height * 0.1)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: caidos)
    }

    private func cachetes(ancho: CGFloat) -> some View {
        HStack(spacing: ancho * 0.42) {
            Circle().fill(Color.migaRosa.opacity(0.45))
            Circle().fill(Color.migaRosa.opacity(0.45))
        }
        .frame(height: tamano * 0.09)
        .offset(y: tamano * 0.07)
    }
}

struct CaraMiga: View {
    var expresion: Expresion
    var tamano: CGFloat

    var body: some View {
        let grosor = tamano * 0.022
        VStack(spacing: tamano * 0.05) {
            HStack(spacing: tamano * 0.22) {
                ojo
                ojo
            }
            boca(grosor: grosor)
        }
        .offset(y: tamano * 0.02)
        .animation(.easeInOut(duration: 0.3), value: expresion)
    }

    @ViewBuilder
    private var ojo: some View {
        let lado = tamano * 0.07
        switch expresion {
        case .feliz:
            Arco()
                .stroke(Color.migaCafe, style: StrokeStyle(lineWidth: tamano * 0.022, lineCap: .round))
                .frame(width: lado * 1.4, height: lado * 0.7)
        case .empachada:
            Capsule()
                .fill(Color.migaCafe)
                .frame(width: lado * 1.3, height: tamano * 0.022)
        case .triste:
            Circle()
                .fill(Color.migaCafe)
                .frame(width: lado * 0.85, height: lado * 0.85)
                .offset(y: lado * 0.2)
        case .tranquila, .hambrienta:
            Circle()
                .fill(Color.migaCafe)
                .frame(width: lado, height: lado)
        }
    }

    @ViewBuilder
    private func boca(grosor: CGFloat) -> some View {
        let estilo = StrokeStyle(lineWidth: grosor, lineCap: .round)
        switch expresion {
        case .hambrienta:
            Ellipse()
                .stroke(Color.migaCafe, style: estilo)
                .frame(width: tamano * 0.07, height: tamano * 0.08)
        case .feliz:
            Boca(curva: 1).stroke(Color.migaCafe, style: estilo)
                .frame(width: tamano * 0.16, height: tamano * 0.07)
        case .tranquila:
            Boca(curva: 0.5).stroke(Color.migaCafe, style: estilo)
                .frame(width: tamano * 0.12, height: tamano * 0.05)
        case .triste:
            Boca(curva: -0.7).stroke(Color.migaCafe, style: estilo)
                .frame(width: tamano * 0.12, height: tamano * 0.05)
        case .empachada:
            Boca(curva: 0).stroke(Color.migaCafe, style: estilo)
                .frame(width: tamano * 0.10, height: tamano * 0.04)
        }
    }
}

/// Hoja de brote: dos curvas que se juntan arriba y abajo.
struct Brote: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.midX, y: r.maxY))
        p.addQuadCurve(to: CGPoint(x: r.midX, y: r.minY), control: CGPoint(x: r.minX - r.width * 0.3, y: r.midY))
        p.addQuadCurve(to: CGPoint(x: r.midX, y: r.maxY), control: CGPoint(x: r.maxX + r.width * 0.3, y: r.midY))
        p.closeSubpath()
        return p
    }
}

/// Boca: curva hacia abajo (sonrisa) si `curva` es positiva, hacia arriba si es negativa.
struct Boca: Shape {
    var curva: CGFloat

    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.midY))
        p.addQuadCurve(
            to: CGPoint(x: r.maxX, y: r.midY),
            control: CGPoint(x: r.midX, y: r.midY + curva * r.height)
        )
        return p
    }
}

/// Ojo feliz cerrado, en forma de "^".
struct Arco: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.maxY), control: CGPoint(x: r.midX, y: r.minY - r.height))
        return p
    }
}

#Preview {
    VStack(spacing: 30) {
        HStack {
            MigaView(expresion: .feliz, delgadez: 0, tamano: 140)
            MigaView(expresion: .hambrienta, delgadez: 0.8, tamano: 140)
        }
        HStack {
            MigaView(expresion: .triste, delgadez: 0.2, tamano: 140)
            MigaView(expresion: .empachada, delgadez: 0, nivel: .mejoresAmigos, tamano: 140)
        }
    }
}
