import SwiftUI
import MigaKit

/// Pantalla del reloj: Miga, lo que dice y los botones para cuidarla.
struct WatchCasaView: View {
    @Environment(MigaStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    private let reloj = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        let e = store.estado
        ScrollView {
            VStack(spacing: 8) {
                MigaView(expresion: store.expresion, delgadez: e.delgadez, nivel: e.nivel, tamano: 96)
                    .onTapGesture { store.mimar() }
                    .accessibilityElement()
                    .accessibilityLabel("Miga")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityHint("Tócala para hacerle mimos")

                Text(store.mensaje)
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .animation(.default, value: store.mensaje)

                HStack {
                    Button { store.comer() } label: {
                        Label("Comer", systemImage: "fork.knife")
                    }
                    Button { store.mimar() } label: {
                        Label("Mimar", systemImage: "heart.fill")
                    }
                }
                .labelStyle(.iconOnly)
                .tint(.brown)

                VStack(spacing: 6) {
                    MedidorView(titulo: "Pancita", valor: (100 - e.hambre) / 100, color: .orange, compacto: true)
                    MedidorView(titulo: "Ánimo", valor: e.animo / 100, color: .pink, compacto: true)
                    MedidorView(titulo: "Cariño", valor: e.progresoAlSiguienteNivel, color: .purple, detalle: e.nivel.nombre, compacto: true)
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 4)
        }
        .onReceive(reloj) { _ in store.refrescar() }
        .onChange(of: scenePhase) { _, fase in
            if fase == .active { store.refrescar(saludar: true) }
        }
    }
}

#Preview {
    WatchCasaView()
        .environment(MigaStore(defaults: UserDefaults(suiteName: "preview")!))
}
