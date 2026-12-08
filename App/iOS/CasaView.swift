import SwiftUI
import MigaKit

/// Pantalla principal en el iPhone: Miga, sus medidores y los botones para cuidarla.
struct CasaView: View {
    @Environment(MigaStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    private let reloj = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        let e = store.estado
        VStack(spacing: 20) {
            Text(store.mensaje)
                .font(.title3)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding(.horizontal)
                .animation(.default, value: store.mensaje)

            Spacer(minLength: 0)

            MigaView(expresion: store.expresion, delgadez: e.delgadez, nivel: e.nivel)
                .onTapGesture { store.mimar() }
                .accessibilityElement()
                .accessibilityLabel("Miga")
                .accessibilityAddTraits(.isButton)
                .accessibilityHint("Tócala para hacerle mimos")

            Spacer(minLength: 0)

            VStack(spacing: 14) {
                MedidorView(titulo: "Pancita", valor: (100 - e.hambre) / 100, color: .orange)
                MedidorView(titulo: "Ánimo", valor: e.animo / 100, color: .pink)
                MedidorView(titulo: "Cariño", valor: e.progresoAlSiguienteNivel, color: .purple, detalle: e.nivel.nombre)
            }
            .padding(.horizontal, 28)

            HStack(spacing: 12) {
                BotonAccion(titulo: "Comer", icono: "fork.knife") { store.comer() }
                BotonAccion(titulo: "Mimar", icono: "heart.fill") { store.mimar() }
                BotonAccion(titulo: "Hablar", icono: "mic.fill") {}
                    .disabled(true)
                    .accessibilityHint("Muy pronto")
            }
            .padding(.horizontal)
        }
        .padding(.vertical)
        .background(
            LinearGradient(
                colors: [Color(red: 1.0, green: 0.97, blue: 0.92), Color(red: 0.93, green: 0.96, blue: 0.90)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .onReceive(reloj) { _ in store.refrescar() }
        .onChange(of: scenePhase) { _, fase in
            if fase == .active { store.refrescar(saludar: true) }
        }
    }
}

struct BotonAccion: View {
    let titulo: String
    let icono: String
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            VStack(spacing: 6) {
                Image(systemName: icono).font(.title2)
                Text(titulo).font(.footnote.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
        }
        .buttonStyle(.bordered)
        .tint(.brown)
    }
}

#Preview {
    CasaView()
        .environment(MigaStore(defaults: UserDefaults(suiteName: "preview")!))
}
