import SwiftUI

struct LeconVue: View {
    enum Moment { case observer, exercer, dessiner, garder }

    let lecon: Lecon
    let niveau: Niveau
    let quitter: () -> Void

    @State private var moment = Moment.observer
    @State private var etape = 0
    @State private var guideVisible = true
    @State private var repetition = 0
    @State private var bilan: Bilan?
    @State private var rondsReussis: Set<Int> = []
    @StateObject private var paletteExercice: Palette
    @StateObject private var palette: Palette
    @StateObject private var feuilleExercice = ControleurFeuille(nom: nil)
    @StateObject private var feuille: ControleurFeuille

    init(lecon: Lecon, niveau: Niveau, quitter: @escaping () -> Void) {
        self.lecon = lecon
        self.niveau = niveau
        self.quitter = quitter
        _paletteExercice = StateObject(wrappedValue: Palette(niveau: niveau))
        _palette = StateObject(wrappedValue: Palette(niveau: niveau))
        _feuille = StateObject(wrappedValue: ControleurFeuille(nom: lecon.id))
    }

    var body: some View {
        VStack(spacing: 14) {
            entete
            contenu.frame(maxWidth: .infinity, maxHeight: .infinity)
            navigation
        }
        .padding(18)
        .background(Couleurs.table.ignoresSafeArea())
        .onAppear {
            feuilleExercice.traitTermine = { evaluer($0) }
            lireSiBesoin()
        }
        .onChange(of: consigne) { _, _ in lireSiBesoin() }
        .onDisappear {
            Voix.partagee.taire()
            feuilleExercice.traitTermine = nil
        }
    }

    // MARK: Textes

    private var titre: String {
        switch moment {
        case .observer: return "Observe"
        case .exercer: return "Exerce-toi"
        case .dessiner: return "\(etape + 1). \(lecon.etapes[etape].titre)"
        case .garder: return "Ton chat est prêt !"
        }
    }

    private var consigne: String {
        switch moment {
        case .observer: return lecon.observation
        case .exercer: return bilan?.message ?? lecon.exercice
        case .dessiner: return lecon.etapes[etape].consigne
        case .garder: return "Il est rangé dans ton carnet. Chaque chat est différent, et c'est très bien comme ça."
        }
    }

    private func lireSiBesoin() {
        if niveau.litAutomatiquement { Voix.partagee.lire(consigne) }
    }

    // MARK: Zones de l'écran

    private var entete: some View {
        HStack(alignment: .top, spacing: 16) {
            BoutonOutil(symbole: "xmark", nom: "Quitter la leçon", taille: 52, action: quitter)
            VStack(alignment: .leading, spacing: 4) {
                Text(titre).font(.manuscrite(30))
                Text(consigne)
                    .font(.title3)
                    .foregroundStyle(Couleurs.discret)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            BoutonOutil(symbole: "speaker.wave.2", nom: "Écouter la consigne", taille: 52) {
                Voix.partagee.lire(consigne)
            }
        }
        .foregroundStyle(Couleurs.graphite)
    }

    @ViewBuilder
    private var contenu: some View {
        switch moment {
        case .observer:
            ZStack {
                Couleurs.papier
                formes(lecon.ronds, opacite: 0.15)
                GesteAnime(formes: lecon.ronds, enBoucle: true, largeur: 6)
            }
            .aspectRatio(Page.taille.width / Page.taille.height, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .accessibilityElement()
            .accessibilityLabel("Démonstration : trois ronds tracés d'un seul geste")

        case .exercer:
            PlanDeTravail(controleur: feuilleExercice, palette: paletteExercice,
                          niveau: niveau, avecOutils: false) {
                ZStack {
                    ForEach(lecon.ronds.indices, id: \.self) { i in
                        TraceForme(forme: lecon.ronds[i])
                            .stroke(rondsReussis.contains(i) ? Couleurs.sauge : Couleurs.graphite.opacity(0.3),
                                    style: StrokeStyle(lineWidth: rondsReussis.contains(i) ? 6 : 3, dash: [10, 8]))
                    }
                }
            }

        case .dessiner:
            PlanDeTravail(controleur: feuille, palette: palette, niveau: niveau) {
                if guideVisible {
                    ZStack {
                        formes(lecon.etapes[..<etape].flatMap(\.formes), opacite: 0.15)
                        GesteAnime(formes: lecon.etapes[etape].formes)
                            .opacity(0.55)
                            .id("\(etape)-\(repetition)")
                    }
                }
            }

        case .garder:
            Image(uiImage: feuille.image())
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .shadow(color: Couleurs.graphite.opacity(0.18), radius: 8, y: 3)
                .accessibilityLabel("Ton dessin terminé")
        }
    }

    private func formes(_ liste: [Forme], opacite: Double) -> some View {
        ZStack {
            ForEach(liste.indices, id: \.self) { i in
                TraceForme(forme: liste[i])
                    .stroke(Couleurs.graphite.opacity(opacite), lineWidth: 3)
            }
        }
    }

    private var navigation: some View {
        HStack(spacing: 14) {
            if moment != .observer {
                Button("Retour", action: reculer).buttonStyle(BoutonSecondaire())
            }
            Spacer(minLength: 0)
            if moment == .exercer {
                Button("Recommencer") {
                    feuilleExercice.effacerTout()
                    rondsReussis = []
                    bilan = nil
                }
                .buttonStyle(BoutonSecondaire())
            }
            if moment == .dessiner {
                Button("Revoir le geste") {
                    guideVisible = true
                    repetition += 1
                }
                .buttonStyle(BoutonSecondaire())
                Button(guideVisible ? "Cacher le guide" : "Montrer le guide") { guideVisible.toggle() }
                    .buttonStyle(BoutonSecondaire())
            }
            if moment == .garder {
                BoutonExport(nom: lecon.titre, controleur: feuille)
            }
            Button(libelleSuivant, action: avancer).buttonStyle(BoutonPrincipal())
        }
    }

    private var libelleSuivant: String {
        switch moment {
        case .observer: return "J'essaie"
        case .exercer: return "Dessiner le chat"
        case .dessiner: return etape == lecon.etapes.count - 1 ? "J'ai fini" : "Étape suivante"
        case .garder: return "Terminer"
        }
    }

    // MARK: Déroulé

    private func avancer() {
        switch moment {
        case .observer: moment = .exercer
        case .exercer: moment = .dessiner
        case .dessiner:
            if etape < lecon.etapes.count - 1 { etape += 1 } else { moment = .garder }
        case .garder: quitter()
        }
    }

    private func reculer() {
        switch moment {
        case .observer: break
        case .exercer: moment = .observer
        case .dessiner:
            if etape > 0 { etape -= 1 } else { moment = .exercer }
        case .garder: moment = .dessiner
        }
    }

    private func evaluer(_ trait: [PointTrace]) {
        guard let resultat = Evaluation.evaluer(trait, ronds: lecon.ronds, tolerance: niveau.tolerance) else { return }
        bilan = resultat
        if resultat.reussi { rondsReussis.insert(resultat.cible) }
    }
}
