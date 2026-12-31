import SwiftUI

/// La feuille, son guide et la barre d'outils.
struct PlanDeTravail<Guide: View>: View {
    @ObservedObject var controleur: ControleurFeuille
    let palette: Palette
    let niveau: Niveau
    var avecOutils = true
    @ViewBuilder let guide: Guide

    @AppStorage("dessinerAuDoigt") private var dessinerAuDoigt = false
    @AppStorage("gaucher") private var gaucher = false
    @State private var paletteFlottante: CGPoint?
    @Environment(\.scenePhase) private var phase

    var body: some View {
        HStack(spacing: 16) {
            if avecOutils && !gaucher { barre }
            feuille.frame(maxWidth: .infinity, maxHeight: .infinity)
            if avecOutils && gaucher { barre }
        }
        .onChange(of: phase) { _, nouvelle in
            if nouvelle != .active { controleur.enregistrer() }
        }
        .onDisappear { controleur.enregistrer() }
    }

    private var barre: some View {
        BarreOutils(palette: palette, controleur: controleur, niveau: niveau)
    }

    private var feuille: some View {
        ZStack {
            Couleurs.papier
            guide.allowsHitTesting(false)
            ApercuCalques(controleur: controleur, dessus: false)
            FeuillePencil(controleur: controleur, palette: palette, dessinerAuDoigt: dessinerAuDoigt)
            ApercuCalques(controleur: controleur, dessus: true)
        }
        .aspectRatio(Page.taille.width / Page.taille.height, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .shadow(color: Couleurs.graphite.opacity(0.18), radius: 8, y: 3)
        .overlay {
            GeometryReader { geo in
                if let position = paletteFlottante {
                    flottante(position, dans: geo.size)
                }
            }
        }
        .overlay(alignment: .bottom) {
            if controleur.erreurEnregistrement {
                Label("Le dessin n'a pas pu être enregistré. Vérifiez l'espace libre de l'iPad.",
                      systemImage: "exclamationmark.triangle")
                    .padding(12)
                    .background(Couleurs.papier, in: Capsule())
                    .foregroundStyle(Couleurs.terracotta)
                    .padding()
            }
        }
        .onPencilSqueeze { etat in
            guard avecOutils, case let .ended(valeur) = etat else { return }
            if paletteFlottante == nil {
                paletteFlottante = valeur.hoverPose?.location ?? CGPoint(x: 200, y: 200)
            } else {
                paletteFlottante = nil
            }
        }
        .onPencilDoubleTap { _ in
            if avecOutils { palette.basculerGomme() }
        }
    }

    private func flottante(_ position: CGPoint, dans taille: CGSize) -> some View {
        let largeur = niveau.tailleBouton * 5 + 60
        return ZStack {
            // Toucher à côté referme la palette.
            Color.black.opacity(0.001)
                .onTapGesture { paletteFlottante = nil }
            ChoixOutils(palette: palette, niveau: niveau, colonnes: 5)
                .padding(16)
                .frame(width: largeur)
                .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 20))
                .shadow(radius: 12)
                .position(x: min(max(position.x, largeur / 2), max(largeur / 2, taille.width - largeur / 2)),
                          y: min(max(position.y, 170), max(170, taille.height - 170)))
        }
    }
}
