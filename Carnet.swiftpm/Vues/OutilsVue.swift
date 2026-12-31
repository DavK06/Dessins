import SwiftUI

struct BoutonOutil: View {
    let symbole: String
    let nom: String
    var choisi = false
    let taille: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbole)
                .font(.system(size: taille * 0.42))
                .frame(width: taille, height: taille)
                .foregroundStyle(choisi ? Color.white : Couleurs.graphite)
                .background(choisi ? Couleurs.terracotta : Color.clear,
                            in: RoundedRectangle(cornerRadius: 14))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(nom)
        .accessibilityAddTraits(choisi ? .isSelected : [])
    }
}

/// Outils, épaisseurs et couleurs du niveau. Sert à la barre latérale
/// et à la palette ouverte en pinçant le Pencil.
struct ChoixOutils: View {
    @ObservedObject var palette: Palette
    let niveau: Niveau
    var colonnes = 2

    private var grille: [GridItem] {
        Array(repeating: GridItem(.fixed(niveau.tailleBouton), spacing: 6), count: colonnes)
    }

    var body: some View {
        VStack(spacing: 14) {
            LazyVGrid(columns: grille, spacing: 6) {
                ForEach(niveau.outils) { outil in
                    BoutonOutil(symbole: outil.symbole, nom: outil.nom,
                                choisi: palette.outil == outil, taille: niveau.tailleBouton) {
                        palette.choisir(outil)
                    }
                }
            }

            if palette.outil == .estompe {
                Text("Frotte le crayon ou la craie.")
                    .font(.footnote)
                    .foregroundStyle(Couleurs.discret)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { i in
                    Button {
                        palette.epaisseur = i
                    } label: {
                        Circle()
                            .fill(palette.epaisseur == i ? Couleurs.terracotta : Couleurs.graphite)
                            .frame(width: CGFloat(8 + i * 8), height: CGFloat(8 + i * 8))
                            .frame(width: 36, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(["Trait fin", "Trait moyen", "Trait épais"][i])
                    .accessibilityAddTraits(palette.epaisseur == i ? .isSelected : [])
                }
            }

            LazyVGrid(columns: grille, spacing: 6) {
                ForEach(Teinte.toutes) { teinte in
                    Button {
                        palette.teinte = teinte
                    } label: {
                        Circle()
                            .fill(Color(uiColor: UIColor(hex: teinte.hex)))
                            .frame(width: 34, height: 34)
                            .padding(5)
                            .overlay(Circle().strokeBorder(
                                palette.teinte == teinte ? Couleurs.graphite : Color.clear, lineWidth: 3))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(teinte.nom)
                    .accessibilityAddTraits(palette.teinte == teinte ? .isSelected : [])
                }
            }
            .opacity(palette.outil.utiliseCouleur ? 1 : 0.35)
            .disabled(!palette.outil.utiliseCouleur)
        }
    }
}

/// Pose ou retire la règle : le trait se colle à son bord.
private struct BoutonRegle: View {
    @ObservedObject var controleur: ControleurFeuille

    var body: some View {
        Button { controleur.regle.toggle() } label: {
            VStack(spacing: 2) {
                Image(systemName: "ruler").font(.title2)
                Text("Règle").font(.footnote)
            }
            .foregroundStyle(controleur.regle ? Color.white : Couleurs.graphite)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(controleur.regle ? Couleurs.terracotta : Color.clear,
                        in: RoundedRectangle(cornerRadius: 14))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Règle")
        .accessibilityAddTraits(controleur.regle ? .isSelected : [])
    }
}

struct BarreOutils: View {
    let palette: Palette
    let controleur: ControleurFeuille
    let niveau: Niveau

    @AppStorage("dessinerAuDoigt") private var dessinerAuDoigt = false
    @AppStorage("gaucher") private var gaucher = false
    @State private var confirmerEffacement = false

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                BoutonOutil(symbole: "arrow.uturn.backward", nom: "Annuler",
                            taille: niveau.tailleBouton) { controleur.annuler() }
                BoutonOutil(symbole: "arrow.uturn.forward", nom: "Rétablir",
                            taille: niveau.tailleBouton) { controleur.retablir() }
            }
            Divider()
            ScrollView(showsIndicators: false) {
                ChoixOutils(palette: palette, niveau: niveau)
            }
            Divider()
            if niveau.avecRegle {
                BoutonRegle(controleur: controleur)
                Divider()
            }
            // Une feuille d'exercice n'est pas conservée : pas besoin de calques.
            if niveau.avecCalques && controleur.fichier != nil {
                BoutonCalques(controleur: controleur)
                Divider()
            }
            Menu {
                Toggle("Dessiner au doigt", isOn: $dessinerAuDoigt)
                Toggle("Outils à droite (gaucher)", isOn: $gaucher)
                Button("Garder et recommencer", systemImage: "square.on.square") {
                    controleur.garderEtRecommencer()
                }
                Button("Effacer la feuille", systemImage: "trash", role: .destructive) {
                    confirmerEffacement = true
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title2)
                    .foregroundStyle(Couleurs.graphite)
                    .frame(width: 52, height: 44)
            }
            .accessibilityLabel("Réglages de la feuille")
        }
        .padding(10)
        .frame(width: niveau.tailleBouton * 2 + 30)
        .background(Couleurs.papier, in: RoundedRectangle(cornerRadius: 20))
        .alert("Effacer toute la feuille ?", isPresented: $confirmerEffacement) {
            Button("Effacer", role: .destructive) { controleur.effacerTout() }
            Button("Garder mon dessin", role: .cancel) {}
        } message: {
            Text("Le dessin sera perdu.")
        }
    }
}
