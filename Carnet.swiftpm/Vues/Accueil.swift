import SwiftUI

struct Racine: View {
    @StateObject private var famille = Famille()
    @State private var actif: String?
    @Environment(\.scenePhase) private var phase

    var body: some View {
        Group {
            if let profil = famille.profils.first(where: { $0.id == actif }) {
                Accueil(profil: profil, famille: famille) {
                    famille.sauvegarder()
                    actif = nil
                }
                    .id(profil.id)
            } else {
                ChoixProfil(famille: famille) { actif = $0.id }
            }
        }
        .onChange(of: phase) { _, nouvelle in
            if nouvelle != .active { famille.sauvegarder() }
        }
        .alert("Un problème est survenu", isPresented: erreurVisible) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(famille.erreur ?? "")
        }
    }

    private var erreurVisible: Binding<Bool> {
        Binding(get: { famille.erreur != nil }, set: { if !$0 { famille.erreur = nil } })
    }
}

struct Accueil: View {
    enum Ecran {
        case accueil, carnet, modeles, envies
        case modele(ModeleDessin)
        case lecon(Lecon)
        case cours(Cours)
        case libre(URL)
        case reprise(DessinGarde)
    }

    let profil: Profil
    let famille: Famille
    let changer: () -> Void

    @State private var ecran = Ecran.accueil
    /// Niveau des cours affichés : conseillé par le profil, jamais imposé.
    @State private var niveauAffiche: Niveau

    /// Thème ouvert dans la bibliothèque, conservé au retour d'un dessin.
    @State private var theme = ModeleDessin.Theme.animaux

    init(profil: Profil, famille: Famille, changer: @escaping () -> Void) {
        self.profil = profil
        self.famille = famille
        self.changer = changer
        _niveauAffiche = State(initialValue: profil.niveau)
    }

    private var rangement: Rangement { famille.rangement }

    var body: some View {
        switch ecran {
        case .accueil:
            // Chaque retour à l'accueil suit un dessin ou un cours : bon moment pour sauvegarder.
            menu.onAppear { famille.sauvegarder() }
        case .carnet:
            CarnetVue(profil: profil, rangement: rangement,
                      ouvrir: { ecran = .reprise($0) }, quitter: { ecran = .accueil })
        case .modeles:
            ModelesVue(theme: $theme, dejaDessines: dejaDessines,
                       ouvrir: { ecran = .modele($0) }, demander: { ecran = .envies },
                       quitter: { ecran = .accueil })
        case .envies:
            EnviesVue(profil: profil, famille: famille,
                      ouvrir: { ecran = .modele($0) }, quitter: { ecran = .modeles })
        case let .modele(modele):
            FeuilleModele(modele: modele, niveau: profil.niveau,
                          fichier: rangement.fichier(modele.nomFichier, de: profil)) { ecran = .modeles }
        case let .lecon(lecon):
            LeconVue(lecon: lecon, niveau: profil.niveau,
                     fichier: rangement.fichier(lecon.id, de: profil)) { ecran = .accueil }
        case let .cours(cours):
            CoursVue(cours: cours, niveau: profil.niveau,
                     fichier: { rangement.fichier($0, de: profil) }) { termine in
                if termine { famille.terminer(cours, par: profil.id) }
                ecran = .accueil
            }
        case let .libre(url):
            FeuilleSeule(titre: "Feuille libre", niveau: profil.niveau, fichier: url) { ecran = .accueil }
        case let .reprise(dessin):
            FeuilleSeule(titre: dessin.titre, niveau: profil.niveau, fichier: dessin.fichier) { ecran = .carnet }
        }
    }

    private var dejaDessines: Set<String> {
        Set(rangement.dessins(de: profil).map { $0.fichier.deletingPathExtension().lastPathComponent })
    }

    private var menu: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                bandeau
                raccourcis
                choixNiveau
                sectionCours
                sectionGuidee
            }
            .foregroundStyle(Couleurs.graphite)
            .frame(maxWidth: 860)
            .padding(40)
            .frame(maxWidth: .infinity)
        }
        .background(Couleurs.table.ignoresSafeArea())
    }

    private var bandeau: some View {
        HStack(spacing: 18) {
            Pastille(profil: profil, taille: 72)
            Text("Bonjour \(profil.prenom)").font(.manuscrite(44, .largeTitle))
            Spacer(minLength: 0)
            Button("Changer", action: changer)
                .buttonStyle(BoutonSecondaire())
                .accessibilityLabel("Changer de personne")
        }
    }

    private var raccourcis: some View {
        HStack(spacing: 14) {
            Button { ecran = .libre(rangement.nouvelleFeuille(de: profil)) } label: {
                Label("Feuille libre", systemImage: "scribble")
            }
            .buttonStyle(BoutonPrincipal())
            Button { ecran = .modeles } label: {
                Label("Modèles", systemImage: "square.grid.2x2")
            }
            .buttonStyle(BoutonSecondaire())
            Button { ecran = .carnet } label: {
                Label("Mon carnet", systemImage: "book")
            }
            .buttonStyle(BoutonSecondaire())
        }
    }

    private var choixNiveau: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 170), spacing: 14)], spacing: 14) {
            ForEach(Niveau.allCases) { niveau in
                boutonNiveau(niveau)
            }
        }
    }

    private func boutonNiveau(_ niveau: Niveau) -> some View {
        let choisi = niveauAffiche == niveau
        return Button { niveauAffiche = niveau } label: {
            Text(niveau.nom)
                .font(.title3)
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(choisi ? Color.white : Couleurs.graphite)
                .background(choisi ? Couleurs.graphite : Couleurs.papier, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(choisi ? .isSelected : [])
    }

    private var sectionCours: some View {
        VStack(alignment: .leading, spacing: 16) {
            titreSection("Cours", "Comprendre, observer, puis dessiner sans modèle à repasser")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 16)], spacing: 16) {
                ForEach(Cours.pour(niveauAffiche)) { cours in
                    Button { ecran = .cours(cours) } label: { carteCours(cours) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    private var sectionGuidee: some View {
        VStack(alignment: .leading, spacing: 16) {
            titreSection("Dessin guidé", "Suivre un modèle, étape par étape")
            ForEach(Lecon.toutes.filter { $0.niveau == niveauAffiche }) { lecon in
                Button { ecran = .lecon(lecon) } label: { carteLecon(lecon) }
                    .buttonStyle(.plain)
            }
        }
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
            if profil.coursTermines.contains(cours.id) {
                Label("Terminé", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Couleurs.sauge)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 20))
        .contentShape(Rectangle())
    }

    private func carteLecon(_ lecon: Lecon) -> some View {
        HStack(spacing: 28) {
            IllustrationVue(illustration: lecon.apercu)
                .frame(width: 280, height: 210)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 8) {
                Text(lecon.titre).font(.manuscrite(38))
                Text(lecon.sousTitre)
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
