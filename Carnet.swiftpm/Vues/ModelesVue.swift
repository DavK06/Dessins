import SwiftUI

/// La bibliothèque de modèles, par thème et du plus simple au plus difficile.
struct ModelesVue: View {
    @Binding var theme: ModeleDessin.Theme
    /// Noms des fichiers déjà présents dans le carnet.
    let dejaDessines: Set<String>
    let ouvrir: (ModeleDessin) -> Void
    let demander: () -> Void
    let quitter: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            HStack(spacing: 16) {
                BoutonOutil(symbole: "xmark", nom: "Revenir à l'accueil", taille: 52, action: quitter)
                Text("Modèles").font(.manuscrite(34))
                Spacer(minLength: 0)
                Button(action: demander) {
                    Label("Demander un modèle", systemImage: "lightbulb")
                }
                .buttonStyle(BoutonSecondaire())
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                ForEach(ModeleDessin.Theme.allCases) { t in
                    boutonTheme(t)
                }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    ForEach(Niveau.allCases) { niveau in
                        section(niveau)
                    }
                }
                .padding(8)
            }
            .id(theme)
        }
        .foregroundStyle(Couleurs.graphite)
        .padding(18)
        .background(Couleurs.table.ignoresSafeArea())
    }

    private func boutonTheme(_ t: ModeleDessin.Theme) -> some View {
        let choisi = theme == t
        return Button { theme = t } label: {
            Text(t.nom)
                .font(.title3)
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(choisi ? Color.white : Couleurs.graphite)
                .background(choisi ? Couleurs.graphite : Couleurs.papier, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(choisi ? .isSelected : [])
    }

    @ViewBuilder
    private func section(_ niveau: Niveau) -> some View {
        let modeles = ModeleDessin.pour(theme).filter { $0.niveau == niveau }
        if !modeles.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text(niveau.nom).font(.manuscrite(26))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 200), spacing: 16)], spacing: 16) {
                    ForEach(modeles) { modele in
                        Button { ouvrir(modele) } label: { carte(modele) }
                            .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func carte(_ modele: ModeleDessin) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            IllustrationVue(illustration: modele.illustration).accessibilityHidden(true)
            HStack(spacing: 8) {
                Text(modele.titre).font(.title3)
                Spacer(minLength: 0)
                if dejaDessines.contains(modele.nomFichier) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Couleurs.sauge)
                        .accessibilityLabel("Déjà dessiné")
                }
            }
        }
        .padding(14)
        .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 18))
        .contentShape(Rectangle())
    }
}

/// Dessiner un modèle : à côté de la feuille, ou dessous pour repasser.
struct FeuilleModele: View {
    let modele: ModeleDessin
    let niveau: Niveau
    let fichier: URL
    let quitter: () -> Void

    @State private var remarque: String?

    private var consigne: String { remarque ?? modele.conseil }

    var body: some View {
        VStack(spacing: 14) {
            Entete(titre: modele.titre, consigne: consigne, quitter: quitter)
            PageDessin(fichier: fichier, niveau: niveau, modele: modele.illustration, idees: [],
                       aVerifier: "Compare d'abord la taille des grandes formes, puis leur place les unes par rapport aux autres.",
                       repassage: true, construction: modele.construction, remarque: $remarque)
        }
        .padding(18)
        .background(Couleurs.table.ignoresSafeArea())
        .onAppear(perform: lireSiBesoin)
        .onChange(of: consigne) { _, _ in lireSiBesoin() }
        .onDisappear { Voix.partagee.taire() }
    }

    private func lireSiBesoin() {
        if niveau.litAutomatiquement { Voix.partagee.lire(consigne) }
    }
}
