import SwiftUI

/// Barra de un medidor de Miga (pancita, ánimo o cariño).
struct MedidorView: View {
    var titulo: String
    /// De 0 a 1.
    var valor: Double
    var color: Color
    var detalle: String? = nil
    var compacto = false

    var body: some View {
        VStack(alignment: .leading, spacing: compacto ? 2 : 4) {
            HStack {
                Text(titulo)
                    .font(compacto ? .caption2.weight(.semibold) : .subheadline.weight(.semibold))
                Spacer()
                if let detalle {
                    Text(detalle)
                        .font(compacto ? .caption2 : .caption)
                        .foregroundStyle(.secondary)
                }
            }
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.18))
                    Capsule()
                        .fill(color)
                        .frame(width: max(compacto ? 4 : 6, g.size.width * min(1, max(0, valor))))
                }
            }
            .frame(height: compacto ? 6 : 10)
            .animation(.easeInOut(duration: 0.4), value: valor)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(titulo)
        .accessibilityValue(detalle.map { "\($0), \(Int(valor * 100)) por ciento" } ?? "\(Int(valor * 100)) por ciento")
    }
}
