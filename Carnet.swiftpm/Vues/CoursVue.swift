import SwiftUI

struct CoursVue: View {
    let cours: Cours
    let niveau: Niveau
    /// Donne l'emplacement où garder un dessin.
    let fichier: (String) -> URL
    /// Reçoit `true` quand le cours a été suivi jusqu'au bout.
    let quitter: (Bool) -> Void

    @State private var numero = 0
    @State private var repetition = 0
    @State private var reponse: Int?
    /// Remplace la consigne après une réponse, une comparaison ou une demande d'idée.
    @State private var remarque: String?

    private var page: PageCours { cours.pages[numero] }
    private var consigne: String { remarque ?? page.texte }

    var body: some View {
        VStack(spacing: 14) {
            Entete(titre: page.titre, consigne: consigne) { quitter(false) }
            contenu
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .id(numero)
            navigation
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

    @ViewBuilder
    private var contenu: some View {
        switch page.genre {
        case let .notion(illustration):
            IllustrationVue(illustration: illustration, animee: true)
                .id(repetition)
                .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 6))
        case let .question(choix, bonne, explication):
            QuestionVue(choix: choix, bonne: bonne, reponse: reponse) { i in
                reponse = i
                remarque = i == bonne ? explication : "Pas tout à fait. Regarde encore et essaie une autre image."
            }
        case let .observation(modele, aVerifier):
            PageDessin(fichier: emplacement, niveau: niveau, modele: modele, idees: [],
                       aVerifier: aVerifier, remarque: $remarque)
        case let .creation(idees):
            PageDessin(fichier: emplacement, niveau: niveau, modele: nil, idees: idees,
                       aVerifier: "", remarque: $remarque)
        }
    }

    private var emplacement: URL { fichier(cours.nomDessin(numero)) }

    private var navigation: some View {
        HStack(spacing: 14) {
            if numero > 0 {
                Button("Retour") { aller(numero - 1) }.buttonStyle(BoutonSecondaire())
            }
            Spacer(minLength: 0)
            Text("\(numero + 1) sur \(cours.pages.count)")
                .foregroundStyle(Couleurs.discret)
            Spacer(minLength: 0)
            if case .notion = page.genre {
                Button("Revoir") { repetition += 1 }.buttonStyle(BoutonSecondaire())
            }
            if numero < cours.pages.count - 1 {
                Button("Suite") { aller(numero + 1) }.buttonStyle(BoutonPrincipal())
            } else {
                Button("J'ai fini") { quitter(true) }.buttonStyle(BoutonPrincipal())
            }
        }
    }

    private func aller(_ nouveau: Int) {
        reponse = nil
        remarque = nil
        numero = nouveau
    }
}

struct QuestionVue: View {
    let choix: [Illustration]
    let bonne: Int
    let reponse: Int?
    let repondre: (Int) -> Void

    var body: some View {
        GeometryReader { geo in
            let enLigne = geo.size.width > geo.size.height
            let disposition = enLigne ? AnyLayout(HStackLayout(spacing: 18)) : AnyLayout(VStackLayout(spacing: 18))
            disposition {
                ForEach(choix.indices, id: \.self) { i in
                    Button { repondre(i) } label: { carte(i) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(choix[i].description)
                        .accessibilityAddTraits(reponse == i ? .isSelected : [])
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func carte(_ i: Int) -> some View {
        let choisie = reponse == i
        let couleur = i == bonne ? Couleurs.sauge : Couleurs.terracotta
        return IllustrationVue(illustration: choix[i])
            .padding(10)
            .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20)
                .strokeBorder(choisie ? couleur : Color.clear, lineWidth: 6))
            .overlay(alignment: .topTrailing) {
                if choisie {
                    Image(systemName: i == bonne ? "checkmark.circle.fill" : "arrow.counterclockwise.circle.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(couleur)
                        .padding(14)
                }
            }
            .contentShape(Rectangle())
    }
}

/// Une feuille vierge, avec le modèle à côté (jamais dessous) ou des idées pour inventer.
struct PageDessin: View {
    let niveau: Niveau
    let modele: Illustration?
    let idees: [String]
    let aVerifier: String
    /// Propose aussi d'afficher le modèle sous la feuille, pour repasser dessus.
    let repassage: Bool
    /// Modèle accompagné de ses lignes de construction, si elles existent.
    let construction: Illustration?
    @Binding var remarque: String?

    @StateObject private var palette: Palette
    @StateObject private var feuille: ControleurFeuille
    @State private var comparaison: Illustration?
    @State private var idee = -1
    @State private var modeleDessous = false
    @State private var constructionVisible = false

    init(fichier: URL, niveau: Niveau, modele: Illustration?, idees: [String],
         aVerifier: String, repassage: Bool = false,
         construction: Illustration? = nil, remarque: Binding<String?>) {
        self.niveau = niveau
        self.modele = modele
        self.idees = idees
        self.aVerifier = aVerifier
        self.repassage = repassage
        self.construction = construction
        _remarque = remarque
        _palette = StateObject(wrappedValue: Palette(niveau: niveau))
        _feuille = StateObject(wrappedValue: ControleurFeuille(fichier: fichier))
    }

    var body: some View {
        GeometryReader { geo in
            let enLigne = geo.size.width > geo.size.height
            // Le même agencement est conservé quand l'iPad tourne : le dessin ne bouge pas.
            let disposition = enLigne ? AnyLayout(HStackLayout(spacing: 16)) : AnyLayout(VStackLayout(spacing: 12))
            disposition {
                aide
                    .frame(maxWidth: enLigne ? geo.size.width * 0.27 : .infinity,
                           maxHeight: enLigne ? .infinity : geo.size.height * 0.24)
                PlanDeTravail(controleur: feuille, palette: palette, niveau: niveau) {
                    if let comparaison {
                        IllustrationVue(illustration: comparaison).opacity(0.4)
                    } else if modeleDessous, let modele {
                        IllustrationVue(illustration: constructionVisible ? (construction ?? modele) : modele).opacity(0.3)
                    }
                }
            }
        }
        .onChange(of: feuille.estVide) { _, vide in
            if vide { comparaison = nil }
        }
    }

    @ViewBuilder
    private var aide: some View {
        if let modele {
            VStack(spacing: 12) {
                IllustrationVue(illustration: constructionVisible ? (construction ?? modele) : modele)
                    .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 6))
                if construction != nil {
                    Button(constructionVisible ? "Voir le modèle" : "Construction") { constructionVisible.toggle() }
                        .buttonStyle(BoutonSecondaire())
                }
                if repassage {
                    Button(modeleDessous ? "Enlever le modèle" : "Repasser dessus") {
                        modeleDessous.toggle()
                        comparaison = nil
                        remarque = nil
                    }
                    .buttonStyle(BoutonSecondaire())
                }
                if !modeleDessous {
                    Button(comparaison == nil ? "Comparer" : "Cacher") { comparer(modele) }
                        .buttonStyle(BoutonSecondaire())
                        .disabled(feuille.estVide)
                        .opacity(feuille.estVide ? 0.4 : 1)
                }
            }
        } else {
            VStack(spacing: 12) {
                Button("Une idée ?") {
                    idee = (idee + 1) % idees.count
                    remarque = idees[idee] + "."
                }
                .buttonStyle(BoutonSecondaire())
                BoutonExport(nom: "Ma création", controleur: feuille)
            }
        }
    }

    private func comparer(_ modele: Illustration) {
        if comparaison == nil {
            comparaison = modele.ajustee(sur: feuille.cadreDessin)
            remarque = aVerifier
        } else {
            comparaison = nil
            remarque = nil
        }
    }
}
