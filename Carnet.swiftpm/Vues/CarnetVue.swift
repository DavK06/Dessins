import SwiftUI

/// Tous les dessins d'une personne.
struct CarnetVue: View {
    let profil: Profil
    let rangement: Rangement
    let ouvrir: (DessinGarde) -> Void
    let quitter: () -> Void

    @State private var dessins: [DessinGarde] = []
    @State private var aSupprimer: DessinGarde?
    @State private var confirmer = false
    @State private var echec = false

    var body: some View {
        VStack(spacing: 18) {
            HStack(spacing: 16) {
                BoutonOutil(symbole: "xmark", nom: "Revenir à l'accueil", taille: 52, action: quitter)
                Text("Le carnet de \(profil.prenom)").font(.manuscrite(34))
                Spacer(minLength: 0)
            }
            if dessins.isEmpty {
                Text("Ton carnet est encore vide. Chaque dessin que tu fais vient se ranger ici.")
                    .font(.title3)
                    .foregroundStyle(Couleurs.discret)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 240), spacing: 20)], spacing: 24) {
                        ForEach(dessins) { dessin in
                            carte(dessin)
                        }
                    }
                    .padding(8)
                }
            }
        }
        .foregroundStyle(Couleurs.graphite)
        .padding(18)
        .background(Couleurs.table.ignoresSafeArea())
        .onAppear { dessins = rangement.dessins(de: profil) }
        .alert("Supprimer ce dessin ?", isPresented: $confirmer) {
            Button("Supprimer", role: .destructive, action: supprimer)
            Button("Garder", role: .cancel) {}
        } message: {
            Text("Il sera perdu.")
        }
        .alert("La suppression n'a pas fonctionné", isPresented: $echec) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Le dessin est toujours dans le carnet. Réessayez.")
        }
    }

    private func carte(_ dessin: DessinGarde) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Button { ouvrir(dessin) } label: { Vignette(fichier: dessin.fichier) }
                .buttonStyle(.plain)
                .accessibilityLabel("Ouvrir \(dessin.titre)")
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(dessin.titre).font(.title3.weight(.semibold))
                    Text(dessin.date, style: .date).foregroundStyle(Couleurs.discret)
                }
                Spacer(minLength: 0)
                BoutonOutil(symbole: "trash", nom: "Supprimer \(dessin.titre)", taille: 44) {
                    aSupprimer = dessin
                    confirmer = true
                }
            }
        }
    }

    private func supprimer() {
        guard let dessin = aSupprimer else { return }
        do {
            try FileManager.default.removeItem(at: dessin.fichier)
        } catch {
            echec = true
        }
        dessins = rangement.dessins(de: profil)
    }
}

private struct Vignette: View {
    let fichier: URL
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            Couleurs.papier
            if let image {
                Image(uiImage: image).resizable().scaledToFit()
            }
        }
        .aspectRatio(Page.taille.width / Page.taille.height, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .shadow(color: Couleurs.graphite.opacity(0.18), radius: 6, y: 2)
        .task {
            if image == nil { image = Stockage.image(Stockage.lire(fichier), echelle: 0.6) }
        }
    }
}

/// Une feuille ouverte seule : page libre ou dessin repris depuis le carnet.
struct FeuilleSeule: View {
    let titre: String
    let niveau: Niveau
    let quitter: () -> Void

    @StateObject private var palette: Palette
    @StateObject private var feuille: ControleurFeuille

    init(titre: String, niveau: Niveau, fichier: URL, quitter: @escaping () -> Void) {
        self.titre = titre
        self.niveau = niveau
        self.quitter = quitter
        _palette = StateObject(wrappedValue: Palette(niveau: niveau))
        _feuille = StateObject(wrappedValue: ControleurFeuille(fichier: fichier))
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 16) {
                BoutonOutil(symbole: "xmark", nom: "Fermer la feuille", taille: 52) {
                    // Enregistrer avant de partir, pour que le carnet soit à jour.
                    feuille.enregistrer()
                    if !feuille.erreurEnregistrement { quitter() }
                }
                Text(titre).font(.manuscrite(30))
                Spacer(minLength: 0)
                BoutonExport(nom: titre, controleur: feuille)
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
