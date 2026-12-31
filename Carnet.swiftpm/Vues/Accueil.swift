import SwiftUI

struct Accueil: View {
    enum Ecran { case accueil, lecon, libre, cours(Cours) }

    @AppStorage("niveau") private var niveau = Niveau.enfants
    /// Identifiants des cours terminés, séparés par des virgules.
    @AppStorage("coursTermines") private var coursTermines = ""
    @State private var ecran = Ecran.accueil

    var body: some View {
        switch ecran {
        case .accueil: menu
        case .lecon: LeconVue(lecon: .chat, niveau: niveau) { ecran = .accueil }
        case let .cours(cours):
            CoursVue(cours: cours, niveau: niveau) { termine in
                if termine && !estTermine(cours) { coursTermines += cours.id + "," }
                ecran = .accueil
            }
        case .libre: FeuilleLibre(niveau: niveau) { ecran = .accueil }
        }
    }

    private var menu: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Carnet").font(.manuscrite(64, .largeTitle))
                    Text("Qui dessine aujourd'hui ?")
                        .font(.title2)
                        .foregroundStyle(Couleurs.discret)
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 14)], spacing: 14) {
                    ForEach(Niveau.allCases) { n in
                        Button { niveau = n } label: {
                            Text(n.nom)
                                .font(.title3.weight(.semibold))
                                .frame(maxWidth: .infinity, minHeight: 64)
                                .foregroundStyle(niveau == n ? Color.white : Couleurs.graphite)
                                .background(niveau == n ? Couleurs.terracotta : Couleurs.papier,
                                            in: RoundedRectangle(cornerRadius: 16))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(niveau == n ? .isSelected : [])
                    }
                }

                titreSection("Cours", "Comprendre, observer, puis dessiner sans modèle à repasser")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 16)], spacing: 16) {
                    ForEach(Cours.pour(niveau)) { cours in
                        Button { ecran = .cours(cours) } label: { carteCours(cours) }
                            .buttonStyle(.plain)
                    }
                }

                titreSection("Dessin guidé", "Suivre un modèle, étape par étape")
                Button { ecran = .lecon } label: { carteLecon }
                    .buttonStyle(.plain)

                Button { ecran = .libre } label: {
                    Label("Feuille libre", systemImage: "scribble")
                }
                .buttonStyle(BoutonSecondaire())
            }
            .foregroundStyle(Couleurs.graphite)
            .frame(maxWidth: 820)
            .padding(40)
            .frame(maxWidth: .infinity)
        }
        .background(Couleurs.table.ignoresSafeArea())
    }

    private func estTermine(_ cours: Cours) -> Bool {
        coursTermines.split(separator: ",").contains { $0 == cours.id }
    }

    private func titreSection(_ titre: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(titre).font(.manuscrite(34))
            Text(detail)
                .font(.title3)
                .foregroundStyle(Couleurs.discret)
        }
    }

    private func carteCours(_ cours: Cours) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let image = cours.couverture {
                IllustrationVue(illustration: image).accessibilityHidden(true)
            }
            Text(cours.titre).font(.title3.weight(.semibold))
            Text(cours.sousTitre).foregroundStyle(Couleurs.discret)
            Spacer(minLength: 0)
            if estTermine(cours) {
                Label("Terminé", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Couleurs.sauge)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 20))
        .contentShape(Rectangle())
    }

    private var carteLecon: some View {
        HStack(spacing: 28) {
            ZStack {
                ForEach(Lecon.chat.etapes) { etape in
                    ForEach(etape.formes.indices, id: \.self) { i in
                        TraceForme(forme: etape.formes[i])
                            .stroke(Couleurs.graphite, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    }
                }
            }
            .frame(width: 280, height: 210)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 8) {
                Text(Lecon.chat.titre).font(.manuscrite(38))
                Text(Lecon.chat.sousTitre)
                    .font(.title3)
                    .foregroundStyle(Couleurs.discret)
                Text("Commencer")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Couleurs.terracotta)
                    .padding(.top, 8)
            }
            Spacer(minLength: 0)
        }
        .padding(20)
        .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 20))
        .contentShape(Rectangle())
    }
}

struct FeuilleLibre: View {
    let niveau: Niveau
    let quitter: () -> Void

    @StateObject private var palette: Palette
    @StateObject private var feuille = ControleurFeuille(nom: "feuille-libre")

    init(niveau: Niveau, quitter: @escaping () -> Void) {
        self.niveau = niveau
        self.quitter = quitter
        _palette = StateObject(wrappedValue: Palette(niveau: niveau))
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 16) {
                BoutonOutil(symbole: "xmark", nom: "Revenir à l'accueil", taille: 52, action: quitter)
                Text("Feuille libre").font(.manuscrite(30))
                Spacer(minLength: 0)
                BoutonExport(nom: "Feuille libre", controleur: feuille)
            }
            .foregroundStyle(Couleurs.graphite)
            PlanDeTravail(controleur: feuille, palette: palette, niveau: niveau) {
                EmptyView()
            }
        }
        .padding(18)
        .background(Couleurs.table.ignoresSafeArea())
    }
}
