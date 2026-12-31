import SwiftUI

/// Affiche une illustration à n'importe quelle taille. Animée, elle se trace trait après trait.
struct IllustrationVue: View {
    let illustration: Illustration
    var animee = false

    var body: some View {
        GeometryReader { geo in
            let echelle = geo.size.width / Page.taille.width
            // Le tracé complet dure au plus six secondes environ.
            let ecart = min(0.45, 6 / Double(max(1, illustration.traces.count)))
            ZStack {
                ForEach(illustration.traces.indices, id: \.self) { i in
                    TraceVue(trace: illustration.traces[i], echelle: echelle,
                             delai: animee ? Double(i) * ecart : nil)
                }
                ForEach(illustration.etiquettes.indices, id: \.self) { i in
                    Text(illustration.etiquettes[i].texte)
                        .font(.system(size: max(13, 30 * echelle)))
                        .foregroundStyle(Couleurs.terracotta)
                        .fixedSize(horizontal: true, vertical: true)
                        .position(x: illustration.etiquettes[i].position.x * echelle,
                                  y: illustration.etiquettes[i].position.y * echelle)
                }
            }
        }
        .aspectRatio(Page.taille.width / Page.taille.height, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel(illustration.description)
    }
}

private struct TraceVue: View {
    let trace: Trace
    let echelle: CGFloat
    /// Attente avant de se tracer, ou `nil` pour s'afficher tout de suite.
    let delai: Double?

    @State private var avancement: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduireAnimations

    private var progression: CGFloat { delai == nil ? 1 : avancement }

    var body: some View {
        Group {
            if trace.encre.estSurface {
                TraceForme(forme: trace.forme)
                    .fill(couleur)
                    .opacity(Double(progression))
            } else {
                TraceForme(forme: trace.forme)
                    .trim(from: 0, to: progression)
                    .stroke(couleur, style: StrokeStyle(lineWidth: max(1, epaisseur * echelle),
                                                        lineCap: .round, lineJoin: .round))
            }
        }
        .onAppear {
            guard let delai, !reduireAnimations else {
                avancement = 1
                return
            }
            withAnimation(.easeInOut(duration: 0.7).delay(delai)) { avancement = 1 }
        }
    }

    private var couleur: Color {
        switch trace.encre {
        case .trait, .contour, .hachure: return Couleurs.graphite
        case .construction: return Couleurs.graphite.opacity(0.3)
        case .accent: return Couleurs.terracotta
        case let .aplat(valeur): return Couleurs.graphite.opacity(Double(valeur))
        case .aplatAccent: return Couleurs.terracotta.opacity(0.3)
        case .papier: return Couleurs.papier
        }
    }

    private var epaisseur: CGFloat {
        switch trace.encre {
        case .contour: return 12
        case .construction: return 4
        case .hachure: return 3
        default: return 6
        }
    }
}
