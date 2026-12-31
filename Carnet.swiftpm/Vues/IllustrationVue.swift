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
                if animee {
                    ForEach(illustration.traces.indices, id: \.self) { i in
                        TraceVue(trace: illustration.traces[i], echelle: echelle, delai: Double(i) * ecart)
                    }
                } else {
                    image(echelle)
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

extension IllustrationVue {
    /// Dessin fixe en une seule passe : certains modèles ont plusieurs centaines de traits.
    private func image(_ echelle: CGFloat) -> some View {
        Canvas { contexte, taille in
            let cadre = CGRect(origin: .zero, size: taille)
            for trace in illustration.traces {
                let chemin = TraceForme(forme: trace.forme).path(in: cadre)
                if trace.encre.estSurface {
                    contexte.fill(chemin, with: .color(trace.encre.couleur))
                } else {
                    let largeur: CGFloat = max(0.8, trace.encre.epaisseur * echelle)
                    contexte.stroke(chemin, with: .color(trace.encre.couleur),
                                    style: StrokeStyle(lineWidth: largeur, lineCap: .round, lineJoin: .round))
                }
            }
        }
    }
}

private struct TraceVue: View {
    let trace: Trace
    let echelle: CGFloat
    /// Attente avant de se tracer.
    let delai: Double

    @State private var avancement: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduireAnimations

    var body: some View {
        Group {
            if trace.encre.estSurface {
                TraceForme(forme: trace.forme)
                    .fill(trace.encre.couleur)
                    .opacity(Double(avancement))
            } else {
                TraceForme(forme: trace.forme)
                    .trim(from: 0, to: avancement)
                    .stroke(trace.encre.couleur, style: StrokeStyle(lineWidth: max(1, trace.encre.epaisseur * echelle),
                                                        lineCap: .round, lineJoin: .round))
            }
        }
        .onAppear {
            guard !reduireAnimations else {
                avancement = 1
                return
            }
            withAnimation(.easeInOut(duration: 0.7).delay(delai)) { avancement = 1 }
        }
    }
}

extension Encre {
    var couleur: Color {
        switch self {
        case .trait, .contour, .hachure: return Couleurs.graphite
        case .fantome: return Couleurs.graphite.opacity(0.18)
        case .construction: return Couleurs.graphite.opacity(0.3)
        case .accent: return Couleurs.terracotta
        case let .aplat(valeur): return Couleurs.graphite.opacity(Double(valeur))
        case .aplatAccent: return Couleurs.terracotta.opacity(0.3)
        case .papier: return Couleurs.papier
        }
    }

    var epaisseur: CGFloat {
        switch self {
        case .contour: return 12
        case .construction, .fantome: return 4
        case .hachure: return 3
        default: return 6
        }
    }
}
